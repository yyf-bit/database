CREATE DATABASE IF NOT EXISTS crime_management
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;
 USE crime_management;
 SELECT DATABASE();
 
CREATE TABLE IF NOT EXISTS district(
    district_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    district_name VARCHAR(50) NOT NULL,
    district_code VARCHAR(12) NOT NULL UNIQUE
) ENGINE = InnoDB;

INSERT INTO district (district_name, district_code)
SELECT seed.district_name, seed.district_code
FROM (
    SELECT '示例一区' AS district_name, 'DEMO001' AS district_code
    UNION ALL
    SELECT '示例二区', 'DEMO002'
) AS seed
WHERE NOT EXISTS (
    SELECT 1 FROM district AS d WHERE d.district_code = seed.district_code
);

SELECT * FROM district;

CREATE TABLE IF NOT EXISTS department(
    department_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL,
    district_id INT UNSIGNED NOT NULL,
    CONSTRAINT fk_dapartment_district
        FOREIGN KEY(district_id)
        REFERENCES district(district_id)
) ENGINE = INnoDB;

insert into department(department_name, district_id)
select '示例一区办案单位', district_id
from district
where district_code = 'DEMO001'
  AND NOT EXISTS (
      SELECT 1 FROM department AS dep
      WHERE dep.department_name = '示例一区办案单位'
        AND dep.district_id = district.district_id
  );

insert into department(department_name, district_id)
select '示例二区办案单位', district_id
from district
where district_code = 'DEMO002'
  AND NOT EXISTS (
      SELECT 1 FROM department AS dep
      WHERE dep.department_name = '示例二区办案单位'
        AND dep.district_id = district.district_id
  );

select dep.department_id,
       dep.department_name,
       dis.district_name
from department as dep
join district as dis
    on dep.district_id = dis.district_id;
    
CREATE TABLE IF NOT EXISTS user_account(
    user_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_name varchar(50) not null unique,
    password_hash varchar(255) not null,
    account_status varchar(20) not null default 'active',
    created_at datetime not null default current_timestamp,
    constraint chk_user_account_status
        check(account_status in ('active','disable'))
) engine = innodb;
CREATE TABLE IF NOT EXISTS role (
    role_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    role_code VARCHAR(30) NOT NULL UNIQUE,
    role_name VARCHAR(50) NOT NULL
) ENGINE = InnoDB;
CREATE TABLE IF NOT EXISTS user_role(
    user_id int unsigned not null,
    role_id int unsigned not null,
    primary key(user_id, role_id),
    constraint fk_user_role_user
        foreign key (user_id)
        references user_account(user_id),
	constraint fk_user_role_role
        foreign key (role_id)
        references role(role_id)
) engine = innodb;

INSERT INTO role (role_code, role_name)
SELECT seed.role_code, seed.role_name
FROM (
    SELECT 'officer' AS role_code, '普通办案人员' AS role_name
    UNION ALL
    SELECT 'manager', '管理人员'
    UNION ALL
    SELECT 'technician', '技术维护人员'
) AS seed
WHERE NOT EXISTS (
    SELECT 1 FROM role AS r WHERE r.role_code = seed.role_code
);
    
select * from role;

CREATE TABLE IF NOT EXISTS police(
    police_id int unsigned auto_increment primary key,
    user_id int unsigned not null unique,
    badge_no varchar(30) not null unique,
	police_name varchar(50) not null,
    department_id int unsigned not null,
    position varchar(50),
    phone varchar(20),
    constraint fk_police_user
        foreign key (user_id)
        references user_account (user_id),
    constraint fk_police_department
        foreign key (department_id)
        references department(department_id)
) engine = innodb;

CREATE TABLE IF NOT EXISTS crime_case(
    case_id int unsigned auto_increment primary key,
    case_no varchar(30) not null unique,
    case_type varchar(30) not null,
    case_time datetime not null,
    district_id int unsigned not null,
    address varchar(200) not null,
    case_status varchar(20) not null default 'filed',
    file_time datetime not null,
    close_time datetime,
    case_desc text,
    lead_police_id int unsigned,
    INDEX idx_case_district_time (district_id, case_time),
    INDEX idx_case_police_status (lead_police_id, case_status),
    constraint fk_case_district
        foreign key (district_id)
        references district (district_id),
	constraint fk_case_lead_police
        foreign key (lead_police_id)
        references police(police_id),
	constraint hk_case_status
        check(case_status in ('filed','investigating','closed')),
	constraint chk_case_close_time
        CHECK (close_time IS NULL OR close_time >= file_time),
	constraint chk_case_closed
        check(
            (case_status = 'closed' and close_time is not null)
            or
            (case_status <> 'closed' and close_time is null)
		)
) engine = innodb; 

ALTER TABLE crime_case
    DROP CHECK chk_case_close_time,
    ADD CONSTRAINT chk_case_close_time
        CHECK (close_time IS NULL OR close_time >= file_time);

