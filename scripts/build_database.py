from pathlib import Path
import json
import re
import secrets

ROOT = Path(__file__).resolve().parents[1]
ORIGINAL = Path('E:/26_full/数据库/crime.sql')
credentials_path = ROOT / 'database_accounts.json'
if credentials_path.exists():
    credentials = json.JSONDecoder().raw_decode(credentials_path.read_text(encoding='utf-8-sig').lstrip())[0]
else:
    credentials = {name: secrets.token_urlsafe(22) + 'Aa1!' for name in
                   ['officer_demo', 'officer_second_demo', 'manager_demo', 'technician_demo', 'public_demo']}
    credentials_path.write_text(json.dumps(credentials, ensure_ascii=False, indent=2), encoding='utf-8')

base = ORIGINAL.read_text(encoding='utf-8-sig')
base = base.split('\nCREATE TABLE IF NOT EXISTS permission (')[0]
parts = [base.rstrip(), '''
CREATE TABLE IF NOT EXISTS permission (
    permission_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    permission_code VARCHAR(60) NOT NULL UNIQUE,
    permission_name VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS role_permission (
    role_id INT UNSIGNED NOT NULL,
    permission_id INT UNSIGNED NOT NULL,
    PRIMARY KEY(role_id, permission_id),
    CONSTRAINT fk_role_permission_role FOREIGN KEY(role_id) REFERENCES role(role_id),
    CONSTRAINT fk_role_permission_permission FOREIGN KEY(permission_id) REFERENCES permission(permission_id)
) ENGINE=InnoDB;
''']

def sql(s):
    return "'" + str(s).replace("'", "''") + "'"

permissions = {
    'case.read': '查询授权案件', 'case.write': '维护授权案件',
    'case.manage_district': '管理本辖区案件', 'person.write': '维护涉案人员',
    'analysis.run': '生成授权范围分析', 'account.manage': '账户与角色管理',
    'audit.read': '审计查询', 'public.read': '公共统计查询'
}
for code, name in permissions.items():
    parts.append(f"INSERT INTO permission(permission_code,permission_name) SELECT {sql(code)},{sql(name)} WHERE NOT EXISTS(SELECT 1 FROM permission WHERE permission_code={sql(code)});")
parts.append("INSERT INTO role(role_code,role_name) SELECT 'public','公众' WHERE NOT EXISTS(SELECT 1 FROM role WHERE role_code='public');")
role_permissions = {
    'officer': ['case.read','case.write','person.write','analysis.run','public.read'],
    'manager': ['case.read','case.write','case.manage_district','person.write','analysis.run','public.read'],
    'technician': ['account.manage','audit.read','public.read'],
    'public': ['public.read']
}
for role, codes in role_permissions.items():
    for code in codes:
        parts.append(f"INSERT INTO role_permission(role_id,permission_id) SELECT r.role_id,p.permission_id FROM role r CROSS JOIN permission p WHERE r.role_code={sql(role)} AND p.permission_code={sql(code)} AND NOT EXISTS(SELECT 1 FROM role_permission rp WHERE rp.role_id=r.role_id AND rp.permission_id=p.permission_id);")
for name, role in [('root','technician'),('officer_second_demo','officer'),('manager_demo','manager'),('technician_demo','technician'),('public_demo','public')]:
    parts.append(f"INSERT INTO user_account(user_name,password_hash) SELECT {sql(name)},'!database_login_only' WHERE NOT EXISTS(SELECT 1 FROM user_account WHERE user_name={sql(name)});")
    parts.append(f"INSERT INTO user_role(user_id,role_id) SELECT u.user_id,r.role_id FROM user_account u CROSS JOIN role r WHERE u.user_name={sql(name)} AND r.role_code={sql(role)} AND NOT EXISTS(SELECT 1 FROM user_role ur WHERE ur.user_id=u.user_id AND ur.role_id=r.role_id);")

