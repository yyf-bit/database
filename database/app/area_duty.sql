USE crime_management;
DELETE rp FROM role_permission rp JOIN role r USING(role_id) JOIN permission p USING(permission_id)
WHERE r.role_code='technician' AND p.permission_code IN ('source.read','regional.read');
REVOKE SELECT ON crime_management.v_source_classified FROM 'crime_technician'@'%';
REVOKE SELECT ON crime_management.v_category_events FROM 'crime_technician'@'%';
REVOKE SELECT ON crime_management.v_source_case_search FROM 'crime_technician'@'%';
REVOKE SELECT ON crime_management.v_case_details FROM 'crime_technician'@'%';
REVOKE SELECT ON crime_management.v_case_person_details FROM 'crime_technician'@'%';
REVOKE EXECUTE ON PROCEDURE crime_management.sp_region_assign FROM 'crime_manager'@'%';
CREATE OR REPLACE SQL SECURITY DEFINER VIEW v_area_duty AS
SELECT w.region_code,p.police_name,p.police_id,p.user_id FROM workbench_region w JOIN police p USING(user_id)
JOIN user_account u USING(user_id) WHERE u.user_name IN ('officer_demo','officer_second_demo')
AND w.region_code IN (SELECT region_code FROM v_authorized_district);
GRANT SELECT ON crime_management.v_area_duty TO 'crime_officer'@'%','crime_manager'@'%';
CREATE OR REPLACE SQL SECURITY DEFINER VIEW v_audit_log AS
SELECT l.log_id,u.user_name,l.operation_type,l.target_table,l.target_id,
IF(l.target_table IN ('user_account','user_role','role','workbench_region'),l.operation_desc,NULL) operation_desc,l.operated_at
FROM audit_log l JOIN user_account u USING(user_id) WHERE fn_has_permission('audit.read');
DELIMITER //
CREATE PROCEDURE sp_set_area_duty(IN lapd INT UNSIGNED)
BEGIN
 DECLARE a,b INT UNSIGNED;
 DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
 START TRANSACTION;
 IF NOT fn_has_permission('case.manage_district') OR (SELECT COUNT(DISTINCT region_code) FROM v_authorized_district WHERE region_code IN ('LAPD','LASD'))<>2 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Manager required'; END IF;
 SELECT user_id INTO a FROM user_account WHERE user_name='officer_demo' AND account_status='active' FOR UPDATE;
 SELECT user_id INTO b FROM user_account WHERE user_name='officer_second_demo' AND account_status='active' FOR UPDATE;
 IF a IS NULL OR b IS NULL OR lapd IS NULL OR lapd NOT IN (a,b) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Invalid officer'; END IF;
 UPDATE workbench_region SET region_code=IF(user_id=lapd,'LAPD','LASD') WHERE user_id IN (a,b);
 COMMIT;
END//
CREATE PROCEDURE sp_area_update(IN cid INT UNSIGNED,IN st varchar(20),IN ct DATETIME,IN note TEXT)
BEGIN
 DECLARE did INT UNSIGNED;
 DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
 START TRANSACTION;
 SELECT district_id INTO did FROM crime_case WHERE case_id=cid FOR UPDATE;
 IF NOT fn_has_permission('case.write') OR NOT EXISTS(SELECT 1 FROM v_authorized_district WHERE district_id=did AND region_code IN ('LAPD','LASD')) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Outside area'; END IF;
 UPDATE crime_case SET case_status=st,close_time=ct,case_desc=note WHERE case_id=cid;
 COMMIT;
END//
CREATE PROCEDURE sp_area_create(IN num VARCHAR(30),IN typ VARCHAR(30),IN tm DATETIME,IN did INT UNSIGNED,IN addr VARCHAR(200),IN ft DATETIME,IN note TEXT,OUT cid INT UNSIGNED)
BEGIN
 IF NOT fn_has_permission('case.write') OR NOT EXISTS(SELECT 1 FROM v_authorized_district WHERE district_id=did AND region_code IN ('LAPD','LASD')) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Outside area'; END IF;
 INSERT INTO crime_case(case_no,case_type,case_time,district_id,address,file_time,case_desc) VALUES(num,typ,tm,did,addr,ft,note);
 SET cid=LAST_INSERT_ID();
