USE crime_management;
CREATE TABLE workbench_region(user_id INT UNSIGNED NOT NULL,region_code VARCHAR(5) NOT NULL,PRIMARY KEY(user_id,region_code),FOREIGN KEY(user_id) REFERENCES user_account(user_id),CHECK(region_code IN ('LAPD','LASD')));
INSERT INTO workbench_region SELECT user_id,'LAPD' FROM user_account WHERE user_name IN ('officer_demo','manager_demo');
INSERT INTO workbench_region SELECT user_id,'LASD' FROM user_account WHERE user_name IN ('officer_second_demo','manager_demo');
CREATE SQL SECURITY DEFINER VIEW v_authorized_district AS
SELECT d.district_id,d.district_name,w.region_code,a.uid,a.mgr
FROM (SELECT fn_actor_user_id() uid,fn_has_permission('case.read') rd,fn_has_permission('case.manage_district') mgr,fn_actor_district_id() did LIMIT 1) a
JOIN workbench_region w ON w.user_id=a.uid
JOIN district d ON w.region_code=SUBSTRING_INDEX(d.district_code,'-',1)
WHERE a.rd AND (a.mgr OR (SELECT count(*) FROM workbench_region x WHERE x.user_id=a.uid)=1)
UNION ALL
SELECT d.district_id,d.district_name,'LOCAL',a.uid,a.mgr
FROM (SELECT fn_actor_user_id() uid,fn_has_permission('case.read') rd,fn_has_permission('case.manage_district') mgr,fn_actor_district_id() did LIMIT 1) a
JOIN district d ON a.did=d.district_id WHERE a.rd AND d.district_code IN ('DEMO001','DEMO002');
CREATE OR REPLACE SQL SECURITY DEFINER VIEW v_region_cases AS
SELECT c.*,d.district_name,p.police_name,p.user_id AS owner_id,SUBSTRING_INDEX(d.district_code,'-',1) region_code
FROM crime_case c JOIN district d USING(district_id) LEFT JOIN police p FORCE INDEX(PRIMARY) ON p.police_id=c.lead_police_id
WHERE c.district_id IN (SELECT district_id FROM v_authorized_district WHERE region_code<>'LOCAL' OR mgr=1)
 OR (c.lead_police_id IN (SELECT p2.police_id FROM police p2 JOIN v_authorized_district a ON a.uid=p2.user_id WHERE a.region_code='LOCAL') AND c.district_id IN (SELECT district_id FROM v_authorized_district WHERE region_code='LOCAL'));
CREATE SQL SECURITY DEFINER VIEW v_region_summary AS
SELECT a.region_code,SUM(s.total_cases) total,SUM(s.closed_cases) closed,COUNT(*) areas
FROM v_authorized_district a JOIN stat_district s USING(district_id) WHERE s.total_cases>0 AND (a.region_code<>'LOCAL' OR a.mgr=1) GROUP BY a.region_code
UNION ALL
SELECT 'LOCAL',COUNT(*),COALESCE(SUM(c.case_status='closed'),0),COUNT(DISTINCT c.district_id)
FROM v_authorized_district a JOIN police p ON p.user_id=a.uid JOIN crime_case c ON c.lead_police_id=p.police_id AND c.district_id=a.district_id WHERE a.region_code='LOCAL' AND a.mgr=0;
CREATE OR REPLACE SQL SECURITY DEFINER VIEW v_region_targets AS
SELECT DISTINCT a.region_code,p.police_id,p.police_name FROM v_authorized_district a
JOIN workbench_region w ON a.region_code=w.region_code JOIN police p ON p.user_id=w.user_id
JOIN user_account u ON u.user_id=w.user_id AND u.account_status='active'
JOIN user_role ur ON ur.user_id=u.user_id JOIN role ro ON ro.role_id=ur.role_id AND ro.role_code='officer'
WHERE a.mgr=1;
GRANT SELECT ON crime_management.v_region_cases TO 'crime_officer'@'%','crime_manager'@'%';
GRANT SELECT ON crime_management.v_region_summary TO 'crime_officer'@'%','crime_manager'@'%';
GRANT SELECT ON crime_management.v_authorized_district TO 'crime_officer'@'%','crime_manager'@'%';
GRANT SELECT ON crime_management.v_region_targets TO 'crime_manager'@'%';
USE crime_management;
CREATE SQL SECURITY DEFINER VIEW v_region_detail AS
SELECT d.*,e.source_case_no,e.source_area,e.reported_time,e.event_time,e.address AS source_address,m.source_code,m.source_category,o.part_category,m.source_crime_desc,m.source_crime_code,c.nature,c.category_code,c.category_name,sd.source_status_code,sd.source_status_desc,sd.source_status_cn
FROM v_region_cases d LEFT JOIN case_source_link l ON l.case_id=d.case_id AND l.link_type='primary'
LEFT JOIN source_crime_event e ON e.source_event_id=l.source_event_id
LEFT JOIN source_crime_offense o ON o.source_event_id=l.source_event_id
LEFT JOIN crime_type_mapping m ON m.mapping_id=o.mapping_id
LEFT JOIN crime_category c ON c.category_id=m.category_id
LEFT JOIN source_event_status es ON es.source_event_id=o.source_event_id
LEFT JOIN source_status_dict sd ON sd.status_id=es.status_id;
GRANT SELECT ON crime_management.v_region_detail TO 'crime_officer'@'%','crime_manager'@'%';