for name,badge,label,district in [('officer_demo','DEMO-P001','演示办案员甲','DEMO001'),('manager_demo','DEMO-M001','演示管理人员','DEMO001'),('officer_second_demo','DEMO-P002','演示办案员乙','DEMO002')]:
    parts.append(f"INSERT INTO police(user_id,badge_no,police_name,department_id) SELECT u.user_id,{sql(badge)},{sql(label)},MIN(dep.department_id) FROM user_account u CROSS JOIN department dep JOIN district d ON d.district_id=dep.district_id WHERE u.user_name={sql(name)} AND d.district_code={sql(district)} AND NOT EXISTS(SELECT 1 FROM police p WHERE p.user_id=u.user_id) GROUP BY u.user_id;")

parts.append('''
DELIMITER $$
DROP PROCEDURE IF EXISTS sp_install_schema$$
CREATE PROCEDURE sp_install_schema()
BEGIN
    IF NOT EXISTS(SELECT 1 FROM information_schema.TABLE_CONSTRAINTS WHERE CONSTRAINT_SCHEMA=DATABASE() AND TABLE_NAME='crime_case' AND CONSTRAINT_NAME='chk_case_file_time') THEN
        ALTER TABLE crime_case ADD CONSTRAINT chk_case_file_time CHECK(file_time>=case_time);
    END IF;
    IF NOT EXISTS(SELECT 1 FROM information_schema.TABLE_CONSTRAINTS WHERE CONSTRAINT_SCHEMA=DATABASE() AND TABLE_NAME='case_person' AND CONSTRAINT_NAME='chk_case_person_role') THEN
        ALTER TABLE case_person ADD CONSTRAINT chk_case_person_role CHECK(involvement_role IN ('suspect','victim','witness','other'));
    END IF;
    IF NOT EXISTS(SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='crime_case' AND INDEX_NAME='idx_case_time_type') THEN
        CREATE INDEX idx_case_time_type ON crime_case(case_time,case_type);
    END IF;
    IF NOT EXISTS(SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='audit_log' AND INDEX_NAME='idx_log_time') THEN
        CREATE INDEX idx_log_time ON audit_log(operated_at);
    END IF;
END$$
CALL sp_install_schema()$$
DROP PROCEDURE sp_install_schema$$

DROP FUNCTION IF EXISTS fn_actor_user_id$$
CREATE FUNCTION fn_actor_user_id() RETURNS INT UNSIGNED
READS SQL DATA SQL SECURITY DEFINER
BEGIN
    DECLARE v_user_id INT UNSIGNED;
    SELECT MAX(user_id) INTO v_user_id FROM user_account
    WHERE user_name=SUBSTRING_INDEX(SESSION_USER(),'@',1) AND account_status='active';
    RETURN v_user_id;
END$$

DROP FUNCTION IF EXISTS fn_has_permission$$
CREATE FUNCTION fn_has_permission(p_code VARCHAR(60)) RETURNS BOOLEAN
READS SQL DATA SQL SECURITY DEFINER
BEGIN
    IF fn_actor_user_id() IS NULL THEN RETURN FALSE; END IF;
    IF SUBSTRING_INDEX(SESSION_USER(),'@',1)='root' THEN RETURN TRUE; END IF;
    RETURN EXISTS(
        SELECT 1 FROM user_role ur JOIN role_permission rp ON rp.role_id=ur.role_id
        JOIN permission p ON p.permission_id=rp.permission_id
        WHERE ur.user_id=fn_actor_user_id() AND p.permission_code=p_code
    );
END$$

DROP FUNCTION IF EXISTS fn_actor_district_id$$
CREATE FUNCTION fn_actor_district_id() RETURNS INT UNSIGNED
READS SQL DATA SQL SECURITY DEFINER
BEGIN
    RETURN (SELECT d.district_id FROM police p JOIN department d ON d.department_id=p.department_id WHERE p.user_id=fn_actor_user_id());
END$$

DROP FUNCTION IF EXISTS fn_can_access_case$$
CREATE FUNCTION fn_can_access_case(p_case_id INT UNSIGNED) RETURNS BOOLEAN
READS SQL DATA SQL SECURITY DEFINER
BEGIN
    IF NOT fn_has_permission('case.read') THEN RETURN FALSE; END IF;
    RETURN EXISTS(SELECT 1 FROM crime_case c LEFT JOIN police p ON p.police_id=c.lead_police_id
        WHERE c.case_id=p_case_id AND (SUBSTRING_INDEX(SESSION_USER(),'@',1)='root'
        OR p.user_id=fn_actor_user_id()
        OR (fn_has_permission('case.manage_district') AND c.district_id=fn_actor_district_id())));
END$$
DELIMITER ;
''')