use crime_management;
CREATE TABLE IF NOT EXISTS person (
    person_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    person_name VARCHAR(50) NOT NULL,
    birth_date DATE,
    id_card VARCHAR(18) UNIQUE,
    phone VARCHAR(20),
    registered_address VARCHAR(200),
    current_address VARCHAR(200)
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS case_person (
    case_id INT UNSIGNED NOT NULL,
    person_id INT UNSIGNED NOT NULL,
    involvement_role VARCHAR(30) NOT NULL,
    involvement_desc TEXT,

    PRIMARY KEY (case_id, person_id),
    INDEX idx_case_person_person (person_id, case_id),

    CONSTRAINT fk_case_person_case
        FOREIGN KEY (case_id)
        REFERENCES crime_case (case_id),

    CONSTRAINT fk_case_person_person
        FOREIGN KEY (person_id)
        REFERENCES person (person_id)
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS analysis_request (
    request_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id INT UNSIGNED NOT NULL,
    start_time DATETIME NOT NULL,
    end_time DATETIME NOT NULL,
    district_id INT UNSIGNED,
    case_type VARCHAR(30),
    requested_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    request_status VARCHAR(20) NOT NULL DEFAULT 'pending',
    INDEX idx_request_user_time (user_id, requested_at),

    CONSTRAINT fk_request_user
        FOREIGN KEY (user_id)
        REFERENCES user_account (user_id),

    CONSTRAINT fk_request_district
        FOREIGN KEY (district_id)
        REFERENCES district (district_id),

    CONSTRAINT chk_request_time
        CHECK (end_time > start_time),

    CONSTRAINT chk_request_status
        CHECK (
            request_status IN (
                'pending', 'processing', 'completed', 'failed'
            )
        )
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS analysis_report (
    report_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    request_id INT UNSIGNED NOT NULL UNIQUE,
    report_title VARCHAR(100) NOT NULL,
    content TEXT NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_report_request
        FOREIGN KEY (request_id)
        REFERENCES analysis_request (request_id)
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS audit_log (
    log_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id INT UNSIGNED NOT NULL,
    operation_type VARCHAR(30) NOT NULL,
    target_table VARCHAR(64) NOT NULL,
    target_id VARCHAR(100),
    operation_desc TEXT,
    operated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_log_user_time (user_id, operated_at),

    CONSTRAINT fk_audit_log_user
        FOREIGN KEY (user_id)
        REFERENCES user_account (user_id)
) ENGINE = InnoDB;

INSERT INTO user_account (user_name, password_hash)
SELECT 'officer_demo', 'scrypt:32768:8:1$NgmMoytl4vclA7Di$017b0e68a67321d1ccf68e37e15bfcea000cfc493408390b95e09d402464347eacb80b83f8f2f8ba557e65b799a4fe5efb2b74247572a30607d91960504b7f08'
WHERE NOT EXISTS (
    SELECT 1 FROM user_account WHERE user_name = 'officer_demo'
);

INSERT INTO user_role (user_id, role_id)
SELECT u.user_id, r.role_id
FROM user_account AS u
CROSS JOIN role AS r
WHERE u.user_name = 'officer_demo'
  AND r.role_code = 'officer'
  AND NOT EXISTS (
      SELECT 1
      FROM user_role AS ur
      WHERE ur.user_id = u.user_id
        AND ur.role_id = r.role_id
  );
  


SELECT
    u.user_id,
    u.user_name,
    r.role_name
FROM user_account AS u
JOIN user_role AS ur ON u.user_id = ur.user_id
JOIN role AS r ON ur.role_id = r.role_id
WHERE u.user_name = 'officer_demo';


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


INSERT INTO permission(permission_code,permission_name) SELECT 'case.read','查询授权案件' WHERE NOT EXISTS(SELECT 1 FROM permission WHERE permission_code='case.read');

INSERT INTO permission(permission_code,permission_name) SELECT 'case.write','维护授权案件' WHERE NOT EXISTS(SELECT 1 FROM permission WHERE permission_code='case.write');

INSERT INTO permission(permission_code,permission_name) SELECT 'case.manage_district','管理本辖区案件' WHERE NOT EXISTS(SELECT 1 FROM permission WHERE permission_code='case.manage_district');

INSERT INTO permission(permission_code,permission_name) SELECT 'person.write','维护涉案人员' WHERE NOT EXISTS(SELECT 1 FROM permission WHERE permission_code='person.write');

INSERT INTO permission(permission_code,permission_name) SELECT 'analysis.run','生成授权范围分析' WHERE NOT EXISTS(SELECT 1 FROM permission WHERE permission_code='analysis.run');

INSERT INTO permission(permission_code,permission_name) SELECT 'account.manage','账户与角色管理' WHERE NOT EXISTS(SELECT 1 FROM permission WHERE permission_code='account.manage');

INSERT INTO permission(permission_code,permission_name) SELECT 'audit.read','审计查询' WHERE NOT EXISTS(SELECT 1 FROM permission WHERE permission_code='audit.read');

INSERT INTO permission(permission_code,permission_name) SELECT 'public.read','公共统计查询' WHERE NOT EXISTS(SELECT 1 FROM permission WHERE permission_code='public.read');

INSERT INTO role(role_code,role_name) SELECT 'public','公众' WHERE NOT EXISTS(SELECT 1 FROM role WHERE role_code='public');

INSERT INTO role_permission(role_id,permission_id) SELECT r.role_id,p.permission_id FROM role r CROSS JOIN permission p WHERE r.role_code='officer' AND p.permission_code='case.read' AND NOT EXISTS(SELECT 1 FROM role_permission rp WHERE rp.role_id=r.role_id AND rp.permission_id=p.permission_id);

INSERT INTO role_permission(role_id,permission_id) SELECT r.role_id,p.permission_id FROM role r CROSS JOIN permission p WHERE r.role_code='officer' AND p.permission_code='case.write' AND NOT EXISTS(SELECT 1 FROM role_permission rp WHERE rp.role_id=r.role_id AND rp.permission_id=p.permission_id);

INSERT INTO role_permission(role_id,permission_id) SELECT r.role_id,p.permission_id FROM role r CROSS JOIN permission p WHERE r.role_code='officer' AND p.permission_code='person.write' AND NOT EXISTS(SELECT 1 FROM role_permission rp WHERE rp.role_id=r.role_id AND rp.permission_id=p.permission_id);

INSERT INTO role_permission(role_id,permission_id) SELECT r.role_id,p.permission_id FROM role r CROSS JOIN permission p WHERE r.role_code='officer' AND p.permission_code='analysis.run' AND NOT EXISTS(SELECT 1 FROM role_permission rp WHERE rp.role_id=r.role_id AND rp.permission_id=p.permission_id);

INSERT INTO role_permission(role_id,permission_id) SELECT r.role_id,p.permission_id FROM role r CROSS JOIN permission p WHERE r.role_code='officer' AND p.permission_code='public.read' AND NOT EXISTS(SELECT 1 FROM role_permission rp WHERE rp.role_id=r.role_id AND rp.permission_id=p.permission_id);

INSERT INTO role_permission(role_id,permission_id) SELECT r.role_id,p.permission_id FROM role r CROSS JOIN permission p WHERE r.role_code='manager' AND p.permission_code='case.read' AND NOT EXISTS(SELECT 1 FROM role_permission rp WHERE rp.role_id=r.role_id AND rp.permission_id=p.permission_id);

INSERT INTO role_permission(role_id,permission_id) SELECT r.role_id,p.permission_id FROM role r CROSS JOIN permission p WHERE r.role_code='manager' AND p.permission_code='case.write' AND NOT EXISTS(SELECT 1 FROM role_permission rp WHERE rp.role_id=r.role_id AND rp.permission_id=p.permission_id);

INSERT INTO role_permission(role_id,permission_id) SELECT r.role_id,p.permission_id FROM role r CROSS JOIN permission p WHERE r.role_code='manager' AND p.permission_code='case.manage_district' AND NOT EXISTS(SELECT 1 FROM role_permission rp WHERE rp.role_id=r.role_id AND rp.permission_id=p.permission_id);

INSERT INTO role_permission(role_id,permission_id) SELECT r.role_id,p.permission_id FROM role r CROSS JOIN permission p WHERE r.role_code='manager' AND p.permission_code='person.write' AND NOT EXISTS(SELECT 1 FROM role_permission rp WHERE rp.role_id=r.role_id AND rp.permission_id=p.permission_id);

INSERT INTO role_permission(role_id,permission_id) SELECT r.role_id,p.permission_id FROM role r CROSS JOIN permission p WHERE r.role_code='manager' AND p.permission_code='analysis.run' AND NOT EXISTS(SELECT 1 FROM role_permission rp WHERE rp.role_id=r.role_id AND rp.permission_id=p.permission_id);

INSERT INTO role_permission(role_id,permission_id) SELECT r.role_id,p.permission_id FROM role r CROSS JOIN permission p WHERE r.role_code='manager' AND p.permission_code='public.read' AND NOT EXISTS(SELECT 1 FROM role_permission rp WHERE rp.role_id=r.role_id AND rp.permission_id=p.permission_id);

INSERT INTO role_permission(role_id,permission_id) SELECT r.role_id,p.permission_id FROM role r CROSS JOIN permission p WHERE r.role_code='technician' AND p.permission_code='account.manage' AND NOT EXISTS(SELECT 1 FROM role_permission rp WHERE rp.role_id=r.role_id AND rp.permission_id=p.permission_id);

INSERT INTO role_permission(role_id,permission_id) SELECT r.role_id,p.permission_id FROM role r CROSS JOIN permission p WHERE r.role_code='technician' AND p.permission_code='audit.read' AND NOT EXISTS(SELECT 1 FROM role_permission rp WHERE rp.role_id=r.role_id AND rp.permission_id=p.permission_id);

INSERT INTO role_permission(role_id,permission_id) SELECT r.role_id,p.permission_id FROM role r CROSS JOIN permission p WHERE r.role_code='technician' AND p.permission_code='public.read' AND NOT EXISTS(SELECT 1 FROM role_permission rp WHERE rp.role_id=r.role_id AND rp.permission_id=p.permission_id);

INSERT INTO role_permission(role_id,permission_id) SELECT r.role_id,p.permission_id FROM role r CROSS JOIN permission p WHERE r.role_code='public' AND p.permission_code='public.read' AND NOT EXISTS(SELECT 1 FROM role_permission rp WHERE rp.role_id=r.role_id AND rp.permission_id=p.permission_id);

INSERT INTO user_account(user_name,password_hash) SELECT 'root','!database_login_only' WHERE NOT EXISTS(SELECT 1 FROM user_account WHERE user_name='root');

INSERT INTO user_role(user_id,role_id) SELECT u.user_id,r.role_id FROM user_account u CROSS JOIN role r WHERE u.user_name='root' AND r.role_code='technician' AND NOT EXISTS(SELECT 1 FROM user_role ur WHERE ur.user_id=u.user_id AND ur.role_id=r.role_id);

INSERT INTO user_account(user_name,password_hash) SELECT 'officer_second_demo','!database_login_only' WHERE NOT EXISTS(SELECT 1 FROM user_account WHERE user_name='officer_second_demo');

INSERT INTO user_role(user_id,role_id) SELECT u.user_id,r.role_id FROM user_account u CROSS JOIN role r WHERE u.user_name='officer_second_demo' AND r.role_code='officer' AND NOT EXISTS(SELECT 1 FROM user_role ur WHERE ur.user_id=u.user_id AND ur.role_id=r.role_id);

INSERT INTO user_account(user_name,password_hash) SELECT 'manager_demo','!database_login_only' WHERE NOT EXISTS(SELECT 1 FROM user_account WHERE user_name='manager_demo');

INSERT INTO user_role(user_id,role_id) SELECT u.user_id,r.role_id FROM user_account u CROSS JOIN role r WHERE u.user_name='manager_demo' AND r.role_code='manager' AND NOT EXISTS(SELECT 1 FROM user_role ur WHERE ur.user_id=u.user_id AND ur.role_id=r.role_id);

INSERT INTO user_account(user_name,password_hash) SELECT 'technician_demo','!database_login_only' WHERE NOT EXISTS(SELECT 1 FROM user_account WHERE user_name='technician_demo');

INSERT INTO user_role(user_id,role_id) SELECT u.user_id,r.role_id FROM user_account u CROSS JOIN role r WHERE u.user_name='technician_demo' AND r.role_code='technician' AND NOT EXISTS(SELECT 1 FROM user_role ur WHERE ur.user_id=u.user_id AND ur.role_id=r.role_id);

INSERT INTO user_account(user_name,password_hash) SELECT 'public_demo','!database_login_only' WHERE NOT EXISTS(SELECT 1 FROM user_account WHERE user_name='public_demo');

INSERT INTO user_role(user_id,role_id) SELECT u.user_id,r.role_id FROM user_account u CROSS JOIN role r WHERE u.user_name='public_demo' AND r.role_code='public' AND NOT EXISTS(SELECT 1 FROM user_role ur WHERE ur.user_id=u.user_id AND ur.role_id=r.role_id);

INSERT INTO police(user_id,badge_no,police_name,department_id) SELECT u.user_id,'DEMO-P001','演示办案员甲',MIN(dep.department_id) FROM user_account u CROSS JOIN department dep JOIN district d ON d.district_id=dep.district_id WHERE u.user_name='officer_demo' AND d.district_code='DEMO001' AND NOT EXISTS(SELECT 1 FROM police p WHERE p.user_id=u.user_id) GROUP BY u.user_id;

INSERT INTO police(user_id,badge_no,police_name,department_id) SELECT u.user_id,'DEMO-M001','演示管理人员',MIN(dep.department_id) FROM user_account u CROSS JOIN department dep JOIN district d ON d.district_id=dep.district_id WHERE u.user_name='manager_demo' AND d.district_code='DEMO001' AND NOT EXISTS(SELECT 1 FROM police p WHERE p.user_id=u.user_id) GROUP BY u.user_id;

INSERT INTO police(user_id,badge_no,police_name,department_id) SELECT u.user_id,'DEMO-P002','演示办案员乙',MIN(dep.department_id) FROM user_account u CROSS JOIN department dep JOIN district d ON d.district_id=dep.district_id WHERE u.user_name='officer_second_demo' AND d.district_code='DEMO002' AND NOT EXISTS(SELECT 1 FROM police p WHERE p.user_id=u.user_id) GROUP BY u.user_id;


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


DELIMITER $$

DROP PROCEDURE IF EXISTS sp_create_case$$
CREATE PROCEDURE sp_create_case(IN p_no VARCHAR(30), IN p_type VARCHAR(30), IN p_time DATETIME,
IN p_district INT UNSIGNED, IN p_address VARCHAR(200), IN p_file DATETIME,
IN p_lead INT UNSIGNED, IN p_desc TEXT, OUT p_id INT UNSIGNED) SQL SECURITY DEFINER
BEGIN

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
END$$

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

DROP PROCEDURE IF EXISTS sp_add_person$$
CREATE PROCEDURE sp_add_person(IN p_case INT UNSIGNED, IN p_name VARCHAR(50), IN p_birth DATE,
IN p_id_card VARCHAR(18), IN p_phone VARCHAR(20), IN p_registered VARCHAR(200),
IN p_current VARCHAR(200), IN p_role VARCHAR(30), OUT p_person INT UNSIGNED) SQL SECURITY DEFINER
BEGIN

    DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
    START TRANSACTION;
    IF NOT fn_has_permission('person.write') OR NOT fn_can_access_case(p_case) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Person access denied'; END IF;
    INSERT INTO person(person_name,birth_date,id_card,phone,registered_address,current_address)
    VALUES(p_name,p_birth,p_id_card,p_phone,p_registered,p_current);
    SET p_person=LAST_INSERT_ID();
    INSERT INTO case_person(case_id,person_id,involvement_role) VALUES(p_case,p_person,p_role);
    COMMIT;
END$$

DROP PROCEDURE IF EXISTS sp_link_person$$
CREATE PROCEDURE sp_link_person(IN p_case INT UNSIGNED, IN p_person INT UNSIGNED, IN p_role VARCHAR(30), IN p_desc TEXT) SQL SECURITY DEFINER
BEGIN

    IF NOT fn_has_permission('person.write') OR NOT fn_can_access_case(p_case) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Person access denied'; END IF;
    IF SUBSTRING_INDEX(SESSION_USER(),'@',1)<>'root' AND NOT EXISTS(
        SELECT 1 FROM case_person cp WHERE cp.person_id=p_person AND fn_can_access_case(cp.case_id)
    ) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Existing person outside access scope'; END IF;
    INSERT INTO case_person(case_id,person_id,involvement_role,involvement_desc) VALUES(p_case,p_person,p_role,p_desc);
END$$

DROP PROCEDURE IF EXISTS sp_unlink_person$$
CREATE PROCEDURE sp_unlink_person(IN p_case INT UNSIGNED, IN p_person INT UNSIGNED) SQL SECURITY DEFINER
BEGIN

    IF NOT fn_has_permission('person.write') OR NOT fn_can_access_case(p_case) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Person access denied'; END IF;
    DELETE FROM case_person WHERE case_id=p_case AND person_id=p_person;
END$$

DROP PROCEDURE IF EXISTS sp_request_analysis$$
CREATE PROCEDURE sp_request_analysis(IN p_start DATETIME, IN p_end DATETIME, IN p_district INT UNSIGNED, IN p_type VARCHAR(30), OUT p_id INT UNSIGNED) SQL SECURITY DEFINER
BEGIN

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
END$$

DROP PROCEDURE IF EXISTS sp_generate_report$$
CREATE PROCEDURE sp_generate_report(IN p_request INT UNSIGNED) SQL SECURITY DEFINER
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
    AND fn_can_access_case(case_id);
    INSERT INTO analysis_report(request_id,report_title,content)
    VALUES(p_request,CONCAT('案件统计报告-',p_request),JSON_OBJECT('start_time',v_start,'end_time_exclusive',v_end,
        'district_id',v_district,'case_type',v_type,'total_cases',v_total,'closed_cases',v_closed,
        'open_cases',v_total-v_closed,'closed_rate',IF(v_total=0,0,ROUND(v_closed/v_total,4)),
        'scope_user_id',fn_actor_user_id()));
    UPDATE analysis_request SET request_status='completed' WHERE request_id=p_request;
    COMMIT;
END$$

DROP PROCEDURE IF EXISTS sp_set_account_status$$
CREATE PROCEDURE sp_set_account_status(IN p_user INT UNSIGNED, IN p_status VARCHAR(20)) SQL SECURITY DEFINER
BEGIN

    IF NOT fn_has_permission('account.manage') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Account management denied'; END IF;
    IF p_user=fn_actor_user_id() OR EXISTS(SELECT 1 FROM user_account WHERE user_id=p_user AND user_name='root') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Cannot change protected account'; END IF;
    IF NOT EXISTS(SELECT 1 FROM user_account WHERE user_id=p_user) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Account not found'; END IF;
    UPDATE user_account SET account_status=p_status WHERE user_id=p_user;
END$$

DROP PROCEDURE IF EXISTS sp_assign_role$$
CREATE PROCEDURE sp_assign_role(IN p_user INT UNSIGNED, IN p_role VARCHAR(30)) SQL SECURITY DEFINER
BEGIN

    IF NOT fn_has_permission('account.manage') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Role management denied'; END IF;
    IF NOT EXISTS(SELECT 1 FROM role WHERE role_code=p_role) OR NOT EXISTS(SELECT 1 FROM user_account WHERE user_id=p_user) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Account or role not found'; END IF;
    INSERT INTO user_role(user_id,role_id) SELECT p_user,role_id FROM role r WHERE role_code=p_role
    AND NOT EXISTS(SELECT 1 FROM user_role ur WHERE ur.user_id=p_user AND ur.role_id=r.role_id);
END$$

DROP PROCEDURE IF EXISTS sp_delete_case$$
CREATE PROCEDURE sp_delete_case(IN p_case INT UNSIGNED) SQL SECURITY DEFINER
BEGIN

    DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
    START TRANSACTION;
    IF NOT fn_has_permission('case.manage_district') OR NOT fn_can_access_case(p_case) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Delete denied'; END IF;
    IF EXISTS(SELECT 1 FROM crime_case WHERE case_id=p_case AND case_status<>'filed') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Only filed cases may be deleted'; END IF;
    DELETE FROM case_person WHERE case_id=p_case;
    DELETE FROM crime_case WHERE case_id=p_case;
    COMMIT;
END$$

DROP PROCEDURE IF EXISTS sp_revoke_role$$
CREATE PROCEDURE sp_revoke_role(IN p_user INT UNSIGNED, IN p_role VARCHAR(30)) SQL SECURITY DEFINER
BEGIN

    IF NOT fn_has_permission('account.manage') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Role management denied'; END IF;
    IF p_user=fn_actor_user_id() OR EXISTS(SELECT 1 FROM user_account WHERE user_id=p_user AND user_name='root') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Cannot change protected account'; END IF;
    DELETE ur FROM user_role ur JOIN role r ON r.role_id=ur.role_id WHERE ur.user_id=p_user AND r.role_code=p_role;
END$$

DROP PROCEDURE IF EXISTS sp_update_person$$
CREATE PROCEDURE sp_update_person(IN p_person INT UNSIGNED, IN p_name VARCHAR(50), IN p_phone VARCHAR(20), IN p_current VARCHAR(200)) SQL SECURITY DEFINER
BEGIN

    IF NOT fn_has_permission('person.write') OR NOT EXISTS(SELECT 1 FROM case_person WHERE person_id=p_person AND fn_can_access_case(case_id)) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Person access denied'; END IF;
    UPDATE person SET person_name=p_name,phone=p_phone,current_address=p_current WHERE person_id=p_person;
END$$

DROP TRIGGER IF EXISTS trg_case_validate_insert$$
CREATE TRIGGER trg_case_validate_insert BEFORE INSERT ON crime_case FOR EACH ROW
BEGIN
    
    IF TRIM(NEW.case_no)='' OR TRIM(NEW.case_type)='' OR TRIM(NEW.address)='' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Case fields cannot be blank'; END IF;
    IF NEW.lead_police_id IS NOT NULL AND NOT EXISTS(SELECT 1 FROM police p JOIN department d ON d.department_id=p.department_id WHERE p.police_id=NEW.lead_police_id AND d.district_id=NEW.district_id) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Lead officer district mismatch'; END IF;
END$$

DROP TRIGGER IF EXISTS trg_case_validate_update$$
CREATE TRIGGER trg_case_validate_update BEFORE UPDATE ON crime_case FOR EACH ROW
BEGIN
    IF OLD.case_status='closed' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Closed cases are read-only'; END IF;
    IF TRIM(NEW.case_no)='' OR TRIM(NEW.case_type)='' OR TRIM(NEW.address)='' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Case fields cannot be blank'; END IF;
    IF NEW.lead_police_id IS NOT NULL AND NOT EXISTS(SELECT 1 FROM police p JOIN department d ON d.department_id=p.department_id WHERE p.police_id=NEW.lead_police_id AND d.district_id=NEW.district_id) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Lead officer district mismatch'; END IF;
END$$

DROP TRIGGER IF EXISTS trg_request_validate_insert$$
CREATE TRIGGER trg_request_validate_insert BEFORE INSERT ON analysis_request FOR EACH ROW
BEGIN
    
    IF NEW.request_status='completed' AND NOT EXISTS(SELECT 1 FROM analysis_report WHERE request_id=NEW.request_id) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Completed request requires a report'; END IF;
END$$

DROP TRIGGER IF EXISTS trg_request_validate_update$$
CREATE TRIGGER trg_request_validate_update BEFORE UPDATE ON analysis_request FOR EACH ROW
BEGIN
    IF OLD.request_status='completed' AND NEW.request_status<>'completed' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Completed request is immutable'; END IF;
    IF NEW.request_status='completed' AND NOT EXISTS(SELECT 1 FROM analysis_report WHERE request_id=NEW.request_id) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Completed request requires a report'; END IF;
END$$

DROP TRIGGER IF EXISTS trg_report_block_update$$
CREATE TRIGGER trg_report_block_update BEFORE UPDATE ON analysis_report FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Generated reports are immutable';
END$$

DROP TRIGGER IF EXISTS trg_report_block_delete$$
CREATE TRIGGER trg_report_block_delete BEFORE DELETE ON analysis_report FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Generated reports are immutable';
END$$

DROP TRIGGER IF EXISTS trg_report_validate_insert$$
CREATE TRIGGER trg_report_validate_insert BEFORE INSERT ON analysis_report FOR EACH ROW
BEGIN
    IF NOT EXISTS(SELECT 1 FROM analysis_request WHERE request_id=NEW.request_id AND request_status='processing') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Report requires a processing request'; END IF;
END$$

DROP TRIGGER IF EXISTS trg_person_validate_insert$$
CREATE TRIGGER trg_person_validate_insert BEFORE INSERT ON person FOR EACH ROW
BEGIN
    IF TRIM(NEW.person_name)='' OR NEW.birth_date>CURRENT_DATE() THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Invalid person name or birth date'; END IF;
END$$

DROP TRIGGER IF EXISTS trg_person_validate_update$$
CREATE TRIGGER trg_person_validate_update BEFORE UPDATE ON person FOR EACH ROW
BEGIN
    IF TRIM(NEW.person_name)='' OR NEW.birth_date>CURRENT_DATE() THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Invalid person name or birth date'; END IF;
END$$

DROP TRIGGER IF EXISTS trg_audit_district_insert$$
CREATE TRIGGER trg_audit_district_insert AFTER INSERT ON district FOR EACH ROW
BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'INSERT','district',CAST(NEW.district_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER()));
END$$

DROP TRIGGER IF EXISTS trg_audit_district_update$$
CREATE TRIGGER trg_audit_district_update AFTER UPDATE ON district FOR EACH ROW
BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'UPDATE','district',CAST(NEW.district_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER()));
END$$

DROP TRIGGER IF EXISTS trg_audit_district_delete$$
CREATE TRIGGER trg_audit_district_delete AFTER DELETE ON district FOR EACH ROW
BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'DELETE','district',CAST(OLD.district_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER()));
END$$

DROP TRIGGER IF EXISTS trg_audit_department_insert$$
CREATE TRIGGER trg_audit_department_insert AFTER INSERT ON department FOR EACH ROW
BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'INSERT','department',CAST(NEW.department_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER()));
END$$

