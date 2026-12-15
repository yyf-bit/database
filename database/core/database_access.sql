USE crime_management;
CREATE ROLE IF NOT EXISTS 'crime_officer','crime_manager','crime_technician','crime_public';

GRANT EXECUTE ON PROCEDURE crime_management.sp_create_case TO 'crime_officer';

GRANT EXECUTE ON PROCEDURE crime_management.sp_update_case TO 'crime_officer';

GRANT EXECUTE ON PROCEDURE crime_management.sp_assign_case TO 'crime_officer';

GRANT EXECUTE ON PROCEDURE crime_management.sp_add_person TO 'crime_officer';

GRANT EXECUTE ON PROCEDURE crime_management.sp_link_person TO 'crime_officer';

GRANT EXECUTE ON PROCEDURE crime_management.sp_unlink_person TO 'crime_officer';

GRANT EXECUTE ON PROCEDURE crime_management.sp_request_analysis TO 'crime_officer';

GRANT EXECUTE ON PROCEDURE crime_management.sp_generate_report TO 'crime_officer';

GRANT EXECUTE ON PROCEDURE crime_management.sp_set_account_status TO 'crime_officer';

GRANT EXECUTE ON PROCEDURE crime_management.sp_assign_role TO 'crime_officer';

GRANT EXECUTE ON PROCEDURE crime_management.sp_delete_case TO 'crime_officer';

GRANT EXECUTE ON PROCEDURE crime_management.sp_revoke_role TO 'crime_officer';

GRANT EXECUTE ON PROCEDURE crime_management.sp_update_person TO 'crime_officer';

GRANT EXECUTE ON PROCEDURE crime_management.sp_create_case TO 'crime_manager';

GRANT EXECUTE ON PROCEDURE crime_management.sp_update_case TO 'crime_manager';

GRANT EXECUTE ON PROCEDURE crime_management.sp_assign_case TO 'crime_manager';

GRANT EXECUTE ON PROCEDURE crime_management.sp_add_person TO 'crime_manager';

GRANT EXECUTE ON PROCEDURE crime_management.sp_link_person TO 'crime_manager';

GRANT EXECUTE ON PROCEDURE crime_management.sp_unlink_person TO 'crime_manager';

GRANT EXECUTE ON PROCEDURE crime_management.sp_request_analysis TO 'crime_manager';

GRANT EXECUTE ON PROCEDURE crime_management.sp_generate_report TO 'crime_manager';

GRANT EXECUTE ON PROCEDURE crime_management.sp_set_account_status TO 'crime_manager';

GRANT EXECUTE ON PROCEDURE crime_management.sp_assign_role TO 'crime_manager';

GRANT EXECUTE ON PROCEDURE crime_management.sp_delete_case TO 'crime_manager';

GRANT EXECUTE ON PROCEDURE crime_management.sp_revoke_role TO 'crime_manager';

GRANT EXECUTE ON PROCEDURE crime_management.sp_update_person TO 'crime_manager';

GRANT EXECUTE ON PROCEDURE crime_management.sp_create_case TO 'crime_technician';

GRANT EXECUTE ON PROCEDURE crime_management.sp_update_case TO 'crime_technician';

GRANT EXECUTE ON PROCEDURE crime_management.sp_assign_case TO 'crime_technician';

GRANT EXECUTE ON PROCEDURE crime_management.sp_add_person TO 'crime_technician';

GRANT EXECUTE ON PROCEDURE crime_management.sp_link_person TO 'crime_technician';

GRANT EXECUTE ON PROCEDURE crime_management.sp_unlink_person TO 'crime_technician';

GRANT EXECUTE ON PROCEDURE crime_management.sp_request_analysis TO 'crime_technician';

GRANT EXECUTE ON PROCEDURE crime_management.sp_generate_report TO 'crime_technician';

GRANT EXECUTE ON PROCEDURE crime_management.sp_set_account_status TO 'crime_technician';

GRANT EXECUTE ON PROCEDURE crime_management.sp_assign_role TO 'crime_technician';

GRANT EXECUTE ON PROCEDURE crime_management.sp_delete_case TO 'crime_technician';

GRANT EXECUTE ON PROCEDURE crime_management.sp_revoke_role TO 'crime_technician';

GRANT EXECUTE ON PROCEDURE crime_management.sp_update_person TO 'crime_technician';

GRANT EXECUTE ON PROCEDURE crime_management.sp_create_case TO 'crime_public';

GRANT EXECUTE ON PROCEDURE crime_management.sp_update_case TO 'crime_public';

GRANT EXECUTE ON PROCEDURE crime_management.sp_assign_case TO 'crime_public';

GRANT EXECUTE ON PROCEDURE crime_management.sp_add_person TO 'crime_public';

GRANT EXECUTE ON PROCEDURE crime_management.sp_link_person TO 'crime_public';

GRANT EXECUTE ON PROCEDURE crime_management.sp_unlink_person TO 'crime_public';

GRANT EXECUTE ON PROCEDURE crime_management.sp_request_analysis TO 'crime_public';