procedures = {}
procedures['sp_create_case'] = ('''IN p_no VARCHAR(30), IN p_type VARCHAR(30), IN p_time DATETIME,
IN p_district INT UNSIGNED, IN p_address VARCHAR(200), IN p_file DATETIME,
IN p_lead INT UNSIGNED, IN p_desc TEXT, OUT p_id INT UNSIGNED''', '''
    DECLARE v_lead INT UNSIGNED;
    IF NOT fn_has_permission('case.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Permission denied'; END IF;
    SET v_lead=p_lead;
    IF SUBSTRING_INDEX(SESSION_USER(),'@',1)<>'root' THEN
        IF NOT(p_district <=> fn_actor_district_id()) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='District access denied'; END IF;
        IF NOT fn_has_permission('case.manage_district') THEN
            SELECT police_id INTO v_lead FROM police WHERE user_id=fn_actor_user_id();
            IF p_lead IS NOT NULL AND p_lead<>v_lead THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Cannot assign another officer'; END IF;
        END IF;
    END IF;
    INSERT INTO crime_case(case_no,case_type,case_time,district_id,address,file_time,lead_police_id,case_desc)
    VALUES(p_no,p_type,p_time,p_district,p_address,p_file,v_lead,p_desc);
    SET p_id=LAST_INSERT_ID();
''')
procedures['sp_update_case'] = ('''IN p_id INT UNSIGNED, IN p_status VARCHAR(20), IN p_close DATETIME, IN p_desc TEXT''', '''
    IF NOT fn_has_permission('case.write') OR NOT fn_can_access_case(p_id) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Case access denied'; END IF;
    IF EXISTS(SELECT 1 FROM crime_case WHERE case_id=p_id AND case_status='closed') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Closed cases are read-only'; END IF;
    UPDATE crime_case SET case_status=p_status,close_time=p_close,case_desc=p_desc WHERE case_id=p_id;
''')
procedures['sp_assign_case'] = ('IN p_id INT UNSIGNED, IN p_police INT UNSIGNED', '''
    IF NOT fn_has_permission('case.manage_district') OR NOT fn_can_access_case(p_id) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Assignment denied'; END IF;
    IF EXISTS(SELECT 1 FROM crime_case WHERE case_id=p_id AND case_status='closed') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Closed cases cannot be reassigned'; END IF;
    UPDATE crime_case SET lead_police_id=p_police WHERE case_id=p_id;
''')
procedures['sp_add_person'] = ('''IN p_case INT UNSIGNED, IN p_name VARCHAR(50), IN p_birth DATE,
IN p_id_card VARCHAR(18), IN p_phone VARCHAR(20), IN p_registered VARCHAR(200),
IN p_current VARCHAR(200), IN p_role VARCHAR(30), OUT p_person INT UNSIGNED''', '''
    DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
    START TRANSACTION;
    IF NOT fn_has_permission('person.write') OR NOT fn_can_access_case(p_case) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Person access denied'; END IF;
    INSERT INTO person(person_name,birth_date,id_card,phone,registered_address,current_address)
    VALUES(p_name,p_birth,p_id_card,p_phone,p_registered,p_current);
    SET p_person=LAST_INSERT_ID();
    INSERT INTO case_person(case_id,person_id,involvement_role) VALUES(p_case,p_person,p_role);
    COMMIT;
''')
procedures['sp_link_person'] = ('IN p_case INT UNSIGNED, IN p_person INT UNSIGNED, IN p_role VARCHAR(30), IN p_desc TEXT', '''
    IF NOT fn_has_permission('person.write') OR NOT fn_can_access_case(p_case) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Person access denied'; END IF;
    IF SUBSTRING_INDEX(SESSION_USER(),'@',1)<>'root' AND NOT EXISTS(
        SELECT 1 FROM case_person cp WHERE cp.person_id=p_person AND fn_can_access_case(cp.case_id)
    ) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Existing person outside access scope'; END IF;
    INSERT INTO case_person(case_id,person_id,involvement_role,involvement_desc) VALUES(p_case,p_person,p_role,p_desc);
''')
procedures['sp_unlink_person'] = ('IN p_case INT UNSIGNED, IN p_person INT UNSIGNED', '''
    IF NOT fn_has_permission('person.write') OR NOT fn_can_access_case(p_case) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Person access denied'; END IF;
    DELETE FROM case_person WHERE case_id=p_case AND person_id=p_person;
''')
procedures['sp_request_analysis'] = ('IN p_start DATETIME, IN p_end DATETIME, IN p_district INT UNSIGNED, IN p_type VARCHAR(30), OUT p_id INT UNSIGNED', '''
    DECLARE v_district INT UNSIGNED;
    IF NOT fn_has_permission('analysis.run') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Analysis denied'; END IF;
    SET v_district=p_district;
    IF SUBSTRING_INDEX(SESSION_USER(),'@',1)<>'root' THEN
        IF p_district IS NOT NULL AND NOT(p_district <=> fn_actor_district_id()) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='District access denied'; END IF;
        SET v_district=fn_actor_district_id();
    END IF;
    INSERT INTO analysis_request(user_id,start_time,end_time,district_id,case_type)
    VALUES(fn_actor_user_id(),p_start,p_end,v_district,p_type);
    SET p_id=LAST_INSERT_ID();
''')
procedures['sp_generate_report'] = ('IN p_request INT UNSIGNED', '''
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
    AND fn_can_access_case(case_id);
    INSERT INTO analysis_report(request_id,report_title,content)
    VALUES(p_request,CONCAT('案件统计报告-',p_request),JSON_OBJECT('start_time',v_start,'end_time_exclusive',v_end,
        'district_id',v_district,'case_type',v_type,'total_cases',v_total,'closed_cases',v_closed,
        'open_cases',v_total-v_closed,'closed_rate',IF(v_total=0,0,ROUND(v_closed/v_total,4)),
        'scope_user_id',fn_actor_user_id()));
    UPDATE analysis_request SET request_status='completed' WHERE request_id=p_request;
    COMMIT;
''')
procedures['sp_set_account_status'] = ('IN p_user INT UNSIGNED, IN p_status VARCHAR(20)', '''
    IF NOT fn_has_permission('account.manage') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Account management denied'; END IF;
    IF p_user=fn_actor_user_id() OR EXISTS(SELECT 1 FROM user_account WHERE user_id=p_user AND user_name='root') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Cannot change protected account'; END IF;
    IF NOT EXISTS(SELECT 1 FROM user_account WHERE user_id=p_user) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Account not found'; END IF;
    UPDATE user_account SET account_status=p_status WHERE user_id=p_user;
''')
procedures['sp_assign_role'] = ('IN p_user INT UNSIGNED, IN p_role VARCHAR(30)', '''
    IF NOT fn_has_permission('account.manage') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Role management denied'; END IF;
    IF NOT EXISTS(SELECT 1 FROM role WHERE role_code=p_role) OR NOT EXISTS(SELECT 1 FROM user_account WHERE user_id=p_user) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Account or role not found'; END IF;
    INSERT INTO user_role(user_id,role_id) SELECT p_user,role_id FROM role r WHERE role_code=p_role
    AND NOT EXISTS(SELECT 1 FROM user_role ur WHERE ur.user_id=p_user AND ur.role_id=r.role_id);
''')
procedures['sp_delete_case'] = ('IN p_case INT UNSIGNED', '''
    DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
    START TRANSACTION;
    IF NOT fn_has_permission('case.manage_district') OR NOT fn_can_access_case(p_case) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Delete denied'; END IF;
    IF EXISTS(SELECT 1 FROM crime_case WHERE case_id=p_case AND case_status<>'filed') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Only filed cases may be deleted'; END IF;
    DELETE FROM case_person WHERE case_id=p_case;
    DELETE FROM crime_case WHERE case_id=p_case;
    COMMIT;
''')
procedures['sp_revoke_role'] = ('IN p_user INT UNSIGNED, IN p_role VARCHAR(30)', '''
    IF NOT fn_has_permission('account.manage') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Role management denied'; END IF;
    IF p_user=fn_actor_user_id() OR EXISTS(SELECT 1 FROM user_account WHERE user_id=p_user AND user_name='root') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Cannot change protected account'; END IF;
    DELETE ur FROM user_role ur JOIN role r ON r.role_id=ur.role_id WHERE ur.user_id=p_user AND r.role_code=p_role;
''')
procedures['sp_update_person'] = ('IN p_person INT UNSIGNED, IN p_name VARCHAR(50), IN p_phone VARCHAR(20), IN p_current VARCHAR(200)', '''
    IF NOT fn_has_permission('person.write') OR NOT EXISTS(SELECT 1 FROM case_person WHERE person_id=p_person AND fn_can_access_case(case_id)) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Person access denied'; END IF;
    UPDATE person SET person_name=p_name,phone=p_phone,current_address=p_current WHERE person_id=p_person;
''')
parts.append('DELIMITER $$')
for name, (params, body) in procedures.items():
    parts.append(f'DROP PROCEDURE IF EXISTS {name}$$\nCREATE PROCEDURE {name}({params}) SQL SECURITY DEFINER\nBEGIN\n{body}END$$')