DROP TRIGGER IF EXISTS trg_audit_department_update$$
CREATE TRIGGER trg_audit_department_update AFTER UPDATE ON department FOR EACH ROW
BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'UPDATE','department',CAST(NEW.department_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER()));
END$$

DROP TRIGGER IF EXISTS trg_audit_department_delete$$
CREATE TRIGGER trg_audit_department_delete AFTER DELETE ON department FOR EACH ROW
BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'DELETE','department',CAST(OLD.department_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER()));
END$$

DROP TRIGGER IF EXISTS trg_audit_user_account_insert$$
CREATE TRIGGER trg_audit_user_account_insert AFTER INSERT ON user_account FOR EACH ROW
BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'INSERT','user_account',CAST(NEW.user_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER()));
END$$

DROP TRIGGER IF EXISTS trg_audit_user_account_update$$
CREATE TRIGGER trg_audit_user_account_update AFTER UPDATE ON user_account FOR EACH ROW
BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'UPDATE','user_account',CAST(NEW.user_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER()));
END$$

DROP TRIGGER IF EXISTS trg_audit_user_account_delete$$
CREATE TRIGGER trg_audit_user_account_delete AFTER DELETE ON user_account FOR EACH ROW
BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'DELETE','user_account',CAST(OLD.user_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER()));
END$$

