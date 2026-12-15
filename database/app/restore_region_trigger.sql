USE crime_management;
DELIMITER //
DROP TRIGGER trg_case_validate_update//
CREATE TRIGGER trg_case_validate_update BEFORE UPDATE ON crime_case FOR EACH ROW BEGIN
    IF OLD.case_status='closed' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Closed cases are read-only'; END IF;
    IF TRIM(NEW.case_no)='' OR TRIM(NEW.case_type)='' OR TRIM(NEW.address)='' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Case fields cannot be blank'; END IF;
    IF NEW.lead_police_id IS NOT NULL AND NOT EXISTS(SELECT 1 FROM police p JOIN department d ON d.department_id=p.department_id WHERE p.police_id=NEW.lead_police_id AND d.district_id=NEW.district_id) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Lead officer district mismatch'; END IF;
END//
DELIMITER ;