for event in ['INSERT','UPDATE']:
    closed_guard = "IF OLD.case_status='closed' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Closed cases are read-only'; END IF;" if event=='UPDATE' else ''
    parts.append(f'''DROP TRIGGER IF EXISTS trg_case_validate_{event.lower()}$$
CREATE TRIGGER trg_case_validate_{event.lower()} BEFORE {event} ON crime_case FOR EACH ROW
BEGIN
    {closed_guard}
    IF TRIM(NEW.case_no)='' OR TRIM(NEW.case_type)='' OR TRIM(NEW.address)='' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Case fields cannot be blank'; END IF;
    IF NEW.lead_police_id IS NOT NULL AND NOT EXISTS(SELECT 1 FROM police p JOIN department d ON d.department_id=p.department_id WHERE p.police_id=NEW.lead_police_id AND d.district_id=NEW.district_id) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Lead officer district mismatch'; END IF;
END$$''')

for event in ['INSERT','UPDATE']:
    previous = "IF OLD.request_status='completed' AND NEW.request_status<>'completed' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Completed request is immutable'; END IF;" if event=='UPDATE' else ''
    parts.append(f'''DROP TRIGGER IF EXISTS trg_request_validate_{event.lower()}$$
CREATE TRIGGER trg_request_validate_{event.lower()} BEFORE {event} ON analysis_request FOR EACH ROW
BEGIN
    {previous}
    IF NEW.request_status='completed' AND NOT EXISTS(SELECT 1 FROM analysis_report WHERE request_id=NEW.request_id) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Completed request requires a report'; END IF;
END$$''')
for event in ['UPDATE','DELETE']:
    parts.append(f'''DROP TRIGGER IF EXISTS trg_report_block_{event.lower()}$$
CREATE TRIGGER trg_report_block_{event.lower()} BEFORE {event} ON analysis_report FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Generated reports are immutable';
END$$''')
parts.append('''DROP TRIGGER IF EXISTS trg_report_validate_insert$$
CREATE TRIGGER trg_report_validate_insert BEFORE INSERT ON analysis_report FOR EACH ROW
BEGIN
    IF NOT EXISTS(SELECT 1 FROM analysis_request WHERE request_id=NEW.request_id AND request_status='processing') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Report requires a processing request'; END IF;
END$$''')
for event in ['INSERT','UPDATE']:
    parts.append(f'''DROP TRIGGER IF EXISTS trg_person_validate_{event.lower()}$$
CREATE TRIGGER trg_person_validate_{event.lower()} BEFORE {event} ON person FOR EACH ROW
BEGIN
    IF TRIM(NEW.person_name)='' OR NEW.birth_date>CURRENT_DATE() THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Invalid person name or birth date'; END IF;
END$$''')