DROP TRIGGER IF EXISTS trg_audit_role_insert$$
CREATE TRIGGER trg_audit_role_insert AFTER INSERT ON role FOR EACH ROW
BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'INSERT','role',CAST(NEW.role_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER()));
END$$

DROP TRIGGER IF EXISTS trg_audit_role_update$$
CREATE TRIGGER trg_audit_role_update AFTER UPDATE ON role FOR EACH ROW
BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'UPDATE','role',CAST(NEW.role_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER()));
END$$

DROP TRIGGER IF EXISTS trg_audit_role_delete$$
CREATE TRIGGER trg_audit_role_delete AFTER DELETE ON role FOR EACH ROW
BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'DELETE','role',CAST(OLD.role_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER()));
END$$

DROP TRIGGER IF EXISTS trg_audit_user_role_insert$$
CREATE TRIGGER trg_audit_user_role_insert AFTER INSERT ON user_role FOR EACH ROW
BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'INSERT','user_role',CONCAT(NEW.user_id,':',NEW.role_id),JSON_OBJECT('session_user',SESSION_USER()));
END$$

DROP TRIGGER IF EXISTS trg_audit_user_role_update$$
CREATE TRIGGER trg_audit_user_role_update AFTER UPDATE ON user_role FOR EACH ROW
BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'UPDATE','user_role',CONCAT(NEW.user_id,':',NEW.role_id),JSON_OBJECT('session_user',SESSION_USER()));
END$$

DROP TRIGGER IF EXISTS trg_audit_user_role_delete$$
CREATE TRIGGER trg_audit_user_role_delete AFTER DELETE ON user_role FOR EACH ROW
BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'DELETE','user_role',CONCAT(OLD.user_id,':',OLD.role_id),JSON_OBJECT('session_user',SESSION_USER()));
END$$

DROP TRIGGER IF EXISTS trg_audit_police_insert$$
CREATE TRIGGER trg_audit_police_insert AFTER INSERT ON police FOR EACH ROW
BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'INSERT','police',CAST(NEW.police_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER()));
END$$

DROP TRIGGER IF EXISTS trg_audit_police_update$$
CREATE TRIGGER trg_audit_police_update AFTER UPDATE ON police FOR EACH ROW
BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'UPDATE','police',CAST(NEW.police_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER()));
END$$

DROP TRIGGER IF EXISTS trg_audit_police_delete$$
CREATE TRIGGER trg_audit_police_delete AFTER DELETE ON police FOR EACH ROW
BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'DELETE','police',CAST(OLD.police_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER()));
END$$

DROP TRIGGER IF EXISTS trg_audit_crime_case_insert$$
CREATE TRIGGER trg_audit_crime_case_insert AFTER INSERT ON crime_case FOR EACH ROW
BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'INSERT','crime_case',CAST(NEW.case_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER(),'status',NEW.case_status,'lead_police_id',NEW.lead_police_id));
END$$

DROP TRIGGER IF EXISTS trg_audit_crime_case_update$$
CREATE TRIGGER trg_audit_crime_case_update AFTER UPDATE ON crime_case FOR EACH ROW
BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'UPDATE','crime_case',CAST(NEW.case_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER(),'old_status',OLD.case_status,'new_status',NEW.case_status,'old_lead',OLD.lead_police_id,'new_lead',NEW.lead_police_id));
END$$

DROP TRIGGER IF EXISTS trg_audit_crime_case_delete$$
CREATE TRIGGER trg_audit_crime_case_delete AFTER DELETE ON crime_case FOR EACH ROW
BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'DELETE','crime_case',CAST(OLD.case_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER(),'status',OLD.case_status,'lead_police_id',OLD.lead_police_id));
END$$

DROP TRIGGER IF EXISTS trg_audit_person_insert$$
CREATE TRIGGER trg_audit_person_insert AFTER INSERT ON person FOR EACH ROW
BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'INSERT','person',CAST(NEW.person_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER()));
END$$

