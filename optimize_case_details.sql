USE crime_management;
CREATE OR REPLACE SQL SECURITY DEFINER VIEW v_case_details AS
SELECT c.*,d.district_name,p.police_name,p.badge_no,dep.department_name
FROM (SELECT fn_actor_user_id() uid,fn_actor_district_id() did,fn_has_permission('case.read') rd,fn_has_permission('case.manage_district') mgr,SUBSTRING_INDEX(SESSION_USER(),'@',1)='root' admin_user LIMIT 1) a
JOIN crime_case c JOIN district d ON d.district_id=c.district_id
LEFT JOIN police p ON p.police_id=c.lead_police_id
LEFT JOIN department dep ON dep.department_id=p.department_id
WHERE a.rd AND (a.admin_user OR p.user_id=a.uid OR (a.mgr AND c.district_id=a.did));
