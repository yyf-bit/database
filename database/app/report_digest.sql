USE crime_management;
CREATE TABLE IF NOT EXISTS report_removal (
 request_id INT UNSIGNED PRIMARY KEY REFERENCES analysis_request(request_id),
 actor_id INT UNSIGNED NOT NULL, removed_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE OR REPLACE SQL SECURITY DEFINER VIEW v_my_reports AS
 SELECT r.* FROM v_analysis_reports r LEFT JOIN report_removal x USING(request_id)
 WHERE x.request_id IS NULL;
DELIMITER //
DROP PROCEDURE IF EXISTS sp_remove_my_report//
CREATE PROCEDURE sp_remove_my_report(IN rid INT UNSIGNED)
BEGIN
 INSERT INTO report_removal(request_id,actor_id)
 SELECT request_id,user_id FROM analysis_request
 WHERE request_id=rid AND user_id=fn_actor_user_id() AND fn_has_permission('analysis.run')
 AND request_status IN ('completed','failed','pending');
 IF ROW_COUNT()<>1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Report unavailable'; END IF;
END//
DROP PROCEDURE IF EXISTS sp_case_digest//
CREATE PROCEDURE sp_case_digest(IN rid INT UNSIGNED)
BEGIN
 DECLARE dt1,dt2 DATETIME;
 DECLARE area_id INT UNSIGNED;
 DECLARE kind VARCHAR(30);
 DECLARE n,closed_n BIGINT;
 DECLARE words,peak,hot JSON;
 DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN
   ROLLBACK;
   DROP TEMPORARY TABLE IF EXISTS digest_groups;
   RESIGNAL;
 END;
 START TRANSACTION;
 SELECT start_time,end_time,district_id,case_type INTO dt1,dt2,area_id,kind
 FROM analysis_request WHERE request_id=rid AND user_id=fn_actor_user_id()
 AND fn_has_permission('analysis.run') AND request_status IN ('pending','failed') FOR UPDATE;
 IF dt1 IS NULL OR EXISTS(SELECT 1 FROM report_removal WHERE request_id=rid)
 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Report unavailable'; END IF;
 UPDATE analysis_request SET request_status='processing' WHERE request_id=rid;
 CREATE TEMPORARY TABLE digest_groups ENGINE=InnoDB AS
 SELECT case_type label,EXTRACT(YEAR_MONTH FROM case_time) ym,district_id,COUNT(*) amount,SUM(case_status='closed') done
 FROM v_region_cases WHERE case_time>=dt1 AND case_time<dt2
 AND (area_id IS NULL OR district_id=area_id) AND (kind IS NULL OR case_type=kind)
 GROUP BY case_type,ym,district_id;
 SELECT COALESCE(SUM(amount),0),COALESCE(SUM(done),0) INTO n,closed_n FROM digest_groups;
 SELECT JSON_ARRAYAGG(JSON_OBJECT('label',label,'n',amount)) INTO words
 FROM (SELECT label,SUM(amount) amount FROM digest_groups GROUP BY label ORDER BY 2 DESC,1 LIMIT 24) t;
 SELECT JSON_OBJECT('label',ym,'n',SUM(amount)) INTO peak FROM digest_groups GROUP BY ym ORDER BY SUM(amount) DESC,ym LIMIT 1;
 SELECT JSON_OBJECT('label',d.district_name,'n',t.amount) INTO hot FROM
 (SELECT district_id,SUM(amount) amount FROM digest_groups GROUP BY district_id ORDER BY 2 DESC,1 LIMIT 1) t JOIN district d USING(district_id);
 DROP TEMPORARY TABLE digest_groups;
 INSERT INTO analysis_report(request_id,report_title,content)
 VALUES(rid,CONCAT('案件分析报告 #',rid),JSON_OBJECT('total_cases',n,'closed_cases',closed_n,
 'open_cases',n-closed_n,'closed_rate',IF(n=0,0,closed_n/n),'words',words,'peak',peak,'hot',hot));
 UPDATE analysis_request SET request_status='completed' WHERE request_id=rid;
 COMMIT;
END//
DELIMITER ;
GRANT EXECUTE ON PROCEDURE crime_management.sp_case_digest TO 'crime_manager'@'%','crime_officer'@'%';
GRANT EXECUTE ON PROCEDURE crime_management.sp_remove_my_report TO 'crime_manager'@'%','crime_officer'@'%';
GRANT SELECT ON crime_management.v_my_reports TO 'crime_manager'@'%','crime_officer'@'%';
