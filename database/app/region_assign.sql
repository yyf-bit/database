USE crime_management;
DELIMITER //
CREATE PROCEDURE sp_region_assign(IN cid INT UNSIGNED, IN pid INT UNSIGNED)
SQL SECURITY DEFINER
BEGIN
 DECLARE reg VARCHAR(5);
 DECLARE did INT UNSIGNED;
 DECLARE st VARCHAR(20);
 IF NOT fn_has_permission('case.manage_district') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Assignment denied'; END IF;
 SELECT c.district_id,c.case_status INTO did,st FROM crime_case c WHERE c.case_id=cid FOR UPDATE;
 SELECT a.region_code INTO reg FROM v_authorized_district a WHERE a.district_id=did AND a.mgr=1;
 IF reg IS NULL OR st='closed' OR NOT EXISTS(SELECT 1 FROM v_region_targets t WHERE t.region_code=reg AND t.police_id=pid)
 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Assignment denied'; END IF;
 UPDATE crime_case SET lead_police_id=pid WHERE case_id=cid AND district_id=did AND case_status<>'closed';
END//
DROP TRIGGER trg_case_validate_update//
CREATE TRIGGER trg_case_validate_update BEFORE UPDATE ON crime_case FOR EACH ROW BEGIN
    IF OLD.case_status='closed' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Closed cases are read-only'; END IF;
    IF TRIM(NEW.case_no)='' OR TRIM(NEW.case_type)='' OR TRIM(NEW.address)='' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Case fields cannot be blank'; END IF;
    IF NEW.lead_police_id IS NOT NULL AND NOT EXISTS(SELECT 1 FROM police p JOIN department d ON d.department_id=p.department_id WHERE p.police_id=NEW.lead_police_id AND (d.district_id=NEW.district_id OR EXISTS(
 SELECT 1 FROM workbench_region w JOIN district dst ON dst.district_id=NEW.district_id
 WHERE w.user_id=p.user_id AND w.region_code=SUBSTRING_INDEX(dst.district_code,'-',1)))) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Lead officer district mismatch'; END IF;
END//
DELIMITER ;
GRANT EXECUTE ON PROCEDURE crime_management.sp_region_assign TO 'crime_manager'@'%';
