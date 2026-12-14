USE crime_management;
CREATE TABLE stat_source_status(status_id TINYINT UNSIGNED,case_year SMALLINT,total_cases BIGINT NOT NULL,PRIMARY KEY(status_id,case_year),FOREIGN KEY(status_id) REFERENCES source_status_dict(status_id)) ENGINE=InnoDB;
INSERT INTO stat_source_status SELECT status_id,case_year,COUNT(*) FROM source_event_status GROUP BY status_id,case_year;
CREATE TRIGGER status_new AFTER INSERT ON source_event_status FOR EACH ROW INSERT INTO stat_source_status VALUES(NEW.status_id,NEW.case_year,1) ON DUPLICATE KEY UPDATE total_cases=total_cases+1;
CREATE TRIGGER status_remove AFTER DELETE ON source_event_status FOR EACH ROW UPDATE stat_source_status SET total_cases=total_cases-1 WHERE status_id=OLD.status_id AND case_year=OLD.case_year;
DELIMITER //
CREATE TRIGGER status_change AFTER UPDATE ON source_event_status FOR EACH ROW BEGIN
 UPDATE stat_source_status SET total_cases=total_cases-1 WHERE status_id=OLD.status_id AND case_year=OLD.case_year;
 INSERT INTO stat_source_status VALUES(NEW.status_id,NEW.case_year,1) ON DUPLICATE KEY UPDATE total_cases=total_cases+1;
END//
DELIMITER ;
CREATE SQL SECURITY DEFINER VIEW v_status_counts AS SELECT d.source_code,d.source_status_code,d.source_status_desc,d.source_status_cn,t.case_year,t.total_cases FROM (SELECT fn_has_permission('public.read') allowed LIMIT 1) a JOIN stat_source_status t ON a.allowed=1 JOIN source_status_dict d USING(status_id) WHERE t.total_cases>0;
GRANT SELECT ON crime_management.v_status_counts TO 'crime_manager'@'%','crime_officer'@'%','crime_public'@'%','crime_technician'@'%';
CREATE OR REPLACE SQL SECURITY DEFINER VIEW v_category_events AS
SELECT o.mapping_id,o.event_at,o.source_event_id,o.part_category,e.source_case_no,e.source_area,e.address,e.reported_time,m.source_code,m.source_crime_code,m.source_crime_desc,m.source_category,c.nature,c.category_code,c.category_name,sd.source_status_code,sd.source_status_desc,sd.source_status_cn
FROM (SELECT fn_has_permission('source.read') allowed LIMIT 1) a
STRAIGHT_JOIN source_crime_offense o ON a.allowed=1
STRAIGHT_JOIN source_crime_event e ON e.source_event_id=o.source_event_id
STRAIGHT_JOIN crime_type_mapping m ON m.mapping_id=o.mapping_id
STRAIGHT_JOIN crime_category c ON c.category_id=m.category_id
LEFT JOIN source_event_status es ON es.source_event_id=o.source_event_id
LEFT JOIN source_status_dict sd ON sd.status_id=es.status_id;
GRANT SELECT ON crime_management.v_category_events TO 'crime_manager'@'%','crime_technician'@'%';
SELECT category_code,category_name,sum(total_cases) FROM v_category_stats GROUP BY category_code,category_name ORDER BY category_code;
CREATE OR REPLACE SQL SECURITY DEFINER VIEW v_source_classified AS
SELECT e.source_case_no,e.event_time AS case_time,e.reported_time,e.source_area,e.address,m.source_code,m.source_crime_desc AS case_type,m.source_crime_code,o.part_category,c.nature,c.category_code,c.category_name,sd.source_status_code,sd.source_status_desc,sd.source_status_cn
FROM (SELECT fn_has_permission('source.read') allowed LIMIT 1) a
STRAIGHT_JOIN source_crime_event e FORCE INDEX(ix_source_event_time) ON a.allowed=1
STRAIGHT_JOIN case_source_link l ON l.source_event_id=e.source_event_id AND l.link_type='primary'
STRAIGHT_JOIN source_crime_offense o ON o.source_event_id=e.source_event_id
STRAIGHT_JOIN crime_type_mapping m ON m.mapping_id=o.mapping_id
STRAIGHT_JOIN crime_category c ON c.category_id=m.category_id
LEFT JOIN source_event_status es ON es.source_event_id=o.source_event_id
LEFT JOIN source_status_dict sd ON sd.status_id=es.status_id;
GRANT SELECT ON crime_management.v_source_classified TO 'crime_manager'@'%','crime_technician'@'%';
CREATE OR REPLACE SQL SECURITY DEFINER VIEW v_workbench_classified AS
SELECT d.*,m.source_crime_desc,m.source_crime_code,c.nature,c.category_code,c.category_name,sd.source_status_code,sd.source_status_desc,sd.source_status_cn
FROM v_case_details d LEFT JOIN case_source_link l ON l.case_id=d.case_id AND l.link_type='primary'
LEFT JOIN source_crime_offense o ON o.source_event_id=l.source_event_id
LEFT JOIN crime_type_mapping m ON m.mapping_id=o.mapping_id
LEFT JOIN crime_category c ON c.category_id=m.category_id
LEFT JOIN source_event_status es ON es.source_event_id=o.source_event_id
LEFT JOIN source_status_dict sd ON sd.status_id=es.status_id;
GRANT SELECT ON crime_management.v_workbench_classified TO 'crime_manager'@'%','crime_officer'@'%';