DROP TRIGGER IF EXISTS trg_audit_person_update$$
CREATE TRIGGER trg_audit_person_update AFTER UPDATE ON person FOR EACH ROW
BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'UPDATE','person',CAST(NEW.person_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER()));
END$$

DROP TRIGGER IF EXISTS trg_audit_person_delete$$
CREATE TRIGGER trg_audit_person_delete AFTER DELETE ON person FOR EACH ROW
BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'DELETE','person',CAST(OLD.person_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER()));
END$$

DROP TRIGGER IF EXISTS trg_audit_case_person_insert$$
CREATE TRIGGER trg_audit_case_person_insert AFTER INSERT ON case_person FOR EACH ROW
BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'INSERT','case_person',CONCAT(NEW.case_id,':',NEW.person_id),JSON_OBJECT('session_user',SESSION_USER()));
END$$

DROP TRIGGER IF EXISTS trg_audit_case_person_update$$
CREATE TRIGGER trg_audit_case_person_update AFTER UPDATE ON case_person FOR EACH ROW
BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'UPDATE','case_person',CONCAT(NEW.case_id,':',NEW.person_id),JSON_OBJECT('session_user',SESSION_USER()));
END$$

DROP TRIGGER IF EXISTS trg_audit_case_person_delete$$
CREATE TRIGGER trg_audit_case_person_delete AFTER DELETE ON case_person FOR EACH ROW
BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'DELETE','case_person',CONCAT(OLD.case_id,':',OLD.person_id),JSON_OBJECT('session_user',SESSION_USER()));
END$$

DROP TRIGGER IF EXISTS trg_audit_analysis_request_insert$$
CREATE TRIGGER trg_audit_analysis_request_insert AFTER INSERT ON analysis_request FOR EACH ROW
BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'INSERT','analysis_request',CAST(NEW.request_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER()));
END$$

DROP TRIGGER IF EXISTS trg_audit_analysis_request_update$$
CREATE TRIGGER trg_audit_analysis_request_update AFTER UPDATE ON analysis_request FOR EACH ROW
BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'UPDATE','analysis_request',CAST(NEW.request_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER()));
END$$

DROP TRIGGER IF EXISTS trg_audit_analysis_request_delete$$
CREATE TRIGGER trg_audit_analysis_request_delete AFTER DELETE ON analysis_request FOR EACH ROW
BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'DELETE','analysis_request',CAST(OLD.request_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER()));
END$$

DROP TRIGGER IF EXISTS trg_audit_analysis_report_insert$$
CREATE TRIGGER trg_audit_analysis_report_insert AFTER INSERT ON analysis_report FOR EACH ROW
BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'INSERT','analysis_report',CAST(NEW.report_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER()));
END$$

DROP TRIGGER IF EXISTS trg_audit_analysis_report_update$$
CREATE TRIGGER trg_audit_analysis_report_update AFTER UPDATE ON analysis_report FOR EACH ROW
BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'UPDATE','analysis_report',CAST(NEW.report_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER()));
END$$

DROP TRIGGER IF EXISTS trg_audit_analysis_report_delete$$
CREATE TRIGGER trg_audit_analysis_report_delete AFTER DELETE ON analysis_report FOR EACH ROW
BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'DELETE','analysis_report',CAST(OLD.report_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER()));
END$$

DROP TRIGGER IF EXISTS trg_audit_permission_insert$$
CREATE TRIGGER trg_audit_permission_insert AFTER INSERT ON permission FOR EACH ROW
BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'INSERT','permission',CAST(NEW.permission_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER()));
END$$

DROP TRIGGER IF EXISTS trg_audit_permission_update$$
CREATE TRIGGER trg_audit_permission_update AFTER UPDATE ON permission FOR EACH ROW
BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'UPDATE','permission',CAST(NEW.permission_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER()));
END$$

DROP TRIGGER IF EXISTS trg_audit_permission_delete$$
CREATE TRIGGER trg_audit_permission_delete AFTER DELETE ON permission FOR EACH ROW
BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'DELETE','permission',CAST(OLD.permission_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER()));
END$$

DROP TRIGGER IF EXISTS trg_audit_role_permission_insert$$
CREATE TRIGGER trg_audit_role_permission_insert AFTER INSERT ON role_permission FOR EACH ROW
BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'INSERT','role_permission',CONCAT(NEW.role_id,':',NEW.permission_id),JSON_OBJECT('session_user',SESSION_USER()));
END$$

DROP TRIGGER IF EXISTS trg_audit_role_permission_update$$
CREATE TRIGGER trg_audit_role_permission_update AFTER UPDATE ON role_permission FOR EACH ROW
BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'UPDATE','role_permission',CONCAT(NEW.role_id,':',NEW.permission_id),JSON_OBJECT('session_user',SESSION_USER()));
END$$

DROP TRIGGER IF EXISTS trg_audit_role_permission_delete$$
CREATE TRIGGER trg_audit_role_permission_delete AFTER DELETE ON role_permission FOR EACH ROW
BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'DELETE','role_permission',CONCAT(OLD.role_id,':',OLD.permission_id),JSON_OBJECT('session_user',SESSION_USER()));
END$$

DROP TRIGGER IF EXISTS trg_audit_log_block_update$$
CREATE TRIGGER trg_audit_log_block_update BEFORE UPDATE ON audit_log FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Audit logs are append-only';
END$$

DROP TRIGGER IF EXISTS trg_audit_log_block_delete$$
CREATE TRIGGER trg_audit_log_block_delete BEFORE DELETE ON audit_log FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Audit logs are append-only';
END$$

DELIMITER ;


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


INSERT INTO crime_case(case_no,case_type,case_time,district_id,address,case_status,file_time,close_time,case_desc,lead_police_id) SELECT 'DEMO-2026-001','诈骗','2026-10-02 08:00:00',d.district_id,'虚构演示地点1','investigating','2026-10-02 10:00:00',NULL,'仅用于课程演示的合成数据',p.police_id FROM district d CROSS JOIN police p JOIN user_account u ON u.user_id=p.user_id WHERE d.district_code='DEMO001' AND u.user_name='officer_demo' AND NOT EXISTS(SELECT 1 FROM crime_case WHERE case_no='DEMO-2026-001');

INSERT INTO person(person_name,birth_date,id_card) SELECT '虚构人员1','1995-01-01','DEMO-PERSON-0001' WHERE NOT EXISTS(SELECT 1 FROM person WHERE id_card='DEMO-PERSON-0001');

INSERT INTO case_person(case_id,person_id,involvement_role) SELECT c.case_id,p.person_id,'suspect' FROM crime_case c CROSS JOIN person p WHERE c.case_no='DEMO-2026-001' AND p.id_card='DEMO-PERSON-0001' AND NOT EXISTS(SELECT 1 FROM case_person cp WHERE cp.case_id=c.case_id AND cp.person_id=p.person_id);

INSERT INTO crime_case(case_no,case_type,case_time,district_id,address,case_status,file_time,close_time,case_desc,lead_police_id) SELECT 'DEMO-2026-002','故意损坏财物','2026-11-03 08:00:00',d.district_id,'虚构演示地点2','closed','2026-11-03 10:00:00','2026-11-04 10:00:00','仅用于课程演示的合成数据',p.police_id FROM district d CROSS JOIN police p JOIN user_account u ON u.user_id=p.user_id WHERE d.district_code='DEMO001' AND u.user_name='officer_demo' AND NOT EXISTS(SELECT 1 FROM crime_case WHERE case_no='DEMO-2026-002');

INSERT INTO person(person_name,birth_date,id_card) SELECT '虚构人员2','1995-01-01','DEMO-PERSON-0002' WHERE NOT EXISTS(SELECT 1 FROM person WHERE id_card='DEMO-PERSON-0002');

INSERT INTO case_person(case_id,person_id,involvement_role) SELECT c.case_id,p.person_id,'suspect' FROM crime_case c CROSS JOIN person p WHERE c.case_no='DEMO-2026-002' AND p.id_card='DEMO-PERSON-0002' AND NOT EXISTS(SELECT 1 FROM case_person cp WHERE cp.case_id=c.case_id AND cp.person_id=p.person_id);

INSERT INTO crime_case(case_no,case_type,case_time,district_id,address,case_status,file_time,close_time,case_desc,lead_police_id) SELECT 'DEMO-2026-003','盗窃','2026-09-04 08:00:00',d.district_id,'虚构演示地点3','filed','2026-09-04 10:00:00',NULL,'仅用于课程演示的合成数据',p.police_id FROM district d CROSS JOIN police p JOIN user_account u ON u.user_id=p.user_id WHERE d.district_code='DEMO001' AND u.user_name='officer_demo' AND NOT EXISTS(SELECT 1 FROM crime_case WHERE case_no='DEMO-2026-003');

INSERT INTO person(person_name,birth_date,id_card) SELECT '虚构人员3','1995-01-01','DEMO-PERSON-0003' WHERE NOT EXISTS(SELECT 1 FROM person WHERE id_card='DEMO-PERSON-0003');

INSERT INTO case_person(case_id,person_id,involvement_role) SELECT c.case_id,p.person_id,'suspect' FROM crime_case c CROSS JOIN person p WHERE c.case_no='DEMO-2026-003' AND p.id_card='DEMO-PERSON-0003' AND NOT EXISTS(SELECT 1 FROM case_person cp WHERE cp.case_id=c.case_id AND cp.person_id=p.person_id);

