-- 在 MySQL Workbench 中连接 Local instance MySQL80 后执行。
-- 若 LOCAL INFILE 被禁用，请先在连接设置中允许 Local INFILE。
USE crime_management;

ALTER TABLE district MODIFY COLUMN district_code VARCHAR(32) NOT NULL;
ALTER TABLE district MODIFY COLUMN district_name VARCHAR(150) NOT NULL;

SET FOREIGN_KEY_CHECKS=0;
DROP TABLE IF EXISTS stg_lapd, stg_lasd;
SET FOREIGN_KEY_CHECKS=1;

CREATE TABLE stg_lapd (
 dr_no VARCHAR(40), date_rptd DATETIME, date_occ DATETIME, area_name VARCHAR(100),
 rpt_dist_no VARCHAR(30), crm_cd_desc VARCHAR(150), location VARCHAR(255)
) ENGINE=InnoDB;

CREATE TABLE stg_lasd (
 lurn_sak VARCHAR(60), incident_date DATETIME, reported_date DATETIME,
 category VARCHAR(150), stat_desc VARCHAR(255), address VARCHAR(255),
 reporting_district VARCHAR(60), unit_name VARCHAR(100), incident_id VARCHAR(80)
) ENGINE=InnoDB;

-- LAPD CSV: DR_NO,Date Rptd,DATE OCC,TIME OCC,AREA,AREA NAME,Rpt Dist No,...,Crm Cd Desc,...,LOCATION
LOAD DATA LOCAL INFILE 'E:/26_full/数据库/新建文件夹/data/lapd_2020_2024.csv'
INTO TABLE stg_lapd
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(@dr,@rpt,@occ,@time,@area,@area_name,@dist,@part,@crm,@crm_desc,@mocodes,@age,@sex,@descent,@premis,@premis_desc,@weapon,@weapon_desc,@status,@status_desc,@crm1,@crm2,@crm3,@crm4,@location,@cross,@lat,@lon)
SET dr_no=NULLIF(@dr,''),
    date_rptd=STR_TO_DATE(NULLIF(@rpt,''),'%Y %b %d %h:%i:%s %p'),
    date_occ=STR_TO_DATE(CONCAT(LEFT(@occ,11),' ',LPAD(@time,4)),'%Y %b %d %H%i'),
    area_name=NULLIF(@area_name,''), rpt_dist_no=NULLIF(@dist,''),
    crm_cd_desc=NULLIF(@crm_desc,''), location=NULLIF(@location,'');

-- LASD CSV: LURN_SAK,INCIDENT_DATE,INCIDENT_REPORTED_DATE,CATEGORY,STAT,STAT_DESC,ADDRESS,...
LOAD DATA LOCAL INFILE 'E:/26_full/数据库/新建文件夹/data/lasd_2020.csv'
INTO TABLE stg_lasd
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(@sak,@incident,@reported,@category,@stat,@stat_desc,@address,@street,@city,@zip,@incident_id,@reporting,@seq,@gang,@unit_id,@unit_name,@lon,@lat,@part_category)
SET lurn_sak=NULLIF(@sak,''),
    incident_date=STR_TO_DATE(NULLIF(@incident,''),'%m/%d/%Y %h:%i:%s %p'),
    reported_date=STR_TO_DATE(NULLIF(@reported,''),'%m/%d/%Y'),
    category=NULLIF(@category,''), stat_desc=NULLIF(@stat_desc,''), address=NULLIF(@address,''),
    reporting_district=NULLIF(@reporting,''), unit_name=NULLIF(@unit_name,''), incident_id=NULLIF(@incident_id,'');