END//
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_request_analysis_area`(IN p_start DATETIME, IN p_end DATETIME, IN p_district INT UNSIGNED, IN p_type VARCHAR(30), OUT p_id INT UNSIGNED)
BEGIN

    DECLARE v_district INT UNSIGNED;
    IF NOT fn_has_permission('analysis.run') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Analysis denied'; END IF;
    SET v_district=p_district;
    IF p_district IS NOT NULL AND NOT EXISTS(SELECT 1 FROM v_authorized_district WHERE district_id=p_district) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Outside area'; END IF;
    INSERT INTO analysis_request(user_id,start_time,end_time,district_id,case_type)
    VALUES(fn_actor_user_id(),p_start,p_end,v_district,p_type);
    SET p_id=LAST_INSERT_ID();
END//
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_generate_report_area`(IN p_request INT UNSIGNED)
BEGIN

    DECLARE v_user INT UNSIGNED;
    DECLARE v_start DATETIME;
    DECLARE v_end DATETIME;
    DECLARE v_district INT UNSIGNED;
    DECLARE v_type VARCHAR(30);
    DECLARE v_status VARCHAR(20);
    DECLARE v_total BIGINT;
    DECLARE v_closed BIGINT;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
    START TRANSACTION;
    IF NOT fn_has_permission('analysis.run') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Analysis denied'; END IF;
    SELECT user_id,start_time,end_time,district_id,case_type,request_status
    INTO v_user,v_start,v_end,v_district,v_type,v_status FROM analysis_request WHERE request_id=p_request FOR UPDATE;
    IF v_user IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Request not found'; END IF;
    IF v_user<>fn_actor_user_id() THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Request access denied'; END IF;
    IF v_status NOT IN ('pending','failed') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Request already processed'; END IF;
    UPDATE analysis_request SET request_status='processing' WHERE request_id=p_request;
    SELECT COUNT(*),COALESCE(SUM(case_status='closed'),0) INTO v_total,v_closed
    FROM crime_case WHERE case_time>=v_start AND case_time<v_end
    AND (v_district IS NULL OR district_id=v_district) AND (v_type IS NULL OR case_type=v_type)
    AND district_id IN (SELECT district_id FROM v_authorized_district);
    INSERT INTO analysis_report(request_id,report_title,content)
    VALUES(p_request,CONCAT('案件统计报告-',p_request),JSON_OBJECT('start_time',v_start,'end_time_exclusive',v_end,
        'district_id',v_district,'case_type',v_type,'total_cases',v_total,'closed_cases',v_closed,
        'open_cases',v_total-v_closed,'closed_rate',IF(v_total=0,0,ROUND(v_closed/v_total,4)),
        'scope_user_id',fn_actor_user_id()));
    UPDATE analysis_request SET request_status='completed' WHERE request_id=p_request;
    COMMIT;
END//
DELIMITER ;
GRANT EXECUTE ON PROCEDURE crime_management.sp_area_update TO 'crime_manager'@'%', 'crime_officer'@'%';
GRANT EXECUTE ON PROCEDURE crime_management.sp_area_create TO 'crime_manager'@'%', 'crime_officer'@'%';
GRANT EXECUTE ON PROCEDURE crime_management.sp_request_analysis_area TO 'crime_manager'@'%', 'crime_officer'@'%';
GRANT EXECUTE ON PROCEDURE crime_management.sp_generate_report_area TO 'crime_manager'@'%', 'crime_officer'@'%';
GRANT EXECUTE ON PROCEDURE crime_management.sp_set_area_duty TO 'crime_manager'@'%';