audit_keys = {'district':'district_id','department':'department_id','user_account':'user_id','role':'role_id',
              'user_role':('user_id','role_id'),'police':'police_id','crime_case':'case_id','person':'person_id',
              'case_person':('case_id','person_id'),'analysis_request':'request_id','analysis_report':'report_id',
              'permission':'permission_id','role_permission':('role_id','permission_id')}
for table, key in audit_keys.items():
    for event in ['INSERT','UPDATE','DELETE']:
        row = 'OLD' if event=='DELETE' else 'NEW'
        target = f'CAST({row}.{key} AS CHAR)' if isinstance(key,str) else f"CONCAT({row}.{key[0]},':',{row}.{key[1]})"
        # Password hashes and personal details are deliberately excluded from audit payloads.
        details = "JSON_OBJECT('session_user',SESSION_USER())"
        if table=='crime_case':
            details = f"JSON_OBJECT('session_user',SESSION_USER(),'status',{row}.case_status,'lead_police_id',{row}.lead_police_id)"
            if event=='UPDATE':
                details = "JSON_OBJECT('session_user',SESSION_USER(),'old_status',OLD.case_status,'new_status',NEW.case_status,'old_lead',OLD.lead_police_id,'new_lead',NEW.lead_police_id)"
        parts.append(f'''DROP TRIGGER IF EXISTS trg_audit_{table}_{event.lower()}$$
CREATE TRIGGER trg_audit_{table}_{event.lower()} AFTER {event} ON {table} FOR EACH ROW
BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'{event}','{table}',{target},{details});
END$$''')
for event in ['UPDATE','DELETE']:
    parts.append(f'''DROP TRIGGER IF EXISTS trg_audit_log_block_{event.lower()}$$
CREATE TRIGGER trg_audit_log_block_{event.lower()} BEFORE {event} ON audit_log FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Audit logs are append-only';
END$$''')
parts.append('DELIMITER ;')

