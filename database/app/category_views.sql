USE crime_management;
CREATE TABLE stat_category (
 mapping_id SMALLINT UNSIGNED NOT NULL,
 case_year SMALLINT NOT NULL,
 total_cases BIGINT NOT NULL,
 PRIMARY KEY(mapping_id,case_year),
 FOREIGN KEY(mapping_id) REFERENCES crime_type_mapping(mapping_id)
) ENGINE=InnoDB;
DELIMITER //
CREATE TRIGGER offense_stat_ai AFTER INSERT ON source_crime_offense FOR EACH ROW BEGIN
 IF NEW.mapping_id IS NOT NULL THEN
 INSERT INTO stat_category VALUES(NEW.mapping_id,YEAR(NEW.event_at),1) ON DUPLICATE KEY UPDATE total_cases=total_cases+1;
 END IF;
END//
CREATE TRIGGER offense_stat_ad AFTER DELETE ON source_crime_offense FOR EACH ROW BEGIN
 UPDATE stat_category SET total_cases=total_cases-1 WHERE mapping_id=OLD.mapping_id AND case_year=YEAR(OLD.event_at);
END//
CREATE TRIGGER offense_stat_au AFTER UPDATE ON source_crime_offense FOR EACH ROW BEGIN
 UPDATE stat_category SET total_cases=total_cases-1 WHERE mapping_id=OLD.mapping_id AND case_year=YEAR(OLD.event_at);
 IF NEW.mapping_id IS NOT NULL THEN
 INSERT INTO stat_category VALUES(NEW.mapping_id,YEAR(NEW.event_at),1) ON DUPLICATE KEY UPDATE total_cases=total_cases+1;
 END IF;
END//
DELIMITER ;
LOCK TABLES source_crime_offense READ,stat_category WRITE,crime_type_mapping READ;
INSERT INTO stat_category SELECT mapping_id,YEAR(event_at),COUNT(*) FROM source_crime_offense FORCE INDEX(ix_map_time) WHERE mapping_id IS NOT NULL GROUP BY mapping_id,YEAR(event_at) ON DUPLICATE KEY UPDATE total_cases=VALUES(total_cases);
UNLOCK TABLES;
CREATE SQL SECURITY DEFINER VIEW v_category_stats AS
SELECT m.mapping_id,m.source_code,m.source_crime_code,m.source_crime_desc,m.source_category,c.category_code,c.nature,c.category_name,t.case_year,t.total_cases
FROM (SELECT fn_has_permission('public.read') allowed LIMIT 1) a JOIN stat_category t ON a.allowed=1 JOIN crime_type_mapping m USING(mapping_id) JOIN crime_category c USING(category_id) WHERE t.total_cases>0;
GRANT SELECT ON crime_management.v_category_stats TO 'crime_manager'@'%','crime_officer'@'%','crime_public'@'%','crime_technician'@'%';
CREATE SQL SECURITY DEFINER VIEW v_category_events AS
SELECT o.mapping_id,o.event_at,o.source_event_id,o.part_category,e.source_case_no,e.source_area,e.address,e.reported_time,m.source_code,m.source_crime_code,m.source_crime_desc,m.source_category,c.nature,c.category_code,c.category_name
FROM (SELECT fn_has_permission('source.read') allowed LIMIT 1) a
STRAIGHT_JOIN source_crime_offense o ON a.allowed=1
STRAIGHT_JOIN source_crime_event e ON e.source_event_id=o.source_event_id
STRAIGHT_JOIN crime_type_mapping m ON m.mapping_id=o.mapping_id
STRAIGHT_JOIN crime_category c ON c.category_id=m.category_id;
GRANT SELECT ON crime_management.v_category_events TO 'crime_manager'@'%','crime_technician'@'%';
SELECT category_code,category_name,sum(total_cases) FROM v_category_stats GROUP BY category_code,category_name ORDER BY category_code;
CREATE SQL SECURITY DEFINER VIEW v_source_classified AS
SELECT e.source_case_no,e.event_time AS case_time,e.reported_time,e.source_area,e.address,m.source_code,m.source_crime_desc AS case_type,m.source_crime_code,o.part_category,c.nature,c.category_code,c.category_name
FROM (SELECT fn_has_permission('source.read') allowed LIMIT 1) a
STRAIGHT_JOIN source_crime_event e FORCE INDEX(ix_source_event_time) ON a.allowed=1
STRAIGHT_JOIN case_source_link l ON l.source_event_id=e.source_event_id AND l.link_type='primary'
STRAIGHT_JOIN source_crime_offense o ON o.source_event_id=e.source_event_id
STRAIGHT_JOIN crime_type_mapping m ON m.mapping_id=o.mapping_id
STRAIGHT_JOIN crime_category c ON c.category_id=m.category_id;
GRANT SELECT ON crime_management.v_source_classified TO 'crime_manager'@'%','crime_technician'@'%';
CREATE SQL SECURITY DEFINER VIEW v_workbench_classified AS
SELECT d.*,m.source_crime_desc,m.source_crime_code,c.nature,c.category_code,c.category_name
FROM v_case_details d LEFT JOIN case_source_link l ON l.case_id=d.case_id AND l.link_type='primary'
LEFT JOIN source_crime_offense o ON o.source_event_id=l.source_event_id
LEFT JOIN crime_type_mapping m ON m.mapping_id=o.mapping_id
LEFT JOIN crime_category c ON c.category_id=m.category_id;
GRANT SELECT ON crime_management.v_workbench_classified TO 'crime_manager'@'%','crime_officer'@'%';