INSERT INTO crime_case(case_no,case_type,case_time,district_id,address,case_status,file_time,close_time,case_desc,lead_police_id) SELECT 'DEMO-2026-004','诈骗','2026-10-05 08:00:00',d.district_id,'虚构演示地点4','investigating','2026-10-05 10:00:00',NULL,'仅用于课程演示的合成数据',p.police_id FROM district d CROSS JOIN police p JOIN user_account u ON u.user_id=p.user_id WHERE d.district_code='DEMO001' AND u.user_name='officer_demo' AND NOT EXISTS(SELECT 1 FROM crime_case WHERE case_no='DEMO-2026-004');

INSERT INTO person(person_name,birth_date,id_card) SELECT '虚构人员4','1995-01-01','DEMO-PERSON-0004' WHERE NOT EXISTS(SELECT 1 FROM person WHERE id_card='DEMO-PERSON-0004');

INSERT INTO case_person(case_id,person_id,involvement_role) SELECT c.case_id,p.person_id,'suspect' FROM crime_case c CROSS JOIN person p WHERE c.case_no='DEMO-2026-004' AND p.id_card='DEMO-PERSON-0004' AND NOT EXISTS(SELECT 1 FROM case_person cp WHERE cp.case_id=c.case_id AND cp.person_id=p.person_id);

INSERT INTO crime_case(case_no,case_type,case_time,district_id,address,case_status,file_time,close_time,case_desc,lead_police_id) SELECT 'DEMO-2026-005','故意损坏财物','2026-11-06 08:00:00',d.district_id,'虚构演示地点5','closed','2026-11-06 10:00:00','2026-11-07 10:00:00','仅用于课程演示的合成数据',p.police_id FROM district d CROSS JOIN police p JOIN user_account u ON u.user_id=p.user_id WHERE d.district_code='DEMO001' AND u.user_name='officer_demo' AND NOT EXISTS(SELECT 1 FROM crime_case WHERE case_no='DEMO-2026-005');

INSERT INTO person(person_name,birth_date,id_card) SELECT '虚构人员5','1995-01-01','DEMO-PERSON-0005' WHERE NOT EXISTS(SELECT 1 FROM person WHERE id_card='DEMO-PERSON-0005');

INSERT INTO case_person(case_id,person_id,involvement_role) SELECT c.case_id,p.person_id,'suspect' FROM crime_case c CROSS JOIN person p WHERE c.case_no='DEMO-2026-005' AND p.id_card='DEMO-PERSON-0005' AND NOT EXISTS(SELECT 1 FROM case_person cp WHERE cp.case_id=c.case_id AND cp.person_id=p.person_id);

INSERT INTO crime_case(case_no,case_type,case_time,district_id,address,case_status,file_time,close_time,case_desc,lead_police_id) SELECT 'DEMO-2026-006','盗窃','2026-09-07 08:00:00',d.district_id,'虚构演示地点6','filed','2026-09-07 10:00:00',NULL,'仅用于课程演示的合成数据',p.police_id FROM district d CROSS JOIN police p JOIN user_account u ON u.user_id=p.user_id WHERE d.district_code='DEMO001' AND u.user_name='officer_demo' AND NOT EXISTS(SELECT 1 FROM crime_case WHERE case_no='DEMO-2026-006');

INSERT INTO person(person_name,birth_date,id_card) SELECT '虚构人员6','1995-01-01','DEMO-PERSON-0006' WHERE NOT EXISTS(SELECT 1 FROM person WHERE id_card='DEMO-PERSON-0006');

INSERT INTO case_person(case_id,person_id,involvement_role) SELECT c.case_id,p.person_id,'suspect' FROM crime_case c CROSS JOIN person p WHERE c.case_no='DEMO-2026-006' AND p.id_card='DEMO-PERSON-0006' AND NOT EXISTS(SELECT 1 FROM case_person cp WHERE cp.case_id=c.case_id AND cp.person_id=p.person_id);

INSERT INTO crime_case(case_no,case_type,case_time,district_id,address,case_status,file_time,close_time,case_desc,lead_police_id) SELECT 'DEMO-2026-007','诈骗','2026-10-08 08:00:00',d.district_id,'虚构演示地点7','investigating','2026-10-08 10:00:00',NULL,'仅用于课程演示的合成数据',p.police_id FROM district d CROSS JOIN police p JOIN user_account u ON u.user_id=p.user_id WHERE d.district_code='DEMO001' AND u.user_name='officer_demo' AND NOT EXISTS(SELECT 1 FROM crime_case WHERE case_no='DEMO-2026-007');

INSERT INTO person(person_name,birth_date,id_card) SELECT '虚构人员7','1995-01-01','DEMO-PERSON-0007' WHERE NOT EXISTS(SELECT 1 FROM person WHERE id_card='DEMO-PERSON-0007');

INSERT INTO case_person(case_id,person_id,involvement_role) SELECT c.case_id,p.person_id,'suspect' FROM crime_case c CROSS JOIN person p WHERE c.case_no='DEMO-2026-007' AND p.id_card='DEMO-PERSON-0007' AND NOT EXISTS(SELECT 1 FROM case_person cp WHERE cp.case_id=c.case_id AND cp.person_id=p.person_id);

INSERT INTO crime_case(case_no,case_type,case_time,district_id,address,case_status,file_time,close_time,case_desc,lead_police_id) SELECT 'DEMO-2026-008','故意损坏财物','2026-11-09 08:00:00',d.district_id,'虚构演示地点8','closed','2026-11-09 10:00:00','2026-11-10 10:00:00','仅用于课程演示的合成数据',p.police_id FROM district d CROSS JOIN police p JOIN user_account u ON u.user_id=p.user_id WHERE d.district_code='DEMO001' AND u.user_name='officer_demo' AND NOT EXISTS(SELECT 1 FROM crime_case WHERE case_no='DEMO-2026-008');

INSERT INTO person(person_name,birth_date,id_card) SELECT '虚构人员8','1995-01-01','DEMO-PERSON-0008' WHERE NOT EXISTS(SELECT 1 FROM person WHERE id_card='DEMO-PERSON-0008');

INSERT INTO case_person(case_id,person_id,involvement_role) SELECT c.case_id,p.person_id,'suspect' FROM crime_case c CROSS JOIN person p WHERE c.case_no='DEMO-2026-008' AND p.id_card='DEMO-PERSON-0008' AND NOT EXISTS(SELECT 1 FROM case_person cp WHERE cp.case_id=c.case_id AND cp.person_id=p.person_id);

INSERT INTO crime_case(case_no,case_type,case_time,district_id,address,case_status,file_time,close_time,case_desc,lead_police_id) SELECT 'DEMO-2026-009','盗窃','2026-09-10 08:00:00',d.district_id,'虚构演示地点9','filed','2026-09-10 10:00:00',NULL,'仅用于课程演示的合成数据',p.police_id FROM district d CROSS JOIN police p JOIN user_account u ON u.user_id=p.user_id WHERE d.district_code='DEMO001' AND u.user_name='officer_demo' AND NOT EXISTS(SELECT 1 FROM crime_case WHERE case_no='DEMO-2026-009');

INSERT INTO person(person_name,birth_date,id_card) SELECT '虚构人员9','1995-01-01','DEMO-PERSON-0009' WHERE NOT EXISTS(SELECT 1 FROM person WHERE id_card='DEMO-PERSON-0009');

INSERT INTO case_person(case_id,person_id,involvement_role) SELECT c.case_id,p.person_id,'suspect' FROM crime_case c CROSS JOIN person p WHERE c.case_no='DEMO-2026-009' AND p.id_card='DEMO-PERSON-0009' AND NOT EXISTS(SELECT 1 FROM case_person cp WHERE cp.case_id=c.case_id AND cp.person_id=p.person_id);

INSERT INTO crime_case(case_no,case_type,case_time,district_id,address,case_status,file_time,close_time,case_desc,lead_police_id) SELECT 'DEMO-2026-010','诈骗','2026-10-11 08:00:00',d.district_id,'虚构演示地点10','investigating','2026-10-11 10:00:00',NULL,'仅用于课程演示的合成数据',p.police_id FROM district d CROSS JOIN police p JOIN user_account u ON u.user_id=p.user_id WHERE d.district_code='DEMO001' AND u.user_name='officer_demo' AND NOT EXISTS(SELECT 1 FROM crime_case WHERE case_no='DEMO-2026-010');

INSERT INTO person(person_name,birth_date,id_card) SELECT '虚构人员10','1995-01-01','DEMO-PERSON-0010' WHERE NOT EXISTS(SELECT 1 FROM person WHERE id_card='DEMO-PERSON-0010');

INSERT INTO case_person(case_id,person_id,involvement_role) SELECT c.case_id,p.person_id,'suspect' FROM crime_case c CROSS JOIN person p WHERE c.case_no='DEMO-2026-010' AND p.id_card='DEMO-PERSON-0010' AND NOT EXISTS(SELECT 1 FROM case_person cp WHERE cp.case_id=c.case_id AND cp.person_id=p.person_id);