GRANT EXECUTE ON PROCEDURE crime_management.sp_generate_report TO 'crime_public';

GRANT EXECUTE ON PROCEDURE crime_management.sp_set_account_status TO 'crime_public';

GRANT EXECUTE ON PROCEDURE crime_management.sp_assign_role TO 'crime_public';

GRANT EXECUTE ON PROCEDURE crime_management.sp_delete_case TO 'crime_public';

GRANT EXECUTE ON PROCEDURE crime_management.sp_revoke_role TO 'crime_public';

GRANT EXECUTE ON PROCEDURE crime_management.sp_update_person TO 'crime_public';

GRANT SELECT ON crime_management.v_case_details TO 'crime_officer';

GRANT SELECT ON crime_management.v_case_person_details TO 'crime_officer';

GRANT SELECT ON crime_management.v_analysis_reports TO 'crime_officer';

GRANT SELECT ON crime_management.v_user_permissions TO 'crime_officer';

GRANT SELECT ON crime_management.v_audit_log TO 'crime_technician';

GRANT SELECT ON crime_management.v_user_permissions TO 'crime_technician';

GRANT SELECT ON crime_management.v_public_monthly_statistics TO 'crime_public';

GRANT SELECT ON crime_management.v_case_details TO 'crime_officer';

GRANT SELECT ON crime_management.v_case_person_details TO 'crime_officer';

GRANT SELECT ON crime_management.v_analysis_reports TO 'crime_officer';

GRANT SELECT ON crime_management.v_audit_log TO 'crime_officer';

GRANT SELECT ON crime_management.v_public_monthly_statistics TO 'crime_officer';

GRANT SELECT ON crime_management.v_user_permissions TO 'crime_officer';

GRANT SELECT ON crime_management.v_case_details TO 'crime_manager';

GRANT SELECT ON crime_management.v_case_person_details TO 'crime_manager';

GRANT SELECT ON crime_management.v_analysis_reports TO 'crime_manager';

GRANT SELECT ON crime_management.v_audit_log TO 'crime_manager';

GRANT SELECT ON crime_management.v_public_monthly_statistics TO 'crime_manager';

GRANT SELECT ON crime_management.v_user_permissions TO 'crime_manager';

GRANT SELECT ON crime_management.v_case_details TO 'crime_technician';

GRANT SELECT ON crime_management.v_case_person_details TO 'crime_technician';

GRANT SELECT ON crime_management.v_analysis_reports TO 'crime_technician';

GRANT SELECT ON crime_management.v_audit_log TO 'crime_technician';

GRANT SELECT ON crime_management.v_public_monthly_statistics TO 'crime_technician';

GRANT SELECT ON crime_management.v_user_permissions TO 'crime_technician';

GRANT SELECT ON crime_management.v_case_details TO 'crime_public';

GRANT SELECT ON crime_management.v_case_person_details TO 'crime_public';

GRANT SELECT ON crime_management.v_analysis_reports TO 'crime_public';

GRANT SELECT ON crime_management.v_audit_log TO 'crime_public';

GRANT SELECT ON crime_management.v_public_monthly_statistics TO 'crime_public';

GRANT SELECT ON crime_management.v_user_permissions TO 'crime_public';

GRANT 'crime_officer' TO 'crime_manager';

CREATE USER IF NOT EXISTS 'officer_demo'@'localhost' IDENTIFIED BY 'HzM2UwAuswEMLyShBXvCWCrLlkOw1wAa1!';

GRANT 'crime_officer','crime_public' TO 'officer_demo'@'localhost';

SET DEFAULT ROLE ALL TO 'officer_demo'@'localhost';

CREATE USER IF NOT EXISTS 'officer_second_demo'@'localhost' IDENTIFIED BY 'J2VkKD3j53fOikpK_zZtJVC216ROCAAa1!';

GRANT 'crime_officer','crime_public' TO 'officer_second_demo'@'localhost';

SET DEFAULT ROLE ALL TO 'officer_second_demo'@'localhost';

CREATE USER IF NOT EXISTS 'manager_demo'@'localhost' IDENTIFIED BY 'Ny5aoAgC-eTiNm7zYHrcinEbVIZAtQAa1!';

GRANT 'crime_manager','crime_public' TO 'manager_demo'@'localhost';

SET DEFAULT ROLE ALL TO 'manager_demo'@'localhost';

CREATE USER IF NOT EXISTS 'technician_demo'@'localhost' IDENTIFIED BY 'cURQMUoFQbprYn0c7xf3jXrl3QnClQAa1!';

GRANT 'crime_technician','crime_public' TO 'technician_demo'@'localhost';

SET DEFAULT ROLE ALL TO 'technician_demo'@'localhost';

CREATE USER IF NOT EXISTS 'public_demo'@'localhost' IDENTIFIED BY 'JnadgquMaBZPA2RXVYdX5a459s5YVwAa1!';

GRANT 'crime_public' TO 'public_demo'@'localhost';

SET DEFAULT ROLE ALL TO 'public_demo'@'localhost';