parts.append('''
CREATE OR REPLACE SQL SECURITY DEFINER VIEW v_case_details AS
SELECT c.*,d.district_name,p.police_name,p.badge_no,dep.department_name
FROM crime_case c JOIN district d ON d.district_id=c.district_id
LEFT JOIN police p ON p.police_id=c.lead_police_id
LEFT JOIN department dep ON dep.department_id=p.department_id
WHERE fn_can_access_case(c.case_id);

CREATE OR REPLACE SQL SECURITY DEFINER VIEW v_case_person_details AS
SELECT cp.case_id,cp.person_id,cp.involvement_role,cp.involvement_desc,
p.person_name,p.birth_date,p.id_card,p.phone,p.registered_address,p.current_address
FROM case_person cp JOIN person p ON p.person_id=cp.person_id WHERE fn_can_access_case(cp.case_id);

CREATE OR REPLACE SQL SECURITY DEFINER VIEW v_analysis_reports AS
SELECT r.request_id,r.user_id,r.start_time,r.end_time,r.district_id,r.case_type,r.request_status,
p.report_id,p.report_title,p.content,p.created_at
FROM analysis_request r LEFT JOIN analysis_report p ON p.request_id=r.request_id
WHERE fn_has_permission('analysis.run') AND (r.user_id=fn_actor_user_id() OR SUBSTRING_INDEX(SESSION_USER(),'@',1)='root');

CREATE OR REPLACE SQL SECURITY DEFINER VIEW v_audit_log AS
SELECT l.log_id,u.user_name,l.operation_type,l.target_table,l.target_id,l.operation_desc,l.operated_at
FROM audit_log l JOIN user_account u ON u.user_id=l.user_id WHERE fn_has_permission('audit.read');

CREATE OR REPLACE SQL SECURITY DEFINER VIEW v_public_monthly_statistics AS
SELECT DATE_FORMAT(c.case_time,'%Y-%m') AS case_month,d.district_name,c.case_type,
COUNT(*) AS total_cases,SUM(c.case_status='closed') AS closed_cases
FROM crime_case c JOIN district d ON d.district_id=c.district_id
WHERE fn_has_permission('public.read') GROUP BY DATE_FORMAT(c.case_time,'%Y-%m'),d.district_name,c.case_type;

CREATE OR REPLACE SQL SECURITY DEFINER VIEW v_user_permissions AS
SELECT u.user_id,u.user_name,u.account_status,r.role_code,p.permission_code
FROM user_account u LEFT JOIN user_role ur ON ur.user_id=u.user_id
LEFT JOIN role r ON r.role_id=ur.role_id LEFT JOIN role_permission rp ON rp.role_id=r.role_id
LEFT JOIN permission p ON p.permission_id=rp.permission_id
WHERE u.user_id=fn_actor_user_id() OR fn_has_permission('account.manage');
''')