INSERT INTO crime_case(case_no,case_type,case_time,district_id,address,case_status,file_time,close_time,case_desc,lead_police_id) SELECT 'DEMO-2026-011','故意损坏财物','2026-11-12 08:00:00',d.district_id,'虚构演示地点11','closed','2026-11-12 10:00:00','2026-11-13 10:00:00','仅用于课程演示的合成数据',p.police_id FROM district d CROSS JOIN police p JOIN user_account u ON u.user_id=p.user_id WHERE d.district_code='DEMO001' AND u.user_name='officer_demo' AND NOT EXISTS(SELECT 1 FROM crime_case WHERE case_no='DEMO-2026-011');

INSERT INTO person(person_name,birth_date,id_card) SELECT '虚构人员11','1995-01-01','DEMO-PERSON-0011' WHERE NOT EXISTS(SELECT 1 FROM person WHERE id_card='DEMO-PERSON-0011');

INSERT INTO case_person(case_id,person_id,involvement_role) SELECT c.case_id,p.person_id,'suspect' FROM crime_case c CROSS JOIN person p WHERE c.case_no='DEMO-2026-011' AND p.id_card='DEMO-PERSON-0011' AND NOT EXISTS(SELECT 1 FROM case_person cp WHERE cp.case_id=c.case_id AND cp.person_id=p.person_id);

INSERT INTO crime_case(case_no,case_type,case_time,district_id,address,case_status,file_time,close_time,case_desc,lead_police_id) SELECT 'DEMO-2026-012','盗窃','2026-09-01 08:00:00',d.district_id,'虚构演示地点12','filed','2026-09-01 10:00:00',NULL,'仅用于课程演示的合成数据',p.police_id FROM district d CROSS JOIN police p JOIN user_account u ON u.user_id=p.user_id WHERE d.district_code='DEMO001' AND u.user_name='officer_demo' AND NOT EXISTS(SELECT 1 FROM crime_case WHERE case_no='DEMO-2026-012');

INSERT INTO person(person_name,birth_date,id_card) SELECT '虚构人员12','1995-01-01','DEMO-PERSON-0012' WHERE NOT EXISTS(SELECT 1 FROM person WHERE id_card='DEMO-PERSON-0012');

INSERT INTO case_person(case_id,person_id,involvement_role) SELECT c.case_id,p.person_id,'suspect' FROM crime_case c CROSS JOIN person p WHERE c.case_no='DEMO-2026-012' AND p.id_card='DEMO-PERSON-0012' AND NOT EXISTS(SELECT 1 FROM case_person cp WHERE cp.case_id=c.case_id AND cp.person_id=p.person_id);

INSERT INTO crime_case(case_no,case_type,case_time,district_id,address,case_status,file_time,close_time,case_desc,lead_police_id) SELECT 'DEMO-2026-013','诈骗','2026-10-02 08:00:00',d.district_id,'虚构演示地点13','investigating','2026-10-02 10:00:00',NULL,'仅用于课程演示的合成数据',p.police_id FROM district d CROSS JOIN police p JOIN user_account u ON u.user_id=p.user_id WHERE d.district_code='DEMO001' AND u.user_name='manager_demo' AND NOT EXISTS(SELECT 1 FROM crime_case WHERE case_no='DEMO-2026-013');

INSERT INTO person(person_name,birth_date,id_card) SELECT '虚构人员13','1995-01-01','DEMO-PERSON-0013' WHERE NOT EXISTS(SELECT 1 FROM person WHERE id_card='DEMO-PERSON-0013');

INSERT INTO case_person(case_id,person_id,involvement_role) SELECT c.case_id,p.person_id,'suspect' FROM crime_case c CROSS JOIN person p WHERE c.case_no='DEMO-2026-013' AND p.id_card='DEMO-PERSON-0013' AND NOT EXISTS(SELECT 1 FROM case_person cp WHERE cp.case_id=c.case_id AND cp.person_id=p.person_id);

INSERT INTO crime_case(case_no,case_type,case_time,district_id,address,case_status,file_time,close_time,case_desc,lead_police_id) SELECT 'DEMO-2026-014','故意损坏财物','2026-11-03 08:00:00',d.district_id,'虚构演示地点14','closed','2026-11-03 10:00:00','2026-11-04 10:00:00','仅用于课程演示的合成数据',p.police_id FROM district d CROSS JOIN police p JOIN user_account u ON u.user_id=p.user_id WHERE d.district_code='DEMO001' AND u.user_name='manager_demo' AND NOT EXISTS(SELECT 1 FROM crime_case WHERE case_no='DEMO-2026-014');

INSERT INTO person(person_name,birth_date,id_card) SELECT '虚构人员14','1995-01-01','DEMO-PERSON-0014' WHERE NOT EXISTS(SELECT 1 FROM person WHERE id_card='DEMO-PERSON-0014');

INSERT INTO case_person(case_id,person_id,involvement_role) SELECT c.case_id,p.person_id,'suspect' FROM crime_case c CROSS JOIN person p WHERE c.case_no='DEMO-2026-014' AND p.id_card='DEMO-PERSON-0014' AND NOT EXISTS(SELECT 1 FROM case_person cp WHERE cp.case_id=c.case_id AND cp.person_id=p.person_id);

INSERT INTO crime_case(case_no,case_type,case_time,district_id,address,case_status,file_time,close_time,case_desc,lead_police_id) SELECT 'DEMO-2026-015','盗窃','2026-09-04 08:00:00',d.district_id,'虚构演示地点15','filed','2026-09-04 10:00:00',NULL,'仅用于课程演示的合成数据',p.police_id FROM district d CROSS JOIN police p JOIN user_account u ON u.user_id=p.user_id WHERE d.district_code='DEMO001' AND u.user_name='manager_demo' AND NOT EXISTS(SELECT 1 FROM crime_case WHERE case_no='DEMO-2026-015');

INSERT INTO person(person_name,birth_date,id_card) SELECT '虚构人员15','1995-01-01','DEMO-PERSON-0015' WHERE NOT EXISTS(SELECT 1 FROM person WHERE id_card='DEMO-PERSON-0015');

INSERT INTO case_person(case_id,person_id,involvement_role) SELECT c.case_id,p.person_id,'suspect' FROM crime_case c CROSS JOIN person p WHERE c.case_no='DEMO-2026-015' AND p.id_card='DEMO-PERSON-0015' AND NOT EXISTS(SELECT 1 FROM case_person cp WHERE cp.case_id=c.case_id AND cp.person_id=p.person_id);

INSERT INTO crime_case(case_no,case_type,case_time,district_id,address,case_status,file_time,close_time,case_desc,lead_police_id) SELECT 'DEMO-2026-016','诈骗','2026-10-05 08:00:00',d.district_id,'虚构演示地点16','investigating','2026-10-05 10:00:00',NULL,'仅用于课程演示的合成数据',p.police_id FROM district d CROSS JOIN police p JOIN user_account u ON u.user_id=p.user_id WHERE d.district_code='DEMO001' AND u.user_name='manager_demo' AND NOT EXISTS(SELECT 1 FROM crime_case WHERE case_no='DEMO-2026-016');

INSERT INTO person(person_name,birth_date,id_card) SELECT '虚构人员16','1995-01-01','DEMO-PERSON-0016' WHERE NOT EXISTS(SELECT 1 FROM person WHERE id_card='DEMO-PERSON-0016');

INSERT INTO case_person(case_id,person_id,involvement_role) SELECT c.case_id,p.person_id,'suspect' FROM crime_case c CROSS JOIN person p WHERE c.case_no='DEMO-2026-016' AND p.id_card='DEMO-PERSON-0016' AND NOT EXISTS(SELECT 1 FROM case_person cp WHERE cp.case_id=c.case_id AND cp.person_id=p.person_id);

INSERT INTO crime_case(case_no,case_type,case_time,district_id,address,case_status,file_time,close_time,case_desc,lead_police_id) SELECT 'DEMO-2026-017','故意损坏财物','2026-11-06 08:00:00',d.district_id,'虚构演示地点17','closed','2026-11-06 10:00:00','2026-11-07 10:00:00','仅用于课程演示的合成数据',p.police_id FROM district d CROSS JOIN police p JOIN user_account u ON u.user_id=p.user_id WHERE d.district_code='DEMO002' AND u.user_name='officer_second_demo' AND NOT EXISTS(SELECT 1 FROM crime_case WHERE case_no='DEMO-2026-017');

INSERT INTO person(person_name,birth_date,id_card) SELECT '虚构人员17','1995-01-01','DEMO-PERSON-0017' WHERE NOT EXISTS(SELECT 1 FROM person WHERE id_card='DEMO-PERSON-0017');

INSERT INTO case_person(case_id,person_id,involvement_role) SELECT c.case_id,p.person_id,'suspect' FROM crime_case c CROSS JOIN person p WHERE c.case_no='DEMO-2026-017' AND p.id_card='DEMO-PERSON-0017' AND NOT EXISTS(SELECT 1 FROM case_person cp WHERE cp.case_id=c.case_id AND cp.person_id=p.person_id);

