-- Multi-source extension for crime_management
-- Sources: LAPD, LASD; source data is kept before normalization.
USE crime_management;

CREATE TABLE IF NOT EXISTS crime_source (
  source_id SMALLINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  source_code VARCHAR(20) NOT NULL UNIQUE,
  source_name VARCHAR(100) NOT NULL,
  source_url VARCHAR(500) NOT NULL,
  year_start SMALLINT NOT NULL,
  year_end SMALLINT NOT NULL
) ENGINE=InnoDB;

INSERT IGNORE INTO crime_source(source_code,source_name,source_url,year_start,year_end) VALUES
 ('LAPD','Los Angeles Police Department','https://data.lacity.org/Public-Safety/Crime-Data-from-2020-to-2024/2nrs-mtv8',2020,2024),
 ('LASD','Los Angeles County Sheriff Department','https://lasd.org/transparency/part1and2crimedata/',2020,2024);

CREATE TABLE IF NOT EXISTS source_crime_event (
  source_event_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  source_id SMALLINT UNSIGNED NOT NULL,
  source_case_no VARCHAR(80) NOT NULL,
  event_time DATETIME NULL,
  reported_time DATETIME NULL,
  crime_type VARCHAR(120) NULL,
  source_area VARCHAR(120) NULL,
  address VARCHAR(255) NULL,
  raw_payload JSON NULL,
  UNIQUE KEY uq_source_case(source_id,source_case_no),
  KEY ix_source_time(source_id,event_time),
  CONSTRAINT fk_source_event_source FOREIGN KEY(source_id) REFERENCES crime_source(source_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS source_crime_offense (
  offense_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  source_event_id BIGINT UNSIGNED NOT NULL,
  offense_code VARCHAR(40) NULL,
  offense_type VARCHAR(120) NULL,
  offense_desc VARCHAR(255) NULL,
  UNIQUE KEY uq_event_offense(source_event_id,offense_code,offense_type),
  CONSTRAINT fk_offense_event FOREIGN KEY(source_event_id) REFERENCES source_crime_event(source_event_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS case_source_link (
  case_id INT UNSIGNED NOT NULL,
  source_event_id BIGINT UNSIGNED NOT NULL,
  link_type ENUM('primary','duplicate','related') NOT NULL DEFAULT 'primary',
  PRIMARY KEY(case_id,source_event_id),
  CONSTRAINT fk_link_case FOREIGN KEY(case_id) REFERENCES crime_case(case_id),
  CONSTRAINT fk_link_event FOREIGN KEY(source_event_id) REFERENCES source_crime_event(source_event_id)
) ENGINE=InnoDB;

INSERT IGNORE INTO role(role_code,role_name) VALUES
 ('regional_manager','区域负责人'),('public','公众');

INSERT IGNORE INTO permission(permission_code,permission_name) VALUES
 ('source.read','查看来源数据'),('source.import','导入来源数据'),
 ('regional.read','查看负责区域全部案件'),('case.assign_self','仅维护本人案件');

INSERT IGNORE INTO role_permission(role_id,permission_id)
SELECT r.role_id,p.permission_id FROM role r JOIN permission p
WHERE r.role_code IN ('technician','manager','regional_manager')
  AND p.permission_code IN ('source.read','regional.read');
INSERT IGNORE INTO role_permission(role_id,permission_id)
SELECT r.role_id,p.permission_id FROM role r JOIN permission p
WHERE r.role_code='technician' AND p.permission_code='source.import';

-- Source-based district codes are longer than the original demo codes.
ALTER TABLE district MODIFY COLUMN district_code VARCHAR(32) NOT NULL;
ALTER TABLE district MODIFY COLUMN district_name VARCHAR(150) NOT NULL;

-- Normalized event import. Run after loading source_crime_event.
INSERT INTO district(district_name,district_code)
SELECT DISTINCT CONCAT(s.source_name,' / ',COALESCE(e.source_area,'UNKNOWN')),
       CONCAT(s.source_code,'-',LEFT(SHA2(COALESCE(e.source_area,'UNKNOWN'),256),8))
FROM source_crime_event e JOIN crime_source s ON s.source_id=e.source_id
WHERE YEAR(e.event_time) BETWEEN 2020 AND 2024
ON DUPLICATE KEY UPDATE district_name=VALUES(district_name);

INSERT IGNORE INTO crime_case(case_no,case_type,case_time,district_id,address,case_status,file_time,case_desc)
SELECT CONCAT(s.source_code,':',e.source_case_no),
       LEFT(COALESCE(e.crime_type,'UNKNOWN'),30),
       COALESCE(e.event_time,e.reported_time), d.district_id,
       LEFT(COALESCE(e.address,'UNKNOWN'),200), 'filed',
       GREATEST(COALESCE(e.reported_time,e.event_time),COALESCE(e.event_time,e.reported_time)),
       CONCAT('Imported from ',s.source_code,'; source event id=',e.source_event_id)
FROM source_crime_event e JOIN crime_source s ON s.source_id=e.source_id
JOIN district d ON d.district_code=CONCAT(s.source_code,'-',LEFT(SHA2(COALESCE(e.source_area,'UNKNOWN'),256),8))
WHERE COALESCE(e.event_time,e.reported_time) IS NOT NULL
  AND YEAR(COALESCE(e.event_time,e.reported_time)) BETWEEN 2020 AND 2024;

INSERT IGNORE INTO case_source_link(case_id,source_event_id)
SELECT c.case_id,e.source_event_id
FROM crime_case c JOIN source_crime_event e
  ON c.case_no=CONCAT((SELECT source_code FROM crime_source WHERE source_id=e.source_id),':',e.source_case_no);

SET @source_index_sql=IF(EXISTS(SELECT 1 FROM information_schema.statistics WHERE table_schema=DATABASE() AND table_name='source_crime_event' AND index_name='ix_source_event_time'),'DO 0','CREATE INDEX ix_source_event_time ON source_crime_event(event_time)');
PREPARE source_index_stmt FROM @source_index_sql;
EXECUTE source_index_stmt;
DEALLOCATE PREPARE source_index_stmt;
CREATE OR REPLACE SQL SECURITY DEFINER VIEW v_source_case_search AS
SELECT e.source_case_no,e.crime_type AS case_type,e.event_time AS case_time,
       e.address,e.source_area,e.reported_time,s.source_code,s.source_name
FROM source_crime_event e FORCE INDEX (ix_source_event_time)
STRAIGHT_JOIN crime_source s ON s.source_id=e.source_id
STRAIGHT_JOIN case_source_link l ON l.source_event_id=e.source_event_id
STRAIGHT_JOIN (SELECT fn_has_permission('source.read') allowed LIMIT 1) auth ON auth.allowed=1;
GRANT SELECT ON crime_management.v_source_case_search TO 'crime_manager','crime_technician';

CREATE OR REPLACE VIEW v_public_source_statistics AS
SELECT s.source_code,s.source_name,YEAR(c.case_time) AS case_year,
       d.district_name,c.case_type,COUNT(*) AS event_count
FROM crime_case c JOIN district d ON d.district_id=c.district_id
JOIN case_source_link l ON l.case_id=c.case_id
JOIN source_crime_event e ON e.source_event_id=l.source_event_id
JOIN crime_source s ON s.source_id=e.source_id
GROUP BY s.source_code,s.source_name,YEAR(c.case_time),d.district_name,c.case_type;

-- CSV loading templates. Adjust file paths and source-specific columns before execution.
-- LOAD DATA LOCAL INFILE 'lapd_2020_2024.csv' INTO TABLE source_crime_event ...;
-- LOAD DATA LOCAL INFILE 'lasd_2020_2024.csv' INTO TABLE source_crime_event ...;