for i in range(1,25):
    district = 'DEMO001' if i<=16 else 'DEMO002'
    officer = 'officer_demo' if i<=12 else ('manager_demo' if i<=16 else 'officer_second_demo')
    month = 9 + (i%3)
    day = 1+(i%12)
    time = f'2026-{month:02d}-{day:02d} 08:00:00'
    filed = f'2026-{month:02d}-{day:02d} 10:00:00'
    status = ['filed','investigating','closed'][i%3]
    close = sql(f'2026-{month:02d}-{day+1:02d} 10:00:00') if status=='closed' else 'NULL'
    case_type = ['盗窃','诈骗','故意损坏财物'][i%3]
    parts.append(f"INSERT INTO crime_case(case_no,case_type,case_time,district_id,address,case_status,file_time,close_time,case_desc,lead_police_id) SELECT 'DEMO-2026-{i:03d}',{sql(case_type)},{sql(time)},d.district_id,'虚构演示地点{i}',{sql(status)},{sql(filed)},{close},'仅用于课程演示的合成数据',p.police_id FROM district d CROSS JOIN police p JOIN user_account u ON u.user_id=p.user_id WHERE d.district_code={sql(district)} AND u.user_name={sql(officer)} AND NOT EXISTS(SELECT 1 FROM crime_case WHERE case_no='DEMO-2026-{i:03d}');")
    parts.append(f"INSERT INTO person(person_name,birth_date,id_card) SELECT '虚构人员{i}','1995-01-01','DEMO-PERSON-{i:04d}' WHERE NOT EXISTS(SELECT 1 FROM person WHERE id_card='DEMO-PERSON-{i:04d}');")
    parts.append(f"INSERT INTO case_person(case_id,person_id,involvement_role) SELECT c.case_id,p.person_id,'suspect' FROM crime_case c CROSS JOIN person p WHERE c.case_no='DEMO-2026-{i:03d}' AND p.id_card='DEMO-PERSON-{i:04d}' AND NOT EXISTS(SELECT 1 FROM case_person cp WHERE cp.case_id=c.case_id AND cp.person_id=p.person_id);")

