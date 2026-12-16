CREATE TABLE IF NOT EXISTS victim_profile(
 case_id INT UNSIGNED PRIMARY KEY,
 age TINYINT UNSIGNED, sex VARCHAR(8), descent VARCHAR(8),
 FOREIGN KEY(case_id) REFERENCES crime_case(case_id) ON DELETE CASCADE);
CREATE TABLE IF NOT EXISTS victim_summary(
 area VARCHAR(80), category_name VARCHAR(120), age_band TINYINT, sex_group CHAR(1), n INT UNSIGNED);
START TRANSACTION;
DELETE FROM victim_summary;
DELETE FROM victim_profile;
INSERT INTO victim_profile
 SELECT c.case_id,i.age,i.sex,i.descent FROM incoming i JOIN crime_case c ON c.case_no=i.no;
INSERT INTO victim_summary
 SELECT COALESCE(NULLIF(i.area,''),'未知'),COALESCE(k.category_name,'未分类'),
 CASE WHEN i.age IS NULL THEN 0 WHEN i.age<18 THEN 1 WHEN i.age<25 THEN 2 WHEN i.age<35 THEN 3 WHEN i.age<45 THEN 4 WHEN i.age<60 THEN 5 ELSE 6 END,
 CASE WHEN UPPER(i.sex) IN ('M','F') THEN UPPER(i.sex) ELSE 'X' END,COUNT(*)
 FROM incoming i JOIN crime_case c ON c.case_no=i.no
 LEFT JOIN (SELECT source_crime_code,MIN(category_id) category_id FROM crime_type_mapping WHERE source_code='LAPD' GROUP BY source_crime_code HAVING COUNT(DISTINCT category_id)=1) m ON m.source_crime_code=i.code
 LEFT JOIN crime_category k USING(category_id) GROUP BY 1,2,3,4;
CREATE TEMPORARY TABLE victim_guard(ok INT CHECK(ok=1));
INSERT INTO victim_guard SELECT COUNT(*)>0 AND COUNT(*)=(SELECT COUNT(*) FROM victim_profile) AND COUNT(*)=(SELECT SUM(n) FROM victim_summary) FROM incoming;
COMMIT;
CREATE OR REPLACE SQL SECURITY DEFINER VIEW v_victim_detail AS
 SELECT p.* FROM victim_profile p JOIN v_region_cases c USING(case_id) WHERE fn_has_permission('case.read');
GRANT SELECT ON crime_management.v_victim_detail TO 'crime_manager'@'%','crime_officer'@'%';
CREATE OR REPLACE SQL SECURITY DEFINER VIEW v_victim_summary AS
 SELECT v.area,v.category_name,v.age_band,v.sex_group,v.n
 FROM (SELECT fn_has_permission('public.read') AS allowed LIMIT 1) access_check
 STRAIGHT_JOIN victim_summary v ON access_check.allowed=1;
GRANT SELECT ON crime_management.v_victim_summary TO 'crime_public'@'%';
SELECT COUNT(*) profiles,COUNT(age) known_age FROM victim_profile;
SELECT category_name,SUM(n) FROM victim_summary GROUP BY category_name;
