USE crime_management;
CREATE SQL SECURITY DEFINER VIEW v_public_month_groups AS
SELECT t.case_month,m.source_code,t.area_name,c.category_code,c.category_name,m.source_crime_desc AS case_type,t.total_cases,COALESCE(z.closed_cases,0) AS closed_cases
FROM (SELECT fn_has_permission('public.read') allowed LIMIT 1) a JOIN stat_month_area_type t ON a.allowed=1
JOIN crime_type_mapping m USING(mapping_id) JOIN crime_category c USING(category_id)
LEFT JOIN (
 SELECT DATE_FORMAT(o.event_at,'%Y-%m') AS ym,o.mapping_id AS mid,
 COALESCE(NULLIF(TRIM(IF(s.source_code='LAPD',SUBSTRING_INDEX(e.source_area,' / ',1),SUBSTRING_INDEX(e.source_area,' / ',-1))),''),'UNKNOWN') AS area,COUNT(*) closed_cases
 FROM crime_case x FORCE INDEX(ix_workbench_state) STRAIGHT_JOIN case_source_link l ON l.case_id=x.case_id AND l.link_type='primary'
 STRAIGHT_JOIN source_crime_event e ON e.source_event_id=l.source_event_id
 STRAIGHT_JOIN crime_source s ON s.source_id=e.source_id
 STRAIGHT_JOIN source_crime_offense o ON o.source_event_id=e.source_event_id
 WHERE x.case_status='closed' GROUP BY 1,2,3
) z ON z.ym=t.case_month AND z.mid=t.mapping_id AND z.area=t.area_name WHERE t.total_cases>0;
GRANT SELECT ON crime_management.v_public_month_groups TO 'crime_manager'@'%','crime_officer'@'%','crime_public'@'%','crime_technician'@'%';
DELIMITER //
CREATE PROCEDURE month_area_delta(IN eid BIGINT UNSIGNED,IN mid SMALLINT UNSIGNED,IN dt DATETIME,IN delta INT)
BEGIN
 DECLARE area VARCHAR(120);
 IF mid IS NOT NULL THEN
 SELECT COALESCE(NULLIF(TRIM(IF(s.source_code='LAPD',SUBSTRING_INDEX(e.source_area,' / ',1),SUBSTRING_INDEX(e.source_area,' / ',-1))),''),'UNKNOWN') INTO area
 FROM source_crime_event e JOIN crime_source s USING(source_id) WHERE e.source_event_id=eid;
 INSERT INTO stat_month_area_type VALUES(DATE_FORMAT(dt,'%Y-%m'),mid,area,delta) ON DUPLICATE KEY UPDATE total_cases=total_cases+delta;
 END IF;
END//
CREATE TRIGGER month_area_insert AFTER INSERT ON source_crime_offense FOR EACH ROW CALL month_area_delta(NEW.source_event_id,NEW.mapping_id,NEW.event_at,1)//
CREATE TRIGGER month_area_delete AFTER DELETE ON source_crime_offense FOR EACH ROW CALL month_area_delta(OLD.source_event_id,OLD.mapping_id,OLD.event_at,-1)//
CREATE TRIGGER month_area_update AFTER UPDATE ON source_crime_offense FOR EACH ROW BEGIN
 CALL month_area_delta(OLD.source_event_id,OLD.mapping_id,OLD.event_at,-1);
 CALL month_area_delta(NEW.source_event_id,NEW.mapping_id,NEW.event_at,1);
END//
DELIMITER ;
SELECT source_code,SUM(total_cases),COUNT(DISTINCT area_name) FROM v_public_month_groups GROUP BY source_code;
SELECT COUNT(*) AS mismatches FROM (SELECT case_month,source_code,SUM(total_cases) n FROM v_public_month_groups GROUP BY 1,2) a RIGHT JOIN stat_monthly b USING(case_month,source_code) WHERE NOT (a.n<=>b.total_cases);
