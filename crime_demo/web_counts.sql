USE crime_management;
CREATE TABLE web_case_counts (
 case_month CHAR(7), source_code VARCHAR(5),district_id INT UNSIGNED,case_type VARCHAR(30),
 total_cases INT NOT NULL,closed_cases INT NOT NULL,
 PRIMARY KEY(case_month,source_code,district_id,case_type)
) ENGINE=InnoDB;
DELIMITER //
CREATE TRIGGER web_counts_insert AFTER INSERT ON crime_case FOR EACH ROW BEGIN
INSERT INTO web_case_counts VALUES(DATE_FORMAT(NEW.case_time,'%Y-%m'),IF(SUBSTRING_INDEX(NEW.case_no,':',1) IN ('LAPD','LASD'),SUBSTRING_INDEX(NEW.case_no,':',1),'OTHER'),NEW.district_id,NEW.case_type,1,NEW.case_status='closed') ON DUPLICATE KEY UPDATE total_cases=total_cases+1,closed_cases=closed_cases+(NEW.case_status='closed');
END//
CREATE TRIGGER web_counts_delete AFTER DELETE ON crime_case FOR EACH ROW BEGIN
UPDATE web_case_counts SET total_cases=total_cases-1,closed_cases=closed_cases-(OLD.case_status='closed') WHERE (case_month,source_code,district_id,case_type)=(DATE_FORMAT(OLD.case_time,'%Y-%m'),IF(SUBSTRING_INDEX(OLD.case_no,':',1) IN ('LAPD','LASD'),SUBSTRING_INDEX(OLD.case_no,':',1),'OTHER'),OLD.district_id,OLD.case_type);
DELETE FROM web_case_counts WHERE (case_month,source_code,district_id,case_type)=(DATE_FORMAT(OLD.case_time,'%Y-%m'),IF(SUBSTRING_INDEX(OLD.case_no,':',1) IN ('LAPD','LASD'),SUBSTRING_INDEX(OLD.case_no,':',1),'OTHER'),OLD.district_id,OLD.case_type) AND total_cases=0;
END//
CREATE TRIGGER web_counts_update AFTER UPDATE ON crime_case FOR EACH ROW BEGIN
UPDATE web_case_counts SET total_cases=total_cases-1,closed_cases=closed_cases-(OLD.case_status='closed') WHERE (case_month,source_code,district_id,case_type)=(DATE_FORMAT(OLD.case_time,'%Y-%m'),IF(SUBSTRING_INDEX(OLD.case_no,':',1) IN ('LAPD','LASD'),SUBSTRING_INDEX(OLD.case_no,':',1),'OTHER'),OLD.district_id,OLD.case_type);
DELETE FROM web_case_counts WHERE (case_month,source_code,district_id,case_type)=(DATE_FORMAT(OLD.case_time,'%Y-%m'),IF(SUBSTRING_INDEX(OLD.case_no,':',1) IN ('LAPD','LASD'),SUBSTRING_INDEX(OLD.case_no,':',1),'OTHER'),OLD.district_id,OLD.case_type) AND total_cases=0;
INSERT INTO web_case_counts VALUES(DATE_FORMAT(NEW.case_time,'%Y-%m'),IF(SUBSTRING_INDEX(NEW.case_no,':',1) IN ('LAPD','LASD'),SUBSTRING_INDEX(NEW.case_no,':',1),'OTHER'),NEW.district_id,NEW.case_type,1,NEW.case_status='closed') ON DUPLICATE KEY UPDATE total_cases=total_cases+1,closed_cases=closed_cases+(NEW.case_status='closed');
END//
DELIMITER ;
LOCK TABLES crime_case AS c READ, web_case_counts WRITE;
DELETE FROM web_case_counts;
INSERT INTO web_case_counts SELECT DATE_FORMAT(c.case_time,'%Y-%m'),IF(SUBSTRING_INDEX(c.case_no,':',1) IN ('LAPD','LASD'),SUBSTRING_INDEX(c.case_no,':',1),'OTHER'),c.district_id,c.case_type,COUNT(*),SUM(c.case_status='closed') FROM crime_case c GROUP BY 1,2,3,4;
UNLOCK TABLES;
CREATE SQL SECURITY DEFINER VIEW v_web_counts AS
SELECT w.* FROM (SELECT fn_has_permission('public.read') allowed LIMIT 1) a JOIN web_case_counts w ON a.allowed=1;
GRANT SELECT ON crime_management.v_web_counts TO 'crime_manager'@'%','crime_officer'@'%','crime_public'@'%','crime_technician'@'%';
SELECT source_code,SUM(total_cases) FROM web_case_counts GROUP BY source_code;
CREATE OR REPLACE SQL SECURITY DEFINER VIEW v_web_district_counts AS SELECT w.*,d.district_name FROM v_web_counts w JOIN district d USING(district_id); GRANT SELECT ON crime_management.v_web_district_counts TO 'crime_manager'@'%','crime_officer'@'%','crime_public'@'%','crime_technician'@'%';
