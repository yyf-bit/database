USE crime_management;
CREATE SQL SECURITY DEFINER VIEW v_workbench_ids AS
 SELECT c.case_id
 FROM (SELECT fn_has_permission('case.read') rd,fn_actor_user_id() uid LIMIT 1) a
 STRAIGHT_JOIN police p ON p.user_id=a.uid
 STRAIGHT_JOIN crime_case c FORCE INDEX(idx_case_police_status) ON c.lead_police_id=p.police_id
 WHERE a.rd
 UNION DISTINCT
 SELECT c.case_id
 FROM (SELECT fn_has_permission('case.read') rd,fn_has_permission('case.manage_district') mgr,fn_actor_district_id() did LIMIT 1) a
 STRAIGHT_JOIN crime_case c FORCE INDEX(idx_case_district_time) ON c.district_id=a.did
 WHERE a.rd AND a.mgr
 UNION DISTINCT
 SELECT c.case_id FROM (SELECT fn_has_permission('case.read') rd,SUBSTRING_INDEX(USER(),'@',1)='root' admin_user LIMIT 1) a
 STRAIGHT_JOIN crime_case c ON a.rd AND a.admin_user;
CREATE OR REPLACE SQL SECURITY DEFINER VIEW v_case_details AS
 SELECT c.case_id,c.case_no,c.case_type,c.case_time,c.district_id,c.address,c.case_status,c.file_time,c.close_time,c.case_desc,c.lead_police_id,d.district_name,p.police_name,p.badge_no,dep.department_name
 FROM v_workbench_ids ids STRAIGHT_JOIN crime_case c ON c.case_id=ids.case_id
 STRAIGHT_JOIN district d ON d.district_id=c.district_id
 LEFT JOIN police p ON p.police_id=c.lead_police_id
 LEFT JOIN department dep ON dep.department_id=p.department_id;