parts.append('''
INSERT INTO analysis_request(user_id,start_time,end_time,district_id,case_type)
SELECT u.user_id,'2026-09-01','2026-12-01',NULL,NULL
FROM user_account u WHERE u.user_name='root'
AND NOT EXISTS(SELECT 1 FROM analysis_request r WHERE r.user_id=u.user_id AND r.start_time='2026-09-01' AND r.end_time='2026-12-01' AND r.case_type IS NULL);
''')
# Generate the demo report through its real transaction without manufacturing a completed request.
parts.append('''
DELIMITER $$
DROP PROCEDURE IF EXISTS sp_seed_report$$
CREATE PROCEDURE sp_seed_report()
BEGIN
    DECLARE v_id INT UNSIGNED;
    SELECT MIN(r.request_id) INTO v_id FROM analysis_request r JOIN user_account u ON u.user_id=r.user_id
    WHERE u.user_name='root' AND r.start_time='2026-09-01' AND r.end_time='2026-12-01' AND r.case_type IS NULL AND r.request_status='pending';
    IF v_id IS NOT NULL THEN
        CALL sp_generate_report(v_id);
    END IF;
END$$
CALL sp_seed_report()$$
DROP PROCEDURE sp_seed_report$$
DELIMITER ;
''')

role_procedures = {
    'crime_officer': ['sp_create_case','sp_update_case','sp_add_person','sp_link_person','sp_unlink_person','sp_request_analysis','sp_generate_report'],
    'crime_manager': ['sp_assign_case','sp_delete_case'],
    'crime_technician': ['sp_set_account_status','sp_assign_role'],
    'crime_public': []
}
parts.append("CREATE ROLE IF NOT EXISTS 'crime_officer','crime_manager','crime_technician','crime_public';")
for role, names in role_procedures.items():
    for name in procedures:
        parts.append(f"GRANT EXECUTE ON PROCEDURE crime_management.{name} TO '{role}';")
for role, views in {
    'crime_officer':['v_case_details','v_case_person_details','v_analysis_reports','v_user_permissions'],
    'crime_technician':['v_audit_log','v_user_permissions'],
    'crime_public':['v_public_monthly_statistics']
}.items():
    for view in views:
        parts.append(f"GRANT SELECT ON crime_management.{view} TO '{role}';")
for role in role_procedures:
    for view in ['v_case_details','v_case_person_details','v_analysis_reports','v_audit_log','v_public_monthly_statistics','v_user_permissions']:
        parts.append(f"GRANT SELECT ON crime_management.{view} TO '{role}';")
parts.append("GRANT 'crime_officer' TO 'crime_manager';")
for name, password in credentials.items():
    mysql_role = {'officer_demo':'crime_officer','officer_second_demo':'crime_officer','manager_demo':'crime_manager','technician_demo':'crime_technician','public_demo':'crime_public'}[name]
    parts.append(f"CREATE USER IF NOT EXISTS '{name}'@'localhost' IDENTIFIED BY {sql(password)};")
    grants = ','.join(sql(role) for role in dict.fromkeys([mysql_role,'crime_public']))
    parts.append(f"GRANT {grants} TO '{name}'@'localhost';")
    parts.append(f"SET DEFAULT ROLE ALL TO '{name}'@'localhost';")

result = '\n\n'.join(parts)+'\n'
assert not re.search(r'^\s*--', result, re.M)
(ROOT/'database/core/crime.complete.sql').write_text(result, encoding='utf-8')
print('Prepared complete script:', len(result.splitlines()), 'lines')
