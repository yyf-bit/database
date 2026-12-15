USE crime_management;
CREATE TABLE stat_overview (id TINYINT,total_cases BIGINT NOT NULL,closed_cases BIGINT NOT NULL,PRIMARY KEY(id)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
CREATE TABLE stat_source (source_code VARCHAR(5),total_cases BIGINT NOT NULL,closed_cases BIGINT NOT NULL,PRIMARY KEY(source_code)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
CREATE TABLE stat_yearly (case_year SMALLINT,source_code VARCHAR(5),total_cases BIGINT NOT NULL,closed_cases BIGINT NOT NULL,PRIMARY KEY(case_year,source_code)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
CREATE TABLE stat_monthly (case_month CHAR(7),source_code VARCHAR(5),total_cases BIGINT NOT NULL,closed_cases BIGINT NOT NULL,PRIMARY KEY(case_month,source_code)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
CREATE TABLE stat_district (district_id INT UNSIGNED,total_cases BIGINT NOT NULL,closed_cases BIGINT NOT NULL,PRIMARY KEY(district_id)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
CREATE TABLE stat_crime_type (case_type VARCHAR(30),total_cases BIGINT NOT NULL,closed_cases BIGINT NOT NULL,PRIMARY KEY(case_type)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
DELIMITER //
CREATE PROCEDURE apply_stat_delta(p_case_month CHAR(7),p_source_code VARCHAR(5),p_district_id INT UNSIGNED,p_case_type VARCHAR(30),dn BIGINT,dc BIGINT) MODIFIES SQL DATA BEGIN
  INSERT INTO stat_overview VALUES (1,dn,dc) ON DUPLICATE KEY UPDATE total_cases=total_cases+dn,closed_cases=closed_cases+dc;
  INSERT INTO stat_source VALUES (p_source_code,dn,dc) ON DUPLICATE KEY UPDATE total_cases=total_cases+dn,closed_cases=closed_cases+dc;
  IF dn<0 THEN DELETE FROM stat_source WHERE (source_code)=(p_source_code) AND total_cases=0; END IF;
  INSERT INTO stat_yearly VALUES (LEFT(p_case_month,4),p_source_code,dn,dc) ON DUPLICATE KEY UPDATE total_cases=total_cases+dn,closed_cases=closed_cases+dc;
  IF dn<0 THEN DELETE FROM stat_yearly WHERE (case_year,source_code)=(LEFT(p_case_month,4),p_source_code) AND total_cases=0; END IF;
  INSERT INTO stat_monthly VALUES (p_case_month,p_source_code,dn,dc) ON DUPLICATE KEY UPDATE total_cases=total_cases+dn,closed_cases=closed_cases+dc;
  IF dn<0 THEN DELETE FROM stat_monthly WHERE (case_month,source_code)=(p_case_month,p_source_code) AND total_cases=0; END IF;
  INSERT INTO stat_district VALUES (p_district_id,dn,dc) ON DUPLICATE KEY UPDATE total_cases=total_cases+dn,closed_cases=closed_cases+dc;
  IF dn<0 THEN DELETE FROM stat_district WHERE (district_id)=(p_district_id) AND total_cases=0; END IF;
  INSERT INTO stat_crime_type VALUES (p_case_type,dn,dc) ON DUPLICATE KEY UPDATE total_cases=total_cases+dn,closed_cases=closed_cases+dc;
  IF dn<0 THEN DELETE FROM stat_crime_type WHERE (case_type)=(p_case_type) AND total_cases=0; END IF;
END//
CREATE TRIGGER rollup_insert AFTER INSERT ON web_case_counts FOR EACH ROW BEGIN
CALL apply_stat_delta(NEW.case_month,NEW.source_code,NEW.district_id,NEW.case_type,NEW.total_cases,NEW.closed_cases);
END//
CREATE TRIGGER rollup_update AFTER UPDATE ON web_case_counts FOR EACH ROW BEGIN
IF (NEW.case_month,NEW.source_code,NEW.district_id,NEW.case_type)<>(OLD.case_month,OLD.source_code,OLD.district_id,OLD.case_type) THEN
CALL apply_stat_delta(OLD.case_month,OLD.source_code,OLD.district_id,OLD.case_type,-OLD.total_cases,-OLD.closed_cases);
CALL apply_stat_delta(NEW.case_month,NEW.source_code,NEW.district_id,NEW.case_type,NEW.total_cases,NEW.closed_cases);
ELSE
CALL apply_stat_delta(NEW.case_month,NEW.source_code,NEW.district_id,NEW.case_type,NEW.total_cases-OLD.total_cases,NEW.closed_cases-OLD.closed_cases);
END IF;
END//
CREATE TRIGGER rollup_delete AFTER DELETE ON web_case_counts FOR EACH ROW BEGIN
CALL apply_stat_delta(OLD.case_month,OLD.source_code,OLD.district_id,OLD.case_type,-OLD.total_cases,-OLD.closed_cases);
END//
DELIMITER ;
SET autocommit=0;
LOCK TABLES web_case_counts READ, stat_overview WRITE, stat_source WRITE, stat_yearly WRITE, stat_monthly WRITE, stat_district WRITE, stat_crime_type WRITE;
DELETE FROM stat_overview;
INSERT INTO stat_overview SELECT 1,COALESCE(SUM(total_cases),0),COALESCE(SUM(closed_cases),0) FROM web_case_counts;
DELETE FROM stat_source;
INSERT INTO stat_source SELECT source_code,COALESCE(SUM(total_cases),0),COALESCE(SUM(closed_cases),0) FROM web_case_counts GROUP BY 1;
DELETE FROM stat_yearly;
INSERT INTO stat_yearly SELECT LEFT(case_month,4),source_code,COALESCE(SUM(total_cases),0),COALESCE(SUM(closed_cases),0) FROM web_case_counts GROUP BY 1,2;
DELETE FROM stat_monthly;
INSERT INTO stat_monthly SELECT case_month,source_code,COALESCE(SUM(total_cases),0),COALESCE(SUM(closed_cases),0) FROM web_case_counts GROUP BY 1,2;
DELETE FROM stat_district;
INSERT INTO stat_district SELECT district_id,COALESCE(SUM(total_cases),0),COALESCE(SUM(closed_cases),0) FROM web_case_counts GROUP BY 1;
DELETE FROM stat_crime_type;
INSERT INTO stat_crime_type SELECT case_type,COALESCE(SUM(total_cases),0),COALESCE(SUM(closed_cases),0) FROM web_case_counts GROUP BY 1;
COMMIT;
UNLOCK TABLES;
SET autocommit=1;
CREATE SQL SECURITY DEFINER VIEW v_stat_overview AS SELECT s.* FROM (SELECT fn_has_permission('public.read') allowed LIMIT 1) a JOIN stat_overview s ON a.allowed=1;
GRANT SELECT ON crime_management.v_stat_overview TO 'crime_manager'@'%','crime_officer'@'%','crime_public'@'%','crime_technician'@'%';
CREATE SQL SECURITY DEFINER VIEW v_stat_source AS SELECT s.* FROM (SELECT fn_has_permission('public.read') allowed LIMIT 1) a JOIN stat_source s ON a.allowed=1;
GRANT SELECT ON crime_management.v_stat_source TO 'crime_manager'@'%','crime_officer'@'%','crime_public'@'%','crime_technician'@'%';
CREATE SQL SECURITY DEFINER VIEW v_stat_yearly AS SELECT s.* FROM (SELECT fn_has_permission('public.read') allowed LIMIT 1) a JOIN stat_yearly s ON a.allowed=1;
GRANT SELECT ON crime_management.v_stat_yearly TO 'crime_manager'@'%','crime_officer'@'%','crime_public'@'%','crime_technician'@'%';
CREATE SQL SECURITY DEFINER VIEW v_stat_monthly AS SELECT s.* FROM (SELECT fn_has_permission('public.read') allowed LIMIT 1) a JOIN stat_monthly s ON a.allowed=1;
GRANT SELECT ON crime_management.v_stat_monthly TO 'crime_manager'@'%','crime_officer'@'%','crime_public'@'%','crime_technician'@'%';
CREATE SQL SECURITY DEFINER VIEW v_stat_district AS SELECT s.*,d.district_name FROM (SELECT fn_has_permission('public.read') allowed LIMIT 1) a JOIN stat_district s ON a.allowed=1 JOIN district d ON d.district_id=s.district_id WHERE s.total_cases>0;
GRANT SELECT ON crime_management.v_stat_district TO 'crime_manager'@'%','crime_officer'@'%','crime_public'@'%','crime_technician'@'%';
CREATE SQL SECURITY DEFINER VIEW v_stat_crime_type AS SELECT s.* FROM (SELECT fn_has_permission('public.read') allowed LIMIT 1) a JOIN stat_crime_type s ON a.allowed=1;
GRANT SELECT ON crime_management.v_stat_crime_type TO 'crime_manager'@'%','crime_officer'@'%','crime_public'@'%','crime_technician'@'%';
SELECT 'stat_overview' AS layer, COUNT(*) AS groups_count,SUM(total_cases) AS cases_count,SUM(closed_cases) AS closed_count FROM stat_overview UNION ALL
SELECT 'stat_source' AS layer, COUNT(*) AS groups_count,SUM(total_cases) AS cases_count,SUM(closed_cases) AS closed_count FROM stat_source UNION ALL
SELECT 'stat_yearly' AS layer, COUNT(*) AS groups_count,SUM(total_cases) AS cases_count,SUM(closed_cases) AS closed_count FROM stat_yearly UNION ALL
SELECT 'stat_monthly' AS layer, COUNT(*) AS groups_count,SUM(total_cases) AS cases_count,SUM(closed_cases) AS closed_count FROM stat_monthly UNION ALL
SELECT 'stat_district' AS layer, COUNT(*) AS groups_count,SUM(total_cases) AS cases_count,SUM(closed_cases) AS closed_count FROM stat_district UNION ALL
SELECT 'stat_crime_type' AS layer, COUNT(*) AS groups_count,SUM(total_cases) AS cases_count,SUM(closed_cases) AS closed_count FROM stat_crime_type;

