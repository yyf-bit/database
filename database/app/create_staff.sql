USE crime_management;
DROP PROCEDURE IF EXISTS sp_create_staff;
DELIMITER //
CREATE PROCEDURE sp_create_staff(IN uname VARCHAR(64), IN kind VARCHAR(20), IN secret VARCHAR(255))
SQL SECURITY DEFINER
BEGIN
 DECLARE uid INT UNSIGNED;
 DECLARE made BOOLEAN DEFAULT FALSE;
 DECLARE EXIT HANDLER FOR SQLEXCEPTION
 BEGIN
   ROLLBACK;
   SET @staff_sql=NULL;
   IF made THEN
     SET @staff_sql=CONCAT('DROP USER ',QUOTE(uname),'@''localhost''');
     PREPARE staff_stmt FROM @staff_sql;
     EXECUTE staff_stmt;
     DEALLOCATE PREPARE staff_stmt;
   END IF;
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Account creation failed';
 END;
 IF NOT COALESCE(fn_has_permission('account.manage')
    AND REGEXP_LIKE(uname,'^staff_[a-z][a-z0-9_]{2,23}$','c')
    AND uname NOT REGEXP '[^a-z0-9_]' AND RIGHT(uname,5)<>'_demo'
    AND kind IN ('manager','officer')
    AND CHAR_LENGTH(secret) BETWEEN 12 AND 64 AND secret NOT REGEXP '[^!-~]'
    AND INSTR(secret,CHAR(39))=0 AND INSTR(secret,CHAR(92))=0
    AND NOT EXISTS(SELECT 1 FROM user_account WHERE user_name=uname),0) THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Invalid staff account';
 END IF;
 SET @staff_sql=CONCAT('CREATE USER ',QUOTE(uname),'@''localhost'' IDENTIFIED BY ',QUOTE(secret),
   ' DEFAULT ROLE ''crime_public''@''%'',',IF(kind='manager','''crime_manager''','''crime_officer'''),'@''%''');
 PREPARE staff_stmt FROM @staff_sql;
 SET @staff_sql=NULL;
 EXECUTE staff_stmt;
 SET made=TRUE;
 DEALLOCATE PREPARE staff_stmt;
 START TRANSACTION;
 INSERT INTO user_account(user_name,password_hash) VALUES(uname,'MYSQL_AUTH');
 SET uid=LAST_INSERT_ID();
 INSERT INTO user_role(user_id,role_id) VALUES(uid,(SELECT role_id FROM role WHERE role_code=kind));
 INSERT INTO police(user_id,badge_no,police_name,department_id)
 VALUES(uid,uname,uname,1);
 IF kind='manager' THEN INSERT INTO workbench_region VALUES(uid,'LAPD'),(uid,'LASD'); END IF;
 COMMIT;
END//
DELIMITER ;
GRANT EXECUTE ON PROCEDURE crime_management.sp_create_staff TO 'crime_technician'@'%';
CREATE OR REPLACE SQL SECURITY DEFINER VIEW v_staff_officers AS
SELECT u.user_id,p.police_id,p.police_name,u.account_status
FROM user_account u JOIN police p USING(user_id)
JOIN user_role ur USING(user_id) JOIN role r USING(role_id)
WHERE r.role_code='officer' AND NOT EXISTS(
 SELECT 1 FROM user_role x JOIN role y USING(role_id)
 WHERE x.user_id=u.user_id AND y.role_code IN ('manager','technician'));
CREATE OR REPLACE SQL SECURITY DEFINER VIEW v_duty_options AS
SELECT o.user_id,o.police_name,w.region_code FROM v_staff_officers o
LEFT JOIN workbench_region w USING(user_id)
WHERE o.account_status='active' AND fn_has_permission('case.manage_district');
GRANT SELECT ON crime_management.v_duty_options TO 'crime_manager'@'%';
CREATE OR REPLACE SQL SECURITY DEFINER VIEW v_area_duty AS
SELECT w.region_code,o.police_name,o.police_id,o.user_id
FROM workbench_region w JOIN v_staff_officers o USING(user_id)
WHERE o.account_status='active' AND w.region_code IN (SELECT region_code FROM v_authorized_district);
DROP PROCEDURE IF EXISTS sp_set_area_duty;
DELIMITER //
CREATE PROCEDURE sp_set_area_duty(IN target_id INT UNSIGNED,IN target_area VARCHAR(16))
SQL SECURITY DEFINER
BEGIN
 DECLARE locked_id INT UNSIGNED DEFAULT NULL;
 DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
 START TRANSACTION;
 IF NOT COALESCE(fn_has_permission('case.manage_district'),0)
 OR (SELECT COUNT(DISTINCT region_code) FROM v_authorized_district WHERE region_code IN ('LAPD','LASD'))<>2
 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Manager required'; END IF;
 IF target_area IS NULL OR BINARY target_area NOT IN ('LAPD','LASD','NONE')
 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Invalid region'; END IF;
 -- Lock the account even when it has no current district.
 SELECT user_id INTO locked_id FROM user_account
 WHERE user_id=target_id AND account_status='active' FOR UPDATE;
 IF locked_id IS NULL OR NOT EXISTS(SELECT 1 FROM v_staff_officers WHERE user_id=locked_id FOR UPDATE)
 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Active officer required'; END IF;
 DELETE FROM workbench_region WHERE user_id=locked_id;
 IF target_area<>'NONE' THEN
   INSERT INTO workbench_region(user_id,region_code) VALUES(locked_id,target_area);
 END IF;
 COMMIT;
END//
DELIMITER ;
GRANT EXECUTE ON PROCEDURE crime_management.sp_set_area_duty TO 'crime_manager'@'%';
CREATE OR REPLACE SQL SECURITY DEFINER VIEW v_authorized_district AS
SELECT d.district_id,d.district_name,w.region_code,a.uid,a.mgr
FROM (SELECT fn_actor_user_id() uid,fn_has_permission('case.read') rd,fn_has_permission('case.manage_district') mgr,fn_actor_district_id() did LIMIT 1) a
JOIN workbench_region w ON w.user_id=a.uid
JOIN district d ON w.region_code=SUBSTRING_INDEX(d.district_code,'-',1)
WHERE a.rd AND (a.mgr OR (SELECT count(*) FROM workbench_region x WHERE x.user_id=a.uid)=1)
UNION ALL
SELECT d.district_id,d.district_name,'LOCAL',a.uid,a.mgr
FROM (SELECT fn_actor_user_id() uid,fn_has_permission('case.read') rd,fn_has_permission('case.manage_district') mgr,fn_actor_district_id() did LIMIT 1) a
JOIN district d ON a.did=d.district_id WHERE a.rd AND d.district_code IN ('DEMO001','DEMO002') AND EXISTS(SELECT 1 FROM workbench_region z WHERE z.user_id=a.uid);