INSERT INTO crime_case(case_no,case_type,case_time,district_id,address,case_status,file_time,close_time,case_desc,lead_police_id) SELECT 'DEMO-2026-018','盗窃','2026-09-07 08:00:00',d.district_id,'虚构演示地点18','filed','2026-09-07 10:00:00',NULL,'仅用于课程演示的合成数据',p.police_id FROM district d CROSS JOIN police p JOIN user_account u ON u.user_id=p.user_id WHERE d.district_code='DEMO002' AND u.user_name='officer_second_demo' AND NOT EXISTS(SELECT 1 FROM crime_case WHERE case_no='DEMO-2026-018');

INSERT INTO person(person_name,birth_date,id_card) SELECT '虚构人员18','1995-01-01','DEMO-PERSON-0018' WHERE NOT EXISTS(SELECT 1 FROM person WHERE id_card='DEMO-PERSON-0018');

INSERT INTO case_person(case_id,person_id,involvement_role) SELECT c.case_id,p.person_id,'suspect' FROM crime_case c CROSS JOIN person p WHERE c.case_no='DEMO-2026-018' AND p.id_card='DEMO-PERSON-0018' AND NOT EXISTS(SELECT 1 FROM case_person cp WHERE cp.case_id=c.case_id AND cp.person_id=p.person_id);

INSERT INTO crime_case(case_no,case_type,case_time,district_id,address,case_status,file_time,close_time,case_desc,lead_police_id) SELECT 'DEMO-2026-019','诈骗','2026-10-08 08:00:00',d.district_id,'虚构演示地点19','investigating','2026-10-08 10:00:00',NULL,'仅用于课程演示的合成数据',p.police_id FROM district d CROSS JOIN police p JOIN user_account u ON u.user_id=p.user_id WHERE d.district_code='DEMO002' AND u.user_name='officer_second_demo' AND NOT EXISTS(SELECT 1 FROM crime_case WHERE case_no='DEMO-2026-019');

INSERT INTO person(person_name,birth_date,id_card) SELECT '虚构人员19','1995-01-01','DEMO-PERSON-0019' WHERE NOT EXISTS(SELECT 1 FROM person WHERE id_card='DEMO-PERSON-0019');

INSERT INTO case_person(case_id,person_id,involvement_role) SELECT c.case_id,p.person_id,'suspect' FROM crime_case c CROSS JOIN person p WHERE c.case_no='DEMO-2026-019' AND p.id_card='DEMO-PERSON-0019' AND NOT EXISTS(SELECT 1 FROM case_person cp WHERE cp.case_id=c.case_id AND cp.person_id=p.person_id);

INSERT INTO crime_case(case_no,case_type,case_time,district_id,address,case_status,file_time,close_time,case_desc,lead_police_id) SELECT 'DEMO-2026-020','故意损坏财物','2026-11-09 08:00:00',d.district_id,'虚构演示地点20','closed','2026-11-09 10:00:00','2026-11-10 10:00:00','仅用于课程演示的合成数据',p.police_id FROM district d CROSS JOIN police p JOIN user_account u ON u.user_id=p.user_id WHERE d.district_code='DEMO002' AND u.user_name='officer_second_demo' AND NOT EXISTS(SELECT 1 FROM crime_case WHERE case_no='DEMO-2026-020');

INSERT INTO person(person_name,birth_date,id_card) SELECT '虚构人员20','1995-01-01','DEMO-PERSON-0020' WHERE NOT EXISTS(SELECT 1 FROM person WHERE id_card='DEMO-PERSON-0020');

INSERT INTO case_person(case_id,person_id,involvement_role) SELECT c.case_id,p.person_id,'suspect' FROM crime_case c CROSS JOIN person p WHERE c.case_no='DEMO-2026-020' AND p.id_card='DEMO-PERSON-0020' AND NOT EXISTS(SELECT 1 FROM case_person cp WHERE cp.case_id=c.case_id AND cp.person_id=p.person_id);

INSERT INTO crime_case(case_no,case_type,case_time,district_id,address,case_status,file_time,close_time,case_desc,lead_police_id) SELECT 'DEMO-2026-021','盗窃','2026-09-10 08:00:00',d.district_id,'虚构演示地点21','filed','2026-09-10 10:00:00',NULL,'仅用于课程演示的合成数据',p.police_id FROM district d CROSS JOIN police p JOIN user_account u ON u.user_id=p.user_id WHERE d.district_code='DEMO002' AND u.user_name='officer_second_demo' AND NOT EXISTS(SELECT 1 FROM crime_case WHERE case_no='DEMO-2026-021');

INSERT INTO person(person_name,birth_date,id_card) SELECT '虚构人员21','1995-01-01','DEMO-PERSON-0021' WHERE NOT EXISTS(SELECT 1 FROM person WHERE id_card='DEMO-PERSON-0021');

INSERT INTO case_person(case_id,person_id,involvement_role) SELECT c.case_id,p.person_id,'suspect' FROM crime_case c CROSS JOIN person p WHERE c.case_no='DEMO-2026-021' AND p.id_card='DEMO-PERSON-0021' AND NOT EXISTS(SELECT 1 FROM case_person cp WHERE cp.case_id=c.case_id AND cp.person_id=p.person_id);

INSERT INTO crime_case(case_no,case_type,case_time,district_id,address,case_status,file_time,close_time,case_desc,lead_police_id) SELECT 'DEMO-2026-022','诈骗','2026-10-11 08:00:00',d.district_id,'虚构演示地点22','investigating','2026-10-11 10:00:00',NULL,'仅用于课程演示的合成数据',p.police_id FROM district d CROSS JOIN police p JOIN user_account u ON u.user_id=p.user_id WHERE d.district_code='DEMO002' AND u.user_name='officer_second_demo' AND NOT EXISTS(SELECT 1 FROM crime_case WHERE case_no='DEMO-2026-022');

INSERT INTO person(person_name,birth_date,id_card) SELECT '虚构人员22','1995-01-01','DEMO-PERSON-0022' WHERE NOT EXISTS(SELECT 1 FROM person WHERE id_card='DEMO-PERSON-0022');

INSERT INTO case_person(case_id,person_id,involvement_role) SELECT c.case_id,p.person_id,'suspect' FROM crime_case c CROSS JOIN person p WHERE c.case_no='DEMO-2026-022' AND p.id_card='DEMO-PERSON-0022' AND NOT EXISTS(SELECT 1 FROM case_person cp WHERE cp.case_id=c.case_id AND cp.person_id=p.person_id);

INSERT INTO crime_case(case_no,case_type,case_time,district_id,address,case_status,file_time,close_time,case_desc,lead_police_id) SELECT 'DEMO-2026-023','故意损坏财物','2026-11-12 08:00:00',d.district_id,'虚构演示地点23','closed','2026-11-12 10:00:00','2026-11-13 10:00:00','仅用于课程演示的合成数据',p.police_id FROM district d CROSS JOIN police p JOIN user_account u ON u.user_id=p.user_id WHERE d.district_code='DEMO002' AND u.user_name='officer_second_demo' AND NOT EXISTS(SELECT 1 FROM crime_case WHERE case_no='DEMO-2026-023');

INSERT INTO person(person_name,birth_date,id_card) SELECT '虚构人员23','1995-01-01','DEMO-PERSON-0023' WHERE NOT EXISTS(SELECT 1 FROM person WHERE id_card='DEMO-PERSON-0023');

INSERT INTO case_person(case_id,person_id,involvement_role) SELECT c.case_id,p.person_id,'suspect' FROM crime_case c CROSS JOIN person p WHERE c.case_no='DEMO-2026-023' AND p.id_card='DEMO-PERSON-0023' AND NOT EXISTS(SELECT 1 FROM case_person cp WHERE cp.case_id=c.case_id AND cp.person_id=p.person_id);

INSERT INTO crime_case(case_no,case_type,case_time,district_id,address,case_status,file_time,close_time,case_desc,lead_police_id) SELECT 'DEMO-2026-024','盗窃','2026-09-01 08:00:00',d.district_id,'虚构演示地点24','filed','2026-09-01 10:00:00',NULL,'仅用于课程演示的合成数据',p.police_id FROM district d CROSS JOIN police p JOIN user_account u ON u.user_id=p.user_id WHERE d.district_code='DEMO002' AND u.user_name='officer_second_demo' AND NOT EXISTS(SELECT 1 FROM crime_case WHERE case_no='DEMO-2026-024');

INSERT INTO person(person_name,birth_date,id_card) SELECT '虚构人员24','1995-01-01','DEMO-PERSON-0024' WHERE NOT EXISTS(SELECT 1 FROM person WHERE id_card='DEMO-PERSON-0024');

INSERT INTO case_person(case_id,person_id,involvement_role) SELECT c.case_id,p.person_id,'suspect' FROM crime_case c CROSS JOIN person p WHERE c.case_no='DEMO-2026-024' AND p.id_card='DEMO-PERSON-0024' AND NOT EXISTS(SELECT 1 FROM case_person cp WHERE cp.case_id=c.case_id AND cp.person_id=p.person_id);


INSERT INTO analysis_request(user_id,start_time,end_time,district_id,case_type)
SELECT u.user_id,'2026-09-01','2026-12-01',NULL,NULL
FROM user_account u WHERE u.user_name='root'
AND NOT EXISTS(SELECT 1 FROM analysis_request r WHERE r.user_id=u.user_id AND r.start_time='2026-09-01' AND r.end_time='2026-12-01' AND r.case_type IS NULL);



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