LOAD DATA LOCAL INFILE 'E:/26_full/数据库/新建文件夹/data/lasd_2021.csv' INTO TABLE stg_lasd FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS
(@sak,@incident,@reported,@category,@stat,@stat_desc,@address,@street,@city,@zip,@incident_id,@reporting,@seq,@gang,@unit_id,@unit_name,@lon,@lat,@part_category)
SET lurn_sak=NULLIF(@sak,''),incident_date=STR_TO_DATE(NULLIF(@incident,''),'%m/%d/%Y %h:%i:%s %p'),reported_date=STR_TO_DATE(NULLIF(@reported,''),'%m/%d/%Y'),category=NULLIF(@category,''),stat_desc=NULLIF(@stat_desc,''),address=NULLIF(@address,''),reporting_district=NULLIF(@reporting,''),unit_name=NULLIF(@unit_name,''),incident_id=NULLIF(@incident_id,'');
LOAD DATA LOCAL INFILE 'E:/26_full/数据库/新建文件夹/data/lasd_2022.csv' INTO TABLE stg_lasd FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS
(@sak,@incident,@reported,@category,@stat,@stat_desc,@address,@street,@city,@zip,@incident_id,@reporting,@seq,@gang,@unit_id,@unit_name,@lon,@lat,@part_category)
SET lurn_sak=NULLIF(@sak,''),incident_date=STR_TO_DATE(NULLIF(@incident,''),'%m/%d/%Y %h:%i:%s %p'),reported_date=STR_TO_DATE(NULLIF(@reported,''),'%m/%d/%Y'),category=NULLIF(@category,''),stat_desc=NULLIF(@stat_desc,''),address=NULLIF(@address,''),reporting_district=NULLIF(@reporting,''),unit_name=NULLIF(@unit_name,''),incident_id=NULLIF(@incident_id,'');
LOAD DATA LOCAL INFILE 'E:/26_full/数据库/新建文件夹/data/lasd_2023.csv' INTO TABLE stg_lasd FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS
(@sak,@incident,@reported,@category,@stat,@stat_desc,@address,@street,@city,@zip,@incident_id,@reporting,@seq,@gang,@unit_id,@unit_name,@lon,@lat,@part_category)
SET lurn_sak=NULLIF(@sak,''),incident_date=STR_TO_DATE(NULLIF(@incident,''),'%m/%d/%Y %h:%i:%s %p'),reported_date=STR_TO_DATE(NULLIF(@reported,''),'%m/%d/%Y'),category=NULLIF(@category,''),stat_desc=NULLIF(@stat_desc,''),address=NULLIF(@address,''),reporting_district=NULLIF(@reporting,''),unit_name=NULLIF(@unit_name,''),incident_id=NULLIF(@incident_id,'');
LOAD DATA LOCAL INFILE 'E:/26_full/数据库/新建文件夹/data/lasd_2024.csv' INTO TABLE stg_lasd FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS
(@sak,@incident,@reported,@category,@stat,@stat_desc,@address,@street,@city,@zip,@incident_id,@reporting,@seq,@gang,@unit_id,@unit_name,@lon,@lat,@part_category)
SET lurn_sak=NULLIF(@sak,''),incident_date=STR_TO_DATE(NULLIF(@incident,''),'%m/%d/%Y %h:%i:%s %p'),reported_date=STR_TO_DATE(NULLIF(@reported,''),'%m/%d/%Y'),category=NULLIF(@category,''),stat_desc=NULLIF(@stat_desc,''),address=NULLIF(@address,''),reporting_district=NULLIF(@reporting,''),unit_name=NULLIF(@unit_name,''),incident_id=NULLIF(@incident_id,'');


DELETE FROM stg_lasd WHERE incident_date IS NULL OR YEAR(incident_date) NOT BETWEEN 2020 AND 2024;
DELETE FROM stg_lapd WHERE date_occ IS NULL OR YEAR(date_occ) NOT BETWEEN 2020 AND 2024;
INSERT IGNORE INTO source_crime_event(source_id,source_case_no,event_time,reported_time,crime_type,source_area,address)
SELECT (SELECT source_id FROM crime_source WHERE source_code='LAPD'),dr_no,date_occ,date_rptd,LEFT(crm_cd_desc,120),LEFT(CONCAT_WS(' / ',area_name,rpt_dist_no),120),LEFT(location,255) FROM stg_lapd WHERE dr_no IS NOT NULL AND date_occ IS NOT NULL;
INSERT IGNORE INTO source_crime_event(source_id,source_case_no,event_time,reported_time,crime_type,source_area,address)
SELECT (SELECT source_id FROM crime_source WHERE source_code='LASD'),COALESCE(incident_id,lurn_sak),incident_date,reported_date,LEFT(CONCAT_WS(' - ',category,stat_desc),120),LEFT(CONCAT_WS(' / ',reporting_district,unit_name),120),LEFT(address,255) FROM stg_lasd WHERE COALESCE(incident_id,lurn_sak) IS NOT NULL AND incident_date IS NOT NULL;

-- 统一案件与来源关联
INSERT INTO district(district_name,district_code)
SELECT DISTINCT CONCAT(s.source_name,' / ',COALESCE(e.source_area,'UNKNOWN')),CONCAT(s.source_code,'-',LEFT(SHA2(COALESCE(e.source_area,'UNKNOWN'),256),8))
FROM source_crime_event e JOIN crime_source s ON s.source_id=e.source_id
WHERE YEAR(e.event_time) BETWEEN 2020 AND 2024
ON DUPLICATE KEY UPDATE district_name=VALUES(district_name);
INSERT IGNORE INTO crime_case(case_no,case_type,case_time,district_id,address,case_status,file_time,case_desc)
SELECT CONCAT(s.source_code,':',e.source_case_no),LEFT(COALESCE(e.crime_type,'UNKNOWN'),30),e.event_time,d.district_id,LEFT(COALESCE(NULLIF(TRIM(e.address),''),'UNKNOWN'),200),'filed',GREATEST(COALESCE(e.reported_time,e.event_time),e.event_time),CONCAT('Imported from ',s.source_code)
FROM source_crime_event e JOIN crime_source s ON s.source_id=e.source_id JOIN district d ON d.district_code=CONCAT(s.source_code,'-',LEFT(SHA2(COALESCE(e.source_area,'UNKNOWN'),256),8))
WHERE YEAR(e.event_time) BETWEEN 2020 AND 2024;
INSERT IGNORE INTO case_source_link(case_id,source_event_id)
SELECT c.case_id,e.source_event_id FROM crime_case c JOIN source_crime_event e ON c.case_no=CONCAT((SELECT source_code FROM crime_source WHERE source_id=e.source_id),':',e.source_case_no);

SELECT s.source_code,COUNT(*) AS imported_events FROM source_crime_event e JOIN crime_source s ON s.source_id=e.source_id GROUP BY s.source_code;
SELECT COUNT(*) AS normalized_cases FROM crime_case WHERE case_no LIKE 'LAPD:%' OR case_no LIKE 'LASD:%';
