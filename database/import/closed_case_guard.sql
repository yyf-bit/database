USE crime_management;
DELIMITER $$
DROP PROCEDURE IF EXISTS sp_update_case$$
CREATE PROCEDURE sp_update_case(IN p_id INT UNSIGNED, IN p_status VARCHAR(20), IN p_close DATETIME, IN p_desc TEXT) SQL SECURITY DEFINER
BEGIN

    IF NOT fn_has_permission('case.write') OR NOT fn_can_access_case(p_id) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Case access denied'; END IF;
    IF EXISTS(SELECT 1 FROM crime_case WHERE case_id=p_id AND case_status='closed') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Closed cases are read-only'; END IF;
    UPDATE crime_case SET case_status=p_status,close_time=p_close,case_desc=p_desc WHERE case_id=p_id;
END$$

DROP PROCEDURE IF EXISTS sp_assign_case$$
CREATE PROCEDURE sp_assign_case(IN p_id INT UNSIGNED, IN p_police INT UNSIGNED) SQL SECURITY DEFINER
BEGIN

    IF NOT fn_has_permission('case.manage_district') OR NOT fn_can_access_case(p_id) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Assignment denied'; END IF;
    IF EXISTS(SELECT 1 FROM crime_case WHERE case_id=p_id AND case_status='closed') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Closed cases cannot be reassigned'; END IF;
    UPDATE crime_case SET lead_police_id=p_police WHERE case_id=p_id;
END$$

DROP TRIGGER IF EXISTS trg_case_validate_update$$
CREATE TRIGGER trg_case_validate_update BEFORE UPDATE ON crime_case FOR EACH ROW
BEGIN
    IF OLD.case_status='closed' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Closed cases are read-only'; END IF;
    IF TRIM(NEW.case_no)='' OR TRIM(NEW.case_type)='' OR TRIM(NEW.address)='' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Case fields cannot be blank'; END IF;
    IF NEW.lead_police_id IS NOT NULL AND NOT EXISTS(SELECT 1 FROM police p JOIN department d ON d.department_id=p.department_id WHERE p.police_id=NEW.lead_police_id AND d.district_id=NEW.district_id) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Lead officer district mismatch'; END IF;
END$$
DELIMITER ;
GRANT EXECUTE ON PROCEDURE crime_management.sp_update_case TO 'crime_officer';
GRANT EXECUTE ON PROCEDURE crime_management.sp_update_case TO 'crime_manager';
GRANT EXECUTE ON PROCEDURE crime_management.sp_update_case TO 'crime_technician';
GRANT EXECUTE ON PROCEDURE crime_management.sp_update_case TO 'crime_public';
GRANT EXECUTE ON PROCEDURE crime_management.sp_assign_case TO 'crime_officer';
GRANT EXECUTE ON PROCEDURE crime_management.sp_assign_case TO 'crime_manager';
GRANT EXECUTE ON PROCEDURE crime_management.sp_assign_case TO 'crime_technician';
GRANT EXECUTE ON PROCEDURE crime_management.sp_assign_case TO 'crime_public';
