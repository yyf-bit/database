-- MySQL dump 10.13  Distrib 8.0.46, for Win64 (x86_64)
--
-- Host: 127.0.0.1    Database: crime_management
-- ------------------------------------------------------
-- Server version	8.0.46

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Current Database: `crime_management`
--

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `crime_management` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;

USE `crime_management`;

--
-- Table structure for table `analysis_report`
--

DROP TABLE IF EXISTS `analysis_report`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `analysis_report` (
  `report_id` int unsigned NOT NULL AUTO_INCREMENT,
  `request_id` int unsigned NOT NULL,
  `report_title` varchar(100) NOT NULL,
  `content` text NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`report_id`),
  UNIQUE KEY `request_id` (`request_id`),
  CONSTRAINT `fk_report_request` FOREIGN KEY (`request_id`) REFERENCES `analysis_request` (`request_id`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `analysis_report`
--

LOCK TABLES `analysis_report` WRITE;
/*!40000 ALTER TABLE `analysis_report` DISABLE KEYS */;
INSERT INTO `analysis_report` VALUES (4,3,'案件统计报告-3','{\"case_type\": null, \"open_cases\": 16, \"start_time\": \"2026-09-01 00:00:00.000000\", \"closed_rate\": 0.3333, \"district_id\": null, \"total_cases\": 24, \"closed_cases\": 8, \"scope_user_id\": 4, \"end_time_exclusive\": \"2026-12-01 00:00:00.000000\"}','2026-11-15 11:21:14'),(5,4,'案件统计报告-4','{\"case_type\": null, \"open_cases\": 11, \"start_time\": \"2026-09-01 00:00:00.000000\", \"closed_rate\": 0.3125, \"district_id\": 1, \"total_cases\": 16, \"closed_cases\": 5, \"scope_user_id\": 6, \"end_time_exclusive\": \"2026-12-01 00:00:00.000000\"}','2026-11-15 11:25:55'),(6,5,'案件统计报告-5','{\"case_type\": null, \"open_cases\": 11, \"start_time\": \"2026-09-01 00:00:00.000000\", \"closed_rate\": 0.3125, \"district_id\": 1, \"total_cases\": 16, \"closed_cases\": 5, \"scope_user_id\": 6, \"end_time_exclusive\": \"2026-12-01 00:00:00.000000\"}','2026-11-15 15:41:23'),(7,6,'案件统计报告-6','{\"case_type\": \"盗窃\", \"open_cases\": 4, \"start_time\": \"2026-09-01 00:00:00.000000\", \"closed_rate\": 0.0000, \"district_id\": 1, \"total_cases\": 4, \"closed_cases\": 0, \"scope_user_id\": 1, \"end_time_exclusive\": \"2026-12-01 00:00:00.000000\"}','2026-11-15 16:12:53'),(8,7,'案件统计报告-7','{\"case_type\": \"盗窃\", \"open_cases\": 5, \"start_time\": \"2026-09-01 00:00:00.000000\", \"closed_rate\": 0.0000, \"district_id\": 1, \"total_cases\": 5, \"closed_cases\": 0, \"scope_user_id\": 6, \"end_time_exclusive\": \"2026-12-01 00:00:00.000000\"}','2026-11-15 16:22:00'),(9,8,'案件统计报告-8','{\"case_type\": null, \"open_cases\": 11, \"start_time\": \"2026-09-01 00:00:00.000000\", \"closed_rate\": 0.3125, \"district_id\": 1, \"total_cases\": 16, \"closed_cases\": 5, \"scope_user_id\": 6, \"end_time_exclusive\": \"2026-12-01 00:00:00.000000\"}','2026-11-15 16:29:49');
/*!40000 ALTER TABLE `analysis_report` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_report_validate_insert` BEFORE INSERT ON `analysis_report` FOR EACH ROW BEGIN
    IF NOT EXISTS(SELECT 1 FROM analysis_request WHERE request_id=NEW.request_id AND request_status='processing') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Report requires a processing request'; END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_audit_analysis_report_insert` AFTER INSERT ON `analysis_report` FOR EACH ROW BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'INSERT','analysis_report',CAST(NEW.report_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER()));
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_report_block_update` BEFORE UPDATE ON `analysis_report` FOR EACH ROW BEGIN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Generated reports are immutable';
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_audit_analysis_report_update` AFTER UPDATE ON `analysis_report` FOR EACH ROW BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'UPDATE','analysis_report',CAST(NEW.report_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER()));
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_report_block_delete` BEFORE DELETE ON `analysis_report` FOR EACH ROW BEGIN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Generated reports are immutable';
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_audit_analysis_report_delete` AFTER DELETE ON `analysis_report` FOR EACH ROW BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'DELETE','analysis_report',CAST(OLD.report_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER()));
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `analysis_request`
--

DROP TABLE IF EXISTS `analysis_request`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `analysis_request` (
  `request_id` int unsigned NOT NULL AUTO_INCREMENT,
  `user_id` int unsigned NOT NULL,
  `start_time` datetime NOT NULL,
  `end_time` datetime NOT NULL,
  `district_id` int unsigned DEFAULT NULL,
  `case_type` varchar(30) DEFAULT NULL,
  `requested_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `request_status` varchar(20) NOT NULL DEFAULT 'pending',
  PRIMARY KEY (`request_id`),
  KEY `fk_request_district` (`district_id`),
  KEY `idx_request_user_time` (`user_id`,`requested_at`),
  CONSTRAINT `fk_request_district` FOREIGN KEY (`district_id`) REFERENCES `district` (`district_id`),
  CONSTRAINT `fk_request_user` FOREIGN KEY (`user_id`) REFERENCES `user_account` (`user_id`),
  CONSTRAINT `chk_request_status` CHECK ((`request_status` in (_utf8mb4'pending',_utf8mb4'processing',_utf8mb4'completed',_utf8mb4'failed'))),
  CONSTRAINT `chk_request_time` CHECK ((`end_time` > `start_time`))
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `analysis_request`
--

LOCK TABLES `analysis_request` WRITE;
/*!40000 ALTER TABLE `analysis_request` DISABLE KEYS */;
INSERT INTO `analysis_request` VALUES (3,4,'2026-09-01 00:00:00','2026-12-01 00:00:00',NULL,NULL,'2026-11-15 11:21:14','completed'),(4,6,'2026-09-01 00:00:00','2026-12-01 00:00:00',1,NULL,'2026-11-15 11:25:55','completed'),(5,6,'2026-09-01 00:00:00','2026-12-01 00:00:00',1,NULL,'2026-11-15 15:41:23','completed'),(6,1,'2026-09-01 00:00:00','2026-12-01 00:00:00',1,'盗窃','2026-11-15 16:12:53','completed'),(7,6,'2026-09-01 00:00:00','2026-12-01 00:00:00',1,'盗窃','2026-11-15 16:22:00','completed'),(8,6,'2026-09-01 00:00:00','2026-12-01 00:00:00',1,NULL,'2026-11-15 16:29:49','completed');
/*!40000 ALTER TABLE `analysis_request` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_request_validate_insert` BEFORE INSERT ON `analysis_request` FOR EACH ROW BEGIN
    
    IF NEW.request_status='completed' AND NOT EXISTS(SELECT 1 FROM analysis_report WHERE request_id=NEW.request_id) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Completed request requires a report'; END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_audit_analysis_request_insert` AFTER INSERT ON `analysis_request` FOR EACH ROW BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'INSERT','analysis_request',CAST(NEW.request_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER()));
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_request_validate_update` BEFORE UPDATE ON `analysis_request` FOR EACH ROW BEGIN
    IF OLD.request_status='completed' AND NEW.request_status<>'completed' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Completed request is immutable'; END IF;
    IF NEW.request_status='completed' AND NOT EXISTS(SELECT 1 FROM analysis_report WHERE request_id=NEW.request_id) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Completed request requires a report'; END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_audit_analysis_request_update` AFTER UPDATE ON `analysis_request` FOR EACH ROW BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'UPDATE','analysis_request',CAST(NEW.request_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER()));
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_audit_analysis_request_delete` AFTER DELETE ON `analysis_request` FOR EACH ROW BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'DELETE','analysis_request',CAST(OLD.request_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER()));
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `audit_log`
--

DROP TABLE IF EXISTS `audit_log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `audit_log` (
  `log_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `user_id` int unsigned NOT NULL,
  `operation_type` varchar(30) NOT NULL,
  `target_table` varchar(64) NOT NULL,
  `target_id` varchar(100) DEFAULT NULL,
  `operation_desc` text,
  `operated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`log_id`),
  KEY `idx_log_user_time` (`user_id`,`operated_at`),
  KEY `idx_log_time` (`operated_at`),
  CONSTRAINT `fk_audit_log_user` FOREIGN KEY (`user_id`) REFERENCES `user_account` (`user_id`)
) ENGINE=InnoDB AUTO_INCREMENT=5137 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `audit_log`
--

LOCK TABLES `audit_log` WRITE;
/*!40000 ALTER TABLE `audit_log` DISABLE KEYS */;
INSERT INTO `audit_log` VALUES (2,4,'INSERT','crime_case','2','{\"status\": \"investigating\", \"session_user\": \"root@localhost\", \"lead_police_id\": 2}','2026-11-15 11:21:13'),(3,4,'INSERT','person','2','{\"session_user\": \"root@localhost\"}','2026-11-15 11:21:13'),(4,4,'INSERT','case_person','2:2','{\"session_user\": \"root@localhost\"}','2026-11-15 11:21:13'),(5,4,'INSERT','crime_case','3','{\"status\": \"closed\", \"session_user\": \"root@localhost\", \"lead_police_id\": 2}','2026-11-15 11:21:13'),(6,4,'INSERT','person','3','{\"session_user\": \"root@localhost\"}','2026-11-15 11:21:13'),(7,4,'INSERT','case_person','3:3','{\"session_user\": \"root@localhost\"}','2026-11-15 11:21:13'),(8,4,'INSERT','crime_case','4','{\"status\": \"filed\", \"session_user\": \"root@localhost\", \"lead_police_id\": 2}','2026-11-15 11:21:13'),(9,4,'INSERT','person','4','{\"session_user\": \"root@localhost\"}','2026-11-15 11:21:13'),(10,4,'INSERT','case_person','4:4','{\"session_user\": \"root@localhost\"}','2026-11-15 11:21:13'),(11,4,'INSERT','crime_case','5','{\"status\": \"investigating\", \"session_user\": \"root@localhost\", \"lead_police_id\": 2}','2026-11-15 11:21:13'),(12,4,'INSERT','person','5','{\"session_user\": \"root@localhost\"}','2026-11-15 11:21:13'),(13,4,'INSERT','case_person','5:5','{\"session_user\": \"root@localhost\"}','2026-11-15 11:21:13'),(14,4,'INSERT','crime_case','6','{\"status\": \"closed\", \"session_user\": \"root@localhost\", \"lead_police_id\": 2}','2026-11-15 11:21:13'),(15,4,'INSERT','person','6','{\"session_user\": \"root@localhost\"}','2026-11-15 11:21:13'),(16,4,'INSERT','case_person','6:6','{\"session_user\": \"root@localhost\"}','2026-11-15 11:21:13'),(17,4,'INSERT','crime_case','7','{\"status\": \"filed\", \"session_user\": \"root@localhost\", \"lead_police_id\": 2}','2026-11-15 11:21:13'),(18,4,'INSERT','person','7','{\"session_user\": \"root@localhost\"}','2026-11-15 11:21:13'),(19,4,'INSERT','case_person','7:7','{\"session_user\": \"root@localhost\"}','2026-11-15 11:21:13'),(20,4,'INSERT','crime_case','8','{\"status\": \"investigating\", \"session_user\": \"root@localhost\", \"lead_police_id\": 2}','2026-11-15 11:21:13'),(21,4,'INSERT','person','8','{\"session_user\": \"root@localhost\"}','2026-11-15 11:21:13'),(22,4,'INSERT','case_person','8:8','{\"session_user\": \"root@localhost\"}','2026-11-15 11:21:13'),(23,4,'INSERT','crime_case','9','{\"status\": \"closed\", \"session_user\": \"root@localhost\", \"lead_police_id\": 2}','2026-11-15 11:21:13'),(24,4,'INSERT','person','9','{\"session_user\": \"root@localhost\"}','2026-11-15 11:21:13'),(25,4,'INSERT','case_person','9:9','{\"session_user\": \"root@localhost\"}','2026-11-15 11:21:13'),(26,4,'INSERT','crime_case','10','{\"status\": \"filed\", \"session_user\": \"root@localhost\", \"lead_police_id\": 2}','2026-11-15 11:21:13'),(27,4,'INSERT','person','10','{\"session_user\": \"root@localhost\"}','2026-11-15 11:21:13'),(28,4,'INSERT','case_person','10:10','{\"session_user\": \"root@localhost\"}','2026-11-15 11:21:13'),(29,4,'INSERT','crime_case','11','{\"status\": \"investigating\", \"session_user\": \"root@localhost\", \"lead_police_id\": 2}','2026-11-15 11:21:13'),(30,4,'INSERT','person','11','{\"session_user\": \"root@localhost\"}','2026-11-15 11:21:13'),(31,4,'INSERT','case_person','11:11','{\"session_user\": \"root@localhost\"}','2026-11-15 11:21:13'),(32,4,'INSERT','crime_case','12','{\"status\": \"closed\", \"session_user\": \"root@localhost\", \"lead_police_id\": 2}','2026-11-15 11:21:13'),(33,4,'INSERT','person','12','{\"session_user\": \"root@localhost\"}','2026-11-15 11:21:13'),(34,4,'INSERT','case_person','12:12','{\"session_user\": \"root@localhost\"}','2026-11-15 11:21:13'),(35,4,'INSERT','crime_case','13','{\"status\": \"filed\", \"session_user\": \"root@localhost\", \"lead_police_id\": 2}','2026-11-15 11:21:13'),(36,4,'INSERT','person','13','{\"session_user\": \"root@localhost\"}','2026-11-15 11:21:13'),(37,4,'INSERT','case_person','13:13','{\"session_user\": \"root@localhost\"}','2026-11-15 11:21:13'),(38,4,'INSERT','crime_case','14','{\"status\": \"investigating\", \"session_user\": \"root@localhost\", \"lead_police_id\": 3}','2026-11-15 11:21:13'),(39,4,'INSERT','person','14','{\"session_user\": \"root@localhost\"}','2026-11-15 11:21:13'),(40,4,'INSERT','case_person','14:14','{\"session_user\": \"root@localhost\"}','2026-11-15 11:21:13'),(41,4,'INSERT','crime_case','15','{\"status\": \"closed\", \"session_user\": \"root@localhost\", \"lead_police_id\": 3}','2026-11-15 11:21:13'),(42,4,'INSERT','person','15','{\"session_user\": \"root@localhost\"}','2026-11-15 11:21:13'),(43,4,'INSERT','case_person','15:15','{\"session_user\": \"root@localhost\"}','2026-11-15 11:21:13'),(44,4,'INSERT','crime_case','16','{\"status\": \"filed\", \"session_user\": \"root@localhost\", \"lead_police_id\": 3}','2026-11-15 11:21:13'),(45,4,'INSERT','person','16','{\"session_user\": \"root@localhost\"}','2026-11-15 11:21:13'),(46,4,'INSERT','case_person','16:16','{\"session_user\": \"root@localhost\"}','2026-11-15 11:21:13'),(47,4,'INSERT','crime_case','17','{\"status\": \"investigating\", \"session_user\": \"root@localhost\", \"lead_police_id\": 3}','2026-11-15 11:21:13'),(48,4,'INSERT','person','17','{\"session_user\": \"root@localhost\"}','2026-11-15 11:21:13'),(49,4,'INSERT','case_person','17:17','{\"session_user\": \"root@localhost\"}','2026-11-15 11:21:13'),(50,4,'INSERT','crime_case','18','{\"status\": \"closed\", \"session_user\": \"root@localhost\", \"lead_police_id\": 4}','2026-11-15 11:21:13'),(51,4,'INSERT','person','18','{\"session_user\": \"root@localhost\"}','2026-11-15 11:21:13'),(52,4,'INSERT','case_person','18:18','{\"session_user\": \"root@localhost\"}','2026-11-15 11:21:13'),(53,4,'INSERT','crime_case','19','{\"status\": \"filed\", \"session_user\": \"root@localhost\", \"lead_police_id\": 4}','2026-11-15 11:21:13'),(54,4,'INSERT','person','19','{\"session_user\": \"root@localhost\"}','2026-11-15 11:21:13'),(55,4,'INSERT','case_person','19:19','{\"session_user\": \"root@localhost\"}','2026-11-15 11:21:13'),(56,4,'INSERT','crime_case','20','{\"status\": \"investigating\", \"session_user\": \"root@localhost\", \"lead_police_id\": 4}','2026-11-15 11:21:13'),(57,4,'INSERT','person','20','{\"session_user\": \"root@localhost\"}','2026-11-15 11:21:13'),(58,4,'INSERT','case_person','20:20','{\"session_user\": \"root@localhost\"}','2026-11-15 11:21:14'),(59,4,'INSERT','crime_case','21','{\"status\": \"closed\", \"session_user\": \"root@localhost\", \"lead_police_id\": 4}','2026-11-15 11:21:14'),(60,4,'INSERT','person','21','{\"session_user\": \"root@localhost\"}','2026-11-15 11:21:14'),(61,4,'INSERT','case_person','21:21','{\"session_user\": \"root@localhost\"}','2026-11-15 11:21:14'),(62,4,'INSERT','crime_case','22','{\"status\": \"filed\", \"session_user\": \"root@localhost\", \"lead_police_id\": 4}','2026-11-15 11:21:14'),(63,4,'INSERT','person','22','{\"session_user\": \"root@localhost\"}','2026-11-15 11:21:14'),(64,4,'INSERT','case_person','22:22','{\"session_user\": \"root@localhost\"}','2026-11-15 11:21:14'),(65,4,'INSERT','crime_case','23','{\"status\": \"investigating\", \"session_user\": \"root@localhost\", \"lead_police_id\": 4}','2026-11-15 11:21:14'),(66,4,'INSERT','person','23','{\"session_user\": \"root@localhost\"}','2026-11-15 11:21:14'),(67,4,'INSERT','case_person','23:23','{\"session_user\": \"root@localhost\"}','2026-11-15 11:21:14'),(68,4,'INSERT','crime_case','24','{\"status\": \"closed\", \"session_user\": \"root@localhost\", \"lead_police_id\": 4}','2026-11-15 11:21:14'),(69,4,'INSERT','person','24','{\"session_user\": \"root@localhost\"}','2026-11-15 11:21:14'),(70,4,'INSERT','case_person','24:24','{\"session_user\": \"root@localhost\"}','2026-11-15 11:21:14'),(71,4,'INSERT','crime_case','25','{\"status\": \"filed\", \"session_user\": \"root@localhost\", \"lead_police_id\": 4}','2026-11-15 11:21:14'),(72,4,'INSERT','person','25','{\"session_user\": \"root@localhost\"}','2026-11-15 11:21:14'),(73,4,'INSERT','case_person','25:25','{\"session_user\": \"root@localhost\"}','2026-11-15 11:21:14'),(74,4,'INSERT','analysis_request','3','{\"session_user\": \"root@localhost\"}','2026-11-15 11:21:14'),(75,4,'UPDATE','analysis_request','3','{\"session_user\": \"root@localhost\"}','2026-11-15 11:21:14'),(76,4,'INSERT','analysis_report','4','{\"session_user\": \"root@localhost\"}','2026-11-15 11:21:14'),(77,4,'UPDATE','analysis_request','3','{\"session_user\": \"root@localhost\"}','2026-11-15 11:21:14'),(81,7,'UPDATE','user_account','5','{\"session_user\": \"technician_demo@localhost\"}','2026-11-15 11:25:50'),(82,7,'UPDATE','user_account','5','{\"session_user\": \"technician_demo@localhost\"}','2026-11-15 11:25:51'),(83,7,'INSERT','user_role','5:3','{\"session_user\": \"technician_demo@localhost\"}','2026-11-15 11:25:51'),(84,7,'DELETE','user_role','5:3','{\"session_user\": \"technician_demo@localhost\"}','2026-11-15 11:25:51'),(85,1,'INSERT','crime_case','26','{\"status\": \"filed\", \"session_user\": \"officer_demo@localhost\", \"lead_police_id\": 2}','2026-11-15 11:25:52'),(86,1,'INSERT','person','27','{\"session_user\": \"officer_demo@localhost\"}','2026-11-15 11:25:52'),(87,1,'INSERT','case_person','26:27','{\"session_user\": \"officer_demo@localhost\"}','2026-11-15 11:25:52'),(88,1,'UPDATE','person','27','{\"session_user\": \"officer_demo@localhost\"}','2026-11-15 11:25:52'),(89,1,'DELETE','case_person','26:27','{\"session_user\": \"officer_demo@localhost\"}','2026-11-15 11:25:53'),(90,4,'INSERT','case_person','26:27','{\"session_user\": \"root@localhost\"}','2026-11-15 11:25:53'),(91,6,'DELETE','case_person','26:27','{\"session_user\": \"manager_demo@localhost\"}','2026-11-15 11:25:53'),(92,6,'DELETE','crime_case','26','{\"status\": \"filed\", \"session_user\": \"manager_demo@localhost\", \"lead_police_id\": 2}','2026-11-15 11:25:53'),(93,4,'DELETE','person','27','{\"session_user\": \"root@localhost\"}','2026-11-15 11:25:54'),(94,6,'INSERT','analysis_request','4','{\"session_user\": \"manager_demo@localhost\"}','2026-11-15 11:25:55'),(95,6,'UPDATE','analysis_request','4','{\"session_user\": \"manager_demo@localhost\"}','2026-11-15 11:25:55'),(96,6,'INSERT','analysis_report','5','{\"session_user\": \"manager_demo@localhost\"}','2026-11-15 11:25:55'),(97,6,'UPDATE','analysis_request','4','{\"session_user\": \"manager_demo@localhost\"}','2026-11-15 11:25:55'),(5098,1,'INSERT','crime_case','8218','{\"status\": \"filed\", \"session_user\": \"officer_demo@localhost\", \"lead_police_id\": 2}','2026-11-15 15:41:23'),(5099,1,'UPDATE','crime_case','8218','{\"new_lead\": 2, \"old_lead\": 2, \"new_status\": \"closed\", \"old_status\": \"filed\", \"session_user\": \"officer_demo@localhost\"}','2026-11-15 15:41:23'),(5100,1,'UPDATE','crime_case','8218','{\"new_lead\": 2, \"old_lead\": 2, \"new_status\": \"filed\", \"old_status\": \"closed\", \"session_user\": \"officer_demo@localhost\"}','2026-11-15 15:41:23'),(5101,6,'UPDATE','crime_case','8218','{\"new_lead\": 3, \"old_lead\": 2, \"new_status\": \"filed\", \"old_status\": \"filed\", \"session_user\": \"manager_demo@localhost\"}','2026-11-15 15:41:23'),(5102,6,'DELETE','crime_case','8218','{\"status\": \"filed\", \"session_user\": \"manager_demo@localhost\", \"lead_police_id\": 3}','2026-11-15 15:41:23'),(5103,6,'INSERT','analysis_request','5','{\"session_user\": \"manager_demo@localhost\"}','2026-11-15 15:41:23'),(5104,6,'UPDATE','analysis_request','5','{\"session_user\": \"manager_demo@localhost\"}','2026-11-15 15:41:23'),(5105,6,'INSERT','analysis_report','6','{\"session_user\": \"manager_demo@localhost\"}','2026-11-15 15:41:23'),(5106,6,'UPDATE','analysis_request','5','{\"session_user\": \"manager_demo@localhost\"}','2026-11-15 15:41:23'),(5107,7,'UPDATE','user_account','5','{\"session_user\": \"technician_demo@localhost\"}','2026-11-15 15:41:23'),(5108,7,'UPDATE','user_account','5','{\"session_user\": \"technician_demo@localhost\"}','2026-11-15 15:41:23'),(5109,7,'INSERT','user_role','5:4','{\"session_user\": \"technician_demo@localhost\"}','2026-11-15 15:41:24'),(5110,7,'DELETE','user_role','5:4','{\"session_user\": \"technician_demo@localhost\"}','2026-11-15 15:41:24'),(5111,1,'INSERT','analysis_request','6','{\"session_user\": \"officer_demo@localhost\"}','2026-11-15 16:12:53'),(5112,1,'UPDATE','analysis_request','6','{\"session_user\": \"officer_demo@localhost\"}','2026-11-15 16:12:53'),(5113,1,'INSERT','analysis_report','7','{\"session_user\": \"officer_demo@localhost\"}','2026-11-15 16:12:53'),(5114,1,'UPDATE','analysis_request','6','{\"session_user\": \"officer_demo@localhost\"}','2026-11-15 16:12:53'),(5115,6,'INSERT','analysis_request','7','{\"session_user\": \"manager_demo@localhost\"}','2026-11-15 16:22:00'),(5116,6,'UPDATE','analysis_request','7','{\"session_user\": \"manager_demo@localhost\"}','2026-11-15 16:22:00'),(5117,6,'INSERT','analysis_report','8','{\"session_user\": \"manager_demo@localhost\"}','2026-11-15 16:22:00'),(5118,6,'UPDATE','analysis_request','7','{\"session_user\": \"manager_demo@localhost\"}','2026-11-15 16:22:00'),(5119,6,'INSERT','crime_case','8219','{\"status\": \"filed\", \"session_user\": \"manager_demo@localhost\", \"lead_police_id\": 2}','2026-11-15 16:23:02'),(5120,6,'UPDATE','crime_case','8219','{\"new_lead\": 2, \"old_lead\": 2, \"new_status\": \"filed\", \"old_status\": \"filed\", \"session_user\": \"manager_demo@localhost\"}','2026-11-15 16:23:13'),(5121,6,'DELETE','crime_case','8219','{\"status\": \"filed\", \"session_user\": \"manager_demo@localhost\", \"lead_police_id\": 2}','2026-11-15 16:23:24'),(5124,1,'INSERT','crime_case','8220','{\"status\": \"filed\", \"session_user\": \"officer_demo@localhost\", \"lead_police_id\": 2}','2026-11-15 16:29:48'),(5125,1,'UPDATE','crime_case','8220','{\"new_lead\": 2, \"old_lead\": 2, \"new_status\": \"investigating\", \"old_status\": \"filed\", \"session_user\": \"officer_demo@localhost\"}','2026-11-15 16:29:48'),(5126,1,'UPDATE','crime_case','8220','{\"new_lead\": 2, \"old_lead\": 2, \"new_status\": \"filed\", \"old_status\": \"investigating\", \"session_user\": \"officer_demo@localhost\"}','2026-11-15 16:29:49'),(5127,6,'UPDATE','crime_case','8220','{\"new_lead\": 3, \"old_lead\": 2, \"new_status\": \"filed\", \"old_status\": \"filed\", \"session_user\": \"manager_demo@localhost\"}','2026-11-15 16:29:49'),(5128,6,'DELETE','crime_case','8220','{\"status\": \"filed\", \"session_user\": \"manager_demo@localhost\", \"lead_police_id\": 3}','2026-11-15 16:29:49'),(5129,6,'INSERT','analysis_request','8','{\"session_user\": \"manager_demo@localhost\"}','2026-11-15 16:29:49'),(5130,6,'UPDATE','analysis_request','8','{\"session_user\": \"manager_demo@localhost\"}','2026-11-15 16:29:49'),(5131,6,'INSERT','analysis_report','9','{\"session_user\": \"manager_demo@localhost\"}','2026-11-15 16:29:49'),(5132,6,'UPDATE','analysis_request','8','{\"session_user\": \"manager_demo@localhost\"}','2026-11-15 16:29:49'),(5133,7,'UPDATE','user_account','5','{\"session_user\": \"technician_demo@localhost\"}','2026-11-15 16:29:49'),(5134,7,'UPDATE','user_account','5','{\"session_user\": \"technician_demo@localhost\"}','2026-11-15 16:29:49'),(5135,7,'INSERT','user_role','5:4','{\"session_user\": \"technician_demo@localhost\"}','2026-11-15 16:29:49'),(5136,7,'DELETE','user_role','5:4','{\"session_user\": \"technician_demo@localhost\"}','2026-11-15 16:29:49');
/*!40000 ALTER TABLE `audit_log` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_audit_log_block_update` BEFORE UPDATE ON `audit_log` FOR EACH ROW BEGIN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Audit logs are append-only';
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_audit_log_block_delete` BEFORE DELETE ON `audit_log` FOR EACH ROW BEGIN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Audit logs are append-only';
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `case_person`
--

DROP TABLE IF EXISTS `case_person`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `case_person` (
  `case_id` int unsigned NOT NULL,
  `person_id` int unsigned NOT NULL,
  `involvement_role` varchar(30) NOT NULL,
  `involvement_desc` text,
  PRIMARY KEY (`case_id`,`person_id`),
  KEY `idx_case_person_person` (`person_id`,`case_id`),
  CONSTRAINT `fk_case_person_case` FOREIGN KEY (`case_id`) REFERENCES `crime_case` (`case_id`),
  CONSTRAINT `fk_case_person_person` FOREIGN KEY (`person_id`) REFERENCES `person` (`person_id`),
  CONSTRAINT `chk_case_person_role` CHECK ((`involvement_role` in (_utf8mb4'suspect',_utf8mb4'victim',_utf8mb4'witness',_utf8mb4'other')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `case_person`
--

LOCK TABLES `case_person` WRITE;
/*!40000 ALTER TABLE `case_person` DISABLE KEYS */;
INSERT INTO `case_person` VALUES (2,2,'suspect',NULL),(3,3,'suspect',NULL),(4,4,'suspect',NULL),(5,5,'suspect',NULL),(6,6,'suspect',NULL),(7,7,'suspect',NULL),(8,8,'suspect',NULL),(9,9,'suspect',NULL),(10,10,'suspect',NULL),(11,11,'suspect',NULL),(12,12,'suspect',NULL),(13,13,'suspect',NULL),(14,14,'suspect',NULL),(15,15,'suspect',NULL),(16,16,'suspect',NULL),(17,17,'suspect',NULL),(18,18,'suspect',NULL),(19,19,'suspect',NULL),(20,20,'suspect',NULL),(21,21,'suspect',NULL),(22,22,'suspect',NULL),(23,23,'suspect',NULL),(24,24,'suspect',NULL),(25,25,'suspect',NULL);
/*!40000 ALTER TABLE `case_person` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_audit_case_person_insert` AFTER INSERT ON `case_person` FOR EACH ROW BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'INSERT','case_person',CONCAT(NEW.case_id,':',NEW.person_id),JSON_OBJECT('session_user',SESSION_USER()));
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_audit_case_person_update` AFTER UPDATE ON `case_person` FOR EACH ROW BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'UPDATE','case_person',CONCAT(NEW.case_id,':',NEW.person_id),JSON_OBJECT('session_user',SESSION_USER()));
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_audit_case_person_delete` AFTER DELETE ON `case_person` FOR EACH ROW BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'DELETE','case_person',CONCAT(OLD.case_id,':',OLD.person_id),JSON_OBJECT('session_user',SESSION_USER()));
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `crime_case`
--

DROP TABLE IF EXISTS `crime_case`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `crime_case` (
  `case_id` int unsigned NOT NULL AUTO_INCREMENT,
  `case_no` varchar(30) NOT NULL,
  `case_type` varchar(30) NOT NULL,
  `case_time` datetime NOT NULL,
  `district_id` int unsigned NOT NULL,
  `address` varchar(200) NOT NULL,
  `case_status` varchar(20) NOT NULL DEFAULT 'filed',
  `file_time` datetime NOT NULL,
  `close_time` datetime DEFAULT NULL,
  `case_desc` text,
  `lead_police_id` int unsigned DEFAULT NULL,
  PRIMARY KEY (`case_id`),
  UNIQUE KEY `case_no` (`case_no`),
  KEY `idx_case_district_time` (`district_id`,`case_time`),
  KEY `idx_case_police_status` (`lead_police_id`,`case_status`),
  KEY `idx_case_time_type` (`case_time`,`case_type`),
  CONSTRAINT `fk_case_district` FOREIGN KEY (`district_id`) REFERENCES `district` (`district_id`),
  CONSTRAINT `fk_case_lead_police` FOREIGN KEY (`lead_police_id`) REFERENCES `police` (`police_id`),
  CONSTRAINT `chk_case_close_time` CHECK (((`close_time` is null) or (`close_time` >= `file_time`))),
  CONSTRAINT `chk_case_closed` CHECK ((((`case_status` = _utf8mb4'closed') and (`close_time` is not null)) or ((`case_status` <> _utf8mb4'closed') and (`close_time` is null)))),
  CONSTRAINT `chk_case_file_time` CHECK ((`file_time` >= `case_time`)),
  CONSTRAINT `hk_case_status` CHECK ((`case_status` in (_utf8mb4'filed',_utf8mb4'investigating',_utf8mb4'closed')))
) ENGINE=InnoDB AUTO_INCREMENT=8221 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `crime_case`
--

LOCK TABLES `crime_case` WRITE;
/*!40000 ALTER TABLE `crime_case` DISABLE KEYS */;
INSERT INTO `crime_case` VALUES (2,'DEMO-2026-001','诈骗','2026-10-02 08:00:00',1,'虚构演示地点1','investigating','2026-10-02 10:00:00',NULL,'仅用于课程演示的合成数据',2),(3,'DEMO-2026-002','故意损坏财物','2026-11-03 08:00:00',1,'虚构演示地点2','closed','2026-11-03 10:00:00','2026-11-04 10:00:00','仅用于课程演示的合成数据',2),(4,'DEMO-2026-003','盗窃','2026-09-04 08:00:00',1,'虚构演示地点3','filed','2026-09-04 10:00:00',NULL,'仅用于课程演示的合成数据',2),(5,'DEMO-2026-004','诈骗','2026-10-05 08:00:00',1,'虚构演示地点4','investigating','2026-10-05 10:00:00',NULL,'仅用于课程演示的合成数据',2),(6,'DEMO-2026-005','故意损坏财物','2026-11-06 08:00:00',1,'虚构演示地点5','closed','2026-11-06 10:00:00','2026-11-07 10:00:00','仅用于课程演示的合成数据',2),(7,'DEMO-2026-006','盗窃','2026-09-07 08:00:00',1,'虚构演示地点6','filed','2026-09-07 10:00:00',NULL,'仅用于课程演示的合成数据',2),(8,'DEMO-2026-007','诈骗','2026-10-08 08:00:00',1,'虚构演示地点7','investigating','2026-10-08 10:00:00',NULL,'仅用于课程演示的合成数据',2),(9,'DEMO-2026-008','故意损坏财物','2026-11-09 08:00:00',1,'虚构演示地点8','closed','2026-11-09 10:00:00','2026-11-10 10:00:00','仅用于课程演示的合成数据',2),(10,'DEMO-2026-009','盗窃','2026-09-10 08:00:00',1,'虚构演示地点9','filed','2026-09-10 10:00:00',NULL,'仅用于课程演示的合成数据',2),(11,'DEMO-2026-010','诈骗','2026-10-11 08:00:00',1,'虚构演示地点10','investigating','2026-10-11 10:00:00',NULL,'仅用于课程演示的合成数据',2),(12,'DEMO-2026-011','故意损坏财物','2026-11-12 08:00:00',1,'虚构演示地点11','closed','2026-11-12 10:00:00','2026-11-13 10:00:00','仅用于课程演示的合成数据',2),(13,'DEMO-2026-012','盗窃','2026-09-01 08:00:00',1,'虚构演示地点12','filed','2026-09-01 10:00:00',NULL,'仅用于课程演示的合成数据',2),(14,'DEMO-2026-013','诈骗','2026-10-02 08:00:00',1,'虚构演示地点13','investigating','2026-10-02 10:00:00',NULL,'仅用于课程演示的合成数据',3),(15,'DEMO-2026-014','故意损坏财物','2026-11-03 08:00:00',1,'虚构演示地点14','closed','2026-11-03 10:00:00','2026-11-04 10:00:00','仅用于课程演示的合成数据',3),(16,'DEMO-2026-015','盗窃','2026-09-04 08:00:00',1,'虚构演示地点15','filed','2026-09-04 10:00:00',NULL,'仅用于课程演示的合成数据',3),(17,'DEMO-2026-016','诈骗','2026-10-05 08:00:00',1,'虚构演示地点16','investigating','2026-10-05 10:00:00',NULL,'仅用于课程演示的合成数据',3),(18,'DEMO-2026-017','故意损坏财物','2026-11-06 08:00:00',2,'虚构演示地点17','closed','2026-11-06 10:00:00','2026-11-07 10:00:00','仅用于课程演示的合成数据',4),(19,'DEMO-2026-018','盗窃','2026-09-07 08:00:00',2,'虚构演示地点18','filed','2026-09-07 10:00:00',NULL,'仅用于课程演示的合成数据',4),(20,'DEMO-2026-019','诈骗','2026-10-08 08:00:00',2,'虚构演示地点19','investigating','2026-10-08 10:00:00',NULL,'仅用于课程演示的合成数据',4),(21,'DEMO-2026-020','故意损坏财物','2026-11-09 08:00:00',2,'虚构演示地点20','closed','2026-11-09 10:00:00','2026-11-10 10:00:00','仅用于课程演示的合成数据',4),(22,'DEMO-2026-021','盗窃','2026-09-10 08:00:00',2,'虚构演示地点21','filed','2026-09-10 10:00:00',NULL,'仅用于课程演示的合成数据',4),(23,'DEMO-2026-022','诈骗','2026-10-11 08:00:00',2,'虚构演示地点22','investigating','2026-10-11 10:00:00',NULL,'仅用于课程演示的合成数据',4),(24,'DEMO-2026-023','故意损坏财物','2026-11-12 08:00:00',2,'虚构演示地点23','closed','2026-11-12 10:00:00','2026-11-13 10:00:00','仅用于课程演示的合成数据',4),(25,'DEMO-2026-024','盗窃','2026-09-01 08:00:00',2,'虚构演示地点24','filed','2026-09-01 10:00:00',NULL,'仅用于课程演示的合成数据',4);
/*!40000 ALTER TABLE `crime_case` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_case_validate_insert` BEFORE INSERT ON `crime_case` FOR EACH ROW BEGIN
    IF TRIM(NEW.case_no)='' OR TRIM(NEW.case_type)='' OR TRIM(NEW.address)='' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Case fields cannot be blank'; END IF;
    IF NEW.lead_police_id IS NOT NULL AND NOT EXISTS(SELECT 1 FROM police p JOIN department d ON d.department_id=p.department_id WHERE p.police_id=NEW.lead_police_id AND d.district_id=NEW.district_id) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Lead officer district mismatch'; END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_audit_crime_case_insert` AFTER INSERT ON `crime_case` FOR EACH ROW BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'INSERT','crime_case',CAST(NEW.case_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER(),'status',NEW.case_status,'lead_police_id',NEW.lead_police_id));
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_case_validate_update` BEFORE UPDATE ON `crime_case` FOR EACH ROW BEGIN
    IF OLD.case_status='closed' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Closed cases are read-only'; END IF;
    IF TRIM(NEW.case_no)='' OR TRIM(NEW.case_type)='' OR TRIM(NEW.address)='' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Case fields cannot be blank'; END IF;
    IF NEW.lead_police_id IS NOT NULL AND NOT EXISTS(SELECT 1 FROM police p JOIN department d ON d.department_id=p.department_id WHERE p.police_id=NEW.lead_police_id AND d.district_id=NEW.district_id) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Lead officer district mismatch'; END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_audit_crime_case_update` AFTER UPDATE ON `crime_case` FOR EACH ROW BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'UPDATE','crime_case',CAST(NEW.case_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER(),'old_status',OLD.case_status,'new_status',NEW.case_status,'old_lead',OLD.lead_police_id,'new_lead',NEW.lead_police_id));
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_audit_crime_case_delete` AFTER DELETE ON `crime_case` FOR EACH ROW BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'DELETE','crime_case',CAST(OLD.case_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER(),'status',OLD.case_status,'lead_police_id',OLD.lead_police_id));
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `department`
--

DROP TABLE IF EXISTS `department`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `department` (
  `department_id` int unsigned NOT NULL AUTO_INCREMENT,
  `department_name` varchar(100) NOT NULL,
  `district_id` int unsigned NOT NULL,
  PRIMARY KEY (`department_id`),
  KEY `fk_dapartment_district` (`district_id`),
  CONSTRAINT `fk_dapartment_district` FOREIGN KEY (`district_id`) REFERENCES `district` (`district_id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `department`
--

LOCK TABLES `department` WRITE;
/*!40000 ALTER TABLE `department` DISABLE KEYS */;
INSERT INTO `department` VALUES (1,'示例一区办案单位',1),(2,'示例二区办案单位',2);
/*!40000 ALTER TABLE `department` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_audit_department_insert` AFTER INSERT ON `department` FOR EACH ROW BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'INSERT','department',CAST(NEW.department_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER()));
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_audit_department_update` AFTER UPDATE ON `department` FOR EACH ROW BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'UPDATE','department',CAST(NEW.department_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER()));
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_audit_department_delete` AFTER DELETE ON `department` FOR EACH ROW BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'DELETE','department',CAST(OLD.department_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER()));
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `district`
--

DROP TABLE IF EXISTS `district`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `district` (
  `district_id` int unsigned NOT NULL AUTO_INCREMENT,
  `district_name` varchar(50) NOT NULL,
  `district_code` varchar(12) NOT NULL,
  PRIMARY KEY (`district_id`),
  UNIQUE KEY `district_code` (`district_code`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `district`
--

LOCK TABLES `district` WRITE;
/*!40000 ALTER TABLE `district` DISABLE KEYS */;
INSERT INTO `district` VALUES (1,'示例一区','DEMO001'),(2,'示例二区','DEMO002');
/*!40000 ALTER TABLE `district` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_audit_district_insert` AFTER INSERT ON `district` FOR EACH ROW BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'INSERT','district',CAST(NEW.district_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER()));
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_audit_district_update` AFTER UPDATE ON `district` FOR EACH ROW BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'UPDATE','district',CAST(NEW.district_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER()));
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_audit_district_delete` AFTER DELETE ON `district` FOR EACH ROW BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'DELETE','district',CAST(OLD.district_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER()));
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `permission`
--

DROP TABLE IF EXISTS `permission`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `permission` (
  `permission_id` int unsigned NOT NULL AUTO_INCREMENT,
  `permission_code` varchar(60) NOT NULL,
  `permission_name` varchar(100) NOT NULL,
  PRIMARY KEY (`permission_id`),
  UNIQUE KEY `permission_code` (`permission_code`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `permission`
--

LOCK TABLES `permission` WRITE;
/*!40000 ALTER TABLE `permission` DISABLE KEYS */;
INSERT INTO `permission` VALUES (1,'case.read','查询授权案件'),(2,'case.write','维护授权案件'),(3,'case.manage_district','管理本辖区案件'),(4,'person.write','维护涉案人员'),(5,'analysis.run','生成授权范围分析'),(6,'account.manage','账户与角色管理'),(7,'audit.read','审计查询'),(8,'public.read','公共统计查询');
/*!40000 ALTER TABLE `permission` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_audit_permission_insert` AFTER INSERT ON `permission` FOR EACH ROW BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'INSERT','permission',CAST(NEW.permission_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER()));
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_audit_permission_update` AFTER UPDATE ON `permission` FOR EACH ROW BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'UPDATE','permission',CAST(NEW.permission_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER()));
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_audit_permission_delete` AFTER DELETE ON `permission` FOR EACH ROW BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'DELETE','permission',CAST(OLD.permission_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER()));
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `person`
--

DROP TABLE IF EXISTS `person`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `person` (
  `person_id` int unsigned NOT NULL AUTO_INCREMENT,
  `person_name` varchar(50) NOT NULL,
  `birth_date` date DEFAULT NULL,
  `id_card` varchar(18) DEFAULT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `registered_address` varchar(200) DEFAULT NULL,
  `current_address` varchar(200) DEFAULT NULL,
  PRIMARY KEY (`person_id`),
  UNIQUE KEY `id_card` (`id_card`)
) ENGINE=InnoDB AUTO_INCREMENT=28 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `person`
--

LOCK TABLES `person` WRITE;
/*!40000 ALTER TABLE `person` DISABLE KEYS */;
INSERT INTO `person` VALUES (2,'虚构人员1','1995-01-01','DEMO-PERSON-0001',NULL,NULL,NULL),(3,'虚构人员2','1995-01-01','DEMO-PERSON-0002',NULL,NULL,NULL),(4,'虚构人员3','1995-01-01','DEMO-PERSON-0003',NULL,NULL,NULL),(5,'虚构人员4','1995-01-01','DEMO-PERSON-0004',NULL,NULL,NULL),(6,'虚构人员5','1995-01-01','DEMO-PERSON-0005',NULL,NULL,NULL),(7,'虚构人员6','1995-01-01','DEMO-PERSON-0006',NULL,NULL,NULL),(8,'虚构人员7','1995-01-01','DEMO-PERSON-0007',NULL,NULL,NULL),(9,'虚构人员8','1995-01-01','DEMO-PERSON-0008',NULL,NULL,NULL),(10,'虚构人员9','1995-01-01','DEMO-PERSON-0009',NULL,NULL,NULL),(11,'虚构人员10','1995-01-01','DEMO-PERSON-0010',NULL,NULL,NULL),(12,'虚构人员11','1995-01-01','DEMO-PERSON-0011',NULL,NULL,NULL),(13,'虚构人员12','1995-01-01','DEMO-PERSON-0012',NULL,NULL,NULL),(14,'虚构人员13','1995-01-01','DEMO-PERSON-0013',NULL,NULL,NULL),(15,'虚构人员14','1995-01-01','DEMO-PERSON-0014',NULL,NULL,NULL),(16,'虚构人员15','1995-01-01','DEMO-PERSON-0015',NULL,NULL,NULL),(17,'虚构人员16','1995-01-01','DEMO-PERSON-0016',NULL,NULL,NULL),(18,'虚构人员17','1995-01-01','DEMO-PERSON-0017',NULL,NULL,NULL),(19,'虚构人员18','1995-01-01','DEMO-PERSON-0018',NULL,NULL,NULL),(20,'虚构人员19','1995-01-01','DEMO-PERSON-0019',NULL,NULL,NULL),(21,'虚构人员20','1995-01-01','DEMO-PERSON-0020',NULL,NULL,NULL),(22,'虚构人员21','1995-01-01','DEMO-PERSON-0021',NULL,NULL,NULL),(23,'虚构人员22','1995-01-01','DEMO-PERSON-0022',NULL,NULL,NULL),(24,'虚构人员23','1995-01-01','DEMO-PERSON-0023',NULL,NULL,NULL),(25,'虚构人员24','1995-01-01','DEMO-PERSON-0024',NULL,NULL,NULL);
/*!40000 ALTER TABLE `person` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_person_validate_insert` BEFORE INSERT ON `person` FOR EACH ROW BEGIN
    IF TRIM(NEW.person_name)='' OR NEW.birth_date>CURRENT_DATE() THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Invalid person name or birth date'; END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_audit_person_insert` AFTER INSERT ON `person` FOR EACH ROW BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'INSERT','person',CAST(NEW.person_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER()));
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_person_validate_update` BEFORE UPDATE ON `person` FOR EACH ROW BEGIN
    IF TRIM(NEW.person_name)='' OR NEW.birth_date>CURRENT_DATE() THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Invalid person name or birth date'; END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_audit_person_update` AFTER UPDATE ON `person` FOR EACH ROW BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'UPDATE','person',CAST(NEW.person_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER()));
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_audit_person_delete` AFTER DELETE ON `person` FOR EACH ROW BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'DELETE','person',CAST(OLD.person_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER()));
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `police`
--

DROP TABLE IF EXISTS `police`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `police` (
  `police_id` int unsigned NOT NULL AUTO_INCREMENT,
  `user_id` int unsigned NOT NULL,
  `badge_no` varchar(30) NOT NULL,
  `police_name` varchar(50) NOT NULL,
  `department_id` int unsigned NOT NULL,
  `position` varchar(50) DEFAULT NULL,
  `phone` varchar(20) DEFAULT NULL,
  PRIMARY KEY (`police_id`),
  UNIQUE KEY `user_id` (`user_id`),
  UNIQUE KEY `badge_no` (`badge_no`),
  KEY `fk_police_department` (`department_id`),
  CONSTRAINT `fk_police_department` FOREIGN KEY (`department_id`) REFERENCES `department` (`department_id`),
  CONSTRAINT `fk_police_user` FOREIGN KEY (`user_id`) REFERENCES `user_account` (`user_id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `police`
--

LOCK TABLES `police` WRITE;
/*!40000 ALTER TABLE `police` DISABLE KEYS */;
INSERT INTO `police` VALUES (2,1,'DEMO-P001','演示办案员甲',1,NULL,NULL),(3,6,'DEMO-M001','演示管理人员',1,NULL,NULL),(4,5,'DEMO-P002','演示办案员乙',2,NULL,NULL);
/*!40000 ALTER TABLE `police` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_audit_police_insert` AFTER INSERT ON `police` FOR EACH ROW BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'INSERT','police',CAST(NEW.police_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER()));
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_audit_police_update` AFTER UPDATE ON `police` FOR EACH ROW BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'UPDATE','police',CAST(NEW.police_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER()));
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_audit_police_delete` AFTER DELETE ON `police` FOR EACH ROW BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'DELETE','police',CAST(OLD.police_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER()));
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `role`
--

DROP TABLE IF EXISTS `role`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `role` (
  `role_id` int unsigned NOT NULL AUTO_INCREMENT,
  `role_code` varchar(30) NOT NULL,
  `role_name` varchar(50) NOT NULL,
  PRIMARY KEY (`role_id`),
  UNIQUE KEY `role_code` (`role_code`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `role`
--

LOCK TABLES `role` WRITE;
/*!40000 ALTER TABLE `role` DISABLE KEYS */;
INSERT INTO `role` VALUES (1,'officer','普通办案人员'),(2,'manager','管理人员'),(3,'technician','技术维护人员'),(4,'public','公众');
/*!40000 ALTER TABLE `role` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_audit_role_insert` AFTER INSERT ON `role` FOR EACH ROW BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'INSERT','role',CAST(NEW.role_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER()));
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_audit_role_update` AFTER UPDATE ON `role` FOR EACH ROW BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'UPDATE','role',CAST(NEW.role_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER()));
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_audit_role_delete` AFTER DELETE ON `role` FOR EACH ROW BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'DELETE','role',CAST(OLD.role_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER()));
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `role_permission`
--

DROP TABLE IF EXISTS `role_permission`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `role_permission` (
  `role_id` int unsigned NOT NULL,
  `permission_id` int unsigned NOT NULL,
  PRIMARY KEY (`role_id`,`permission_id`),
  KEY `fk_role_permission_permission` (`permission_id`),
  CONSTRAINT `fk_role_permission_permission` FOREIGN KEY (`permission_id`) REFERENCES `permission` (`permission_id`),
  CONSTRAINT `fk_role_permission_role` FOREIGN KEY (`role_id`) REFERENCES `role` (`role_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `role_permission`
--

LOCK TABLES `role_permission` WRITE;
/*!40000 ALTER TABLE `role_permission` DISABLE KEYS */;
INSERT INTO `role_permission` VALUES (1,1),(2,1),(1,2),(2,2),(2,3),(1,4),(2,4),(1,5),(2,5),(3,6),(3,7),(1,8),(2,8),(3,8),(4,8);
/*!40000 ALTER TABLE `role_permission` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_audit_role_permission_insert` AFTER INSERT ON `role_permission` FOR EACH ROW BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'INSERT','role_permission',CONCAT(NEW.role_id,':',NEW.permission_id),JSON_OBJECT('session_user',SESSION_USER()));
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_audit_role_permission_update` AFTER UPDATE ON `role_permission` FOR EACH ROW BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'UPDATE','role_permission',CONCAT(NEW.role_id,':',NEW.permission_id),JSON_OBJECT('session_user',SESSION_USER()));
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_audit_role_permission_delete` AFTER DELETE ON `role_permission` FOR EACH ROW BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'DELETE','role_permission',CONCAT(OLD.role_id,':',OLD.permission_id),JSON_OBJECT('session_user',SESSION_USER()));
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `user_account`
--

DROP TABLE IF EXISTS `user_account`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `user_account` (
  `user_id` int unsigned NOT NULL AUTO_INCREMENT,
  `user_name` varchar(50) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `account_status` varchar(20) NOT NULL DEFAULT 'active',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`user_id`),
  UNIQUE KEY `user_name` (`user_name`),
  CONSTRAINT `chk_user_account_status` CHECK ((`account_status` in (_utf8mb4'active',_utf8mb4'disable')))
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `user_account`
--

LOCK TABLES `user_account` WRITE;
/*!40000 ALTER TABLE `user_account` DISABLE KEYS */;
INSERT INTO `user_account` VALUES (1,'officer_demo','scrypt:32768:8:1$NgmMoytl4vclA7Di$017b0e68a67321d1ccf68e37e15bfcea000cfc493408390b95e09d402464347eacb80b83f8f2f8ba557e65b799a4fe5efb2b74247572a30607d91960504b7f08','active','2026-11-15 10:49:00'),(4,'root','!database_login_only','active','2026-11-15 11:21:12'),(5,'officer_second_demo','!database_login_only','active','2026-11-15 11:21:12'),(6,'manager_demo','!database_login_only','active','2026-11-15 11:21:12'),(7,'technician_demo','!database_login_only','active','2026-11-15 11:21:12'),(8,'public_demo','!database_login_only','active','2026-11-15 11:21:12');
/*!40000 ALTER TABLE `user_account` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_audit_user_account_insert` AFTER INSERT ON `user_account` FOR EACH ROW BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'INSERT','user_account',CAST(NEW.user_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER()));
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_audit_user_account_update` AFTER UPDATE ON `user_account` FOR EACH ROW BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'UPDATE','user_account',CAST(NEW.user_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER()));
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_audit_user_account_delete` AFTER DELETE ON `user_account` FOR EACH ROW BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'DELETE','user_account',CAST(OLD.user_id AS CHAR),JSON_OBJECT('session_user',SESSION_USER()));
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `user_role`
--

DROP TABLE IF EXISTS `user_role`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `user_role` (
  `user_id` int unsigned NOT NULL,
  `role_id` int unsigned NOT NULL,
  PRIMARY KEY (`user_id`,`role_id`),
  KEY `fk_user_role_role` (`role_id`),
  CONSTRAINT `fk_user_role_role` FOREIGN KEY (`role_id`) REFERENCES `role` (`role_id`),
  CONSTRAINT `fk_user_role_user` FOREIGN KEY (`user_id`) REFERENCES `user_account` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `user_role`
--

LOCK TABLES `user_role` WRITE;
/*!40000 ALTER TABLE `user_role` DISABLE KEYS */;
INSERT INTO `user_role` VALUES (1,1),(5,1),(6,2),(4,3),(7,3),(8,4);
/*!40000 ALTER TABLE `user_role` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_audit_user_role_insert` AFTER INSERT ON `user_role` FOR EACH ROW BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'INSERT','user_role',CONCAT(NEW.user_id,':',NEW.role_id),JSON_OBJECT('session_user',SESSION_USER()));
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_audit_user_role_update` AFTER UPDATE ON `user_role` FOR EACH ROW BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'UPDATE','user_role',CONCAT(NEW.user_id,':',NEW.role_id),JSON_OBJECT('session_user',SESSION_USER()));
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_audit_user_role_delete` AFTER DELETE ON `user_role` FOR EACH ROW BEGIN
    DECLARE v_actor INT UNSIGNED;
    SET v_actor=fn_actor_user_id();
    IF v_actor IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unmapped or disabled database account'; END IF;
    INSERT INTO audit_log(user_id,operation_type,target_table,target_id,operation_desc)
    VALUES(v_actor,'DELETE','user_role',CONCAT(OLD.user_id,':',OLD.role_id),JSON_OBJECT('session_user',SESSION_USER()));
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Temporary view structure for view `v_analysis_reports`
--

DROP TABLE IF EXISTS `v_analysis_reports`;
/*!50001 DROP VIEW IF EXISTS `v_analysis_reports`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_analysis_reports` AS SELECT 
 1 AS `request_id`,
 1 AS `user_id`,
 1 AS `start_time`,
 1 AS `end_time`,
 1 AS `district_id`,
 1 AS `case_type`,
 1 AS `request_status`,
 1 AS `report_id`,
 1 AS `report_title`,
 1 AS `content`,
 1 AS `created_at`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `v_audit_log`
--

DROP TABLE IF EXISTS `v_audit_log`;
/*!50001 DROP VIEW IF EXISTS `v_audit_log`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_audit_log` AS SELECT 
 1 AS `log_id`,
 1 AS `user_name`,
 1 AS `operation_type`,
 1 AS `target_table`,
 1 AS `target_id`,
 1 AS `operation_desc`,
 1 AS `operated_at`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `v_case_details`
--

DROP TABLE IF EXISTS `v_case_details`;
/*!50001 DROP VIEW IF EXISTS `v_case_details`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_case_details` AS SELECT 
 1 AS `case_id`,
 1 AS `case_no`,
 1 AS `case_type`,
 1 AS `case_time`,
 1 AS `district_id`,
 1 AS `address`,
 1 AS `case_status`,
 1 AS `file_time`,
 1 AS `close_time`,
 1 AS `case_desc`,
 1 AS `lead_police_id`,
 1 AS `district_name`,
 1 AS `police_name`,
 1 AS `badge_no`,
 1 AS `department_name`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `v_case_person_details`
--

DROP TABLE IF EXISTS `v_case_person_details`;
/*!50001 DROP VIEW IF EXISTS `v_case_person_details`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_case_person_details` AS SELECT 
 1 AS `case_id`,
 1 AS `person_id`,
 1 AS `involvement_role`,
 1 AS `involvement_desc`,
 1 AS `person_name`,
 1 AS `birth_date`,
 1 AS `id_card`,
 1 AS `phone`,
 1 AS `registered_address`,
 1 AS `current_address`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `v_public_monthly_statistics`
--

DROP TABLE IF EXISTS `v_public_monthly_statistics`;
/*!50001 DROP VIEW IF EXISTS `v_public_monthly_statistics`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_public_monthly_statistics` AS SELECT 
 1 AS `case_month`,
 1 AS `district_name`,
 1 AS `case_type`,
 1 AS `total_cases`,
 1 AS `closed_cases`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `v_user_permissions`
--

DROP TABLE IF EXISTS `v_user_permissions`;
/*!50001 DROP VIEW IF EXISTS `v_user_permissions`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_user_permissions` AS SELECT 
 1 AS `user_id`,
 1 AS `user_name`,
 1 AS `account_status`,
 1 AS `role_code`,
 1 AS `permission_code`*/;
SET character_set_client = @saved_cs_client;

--
-- Dumping events for database 'crime_management'
--

--
-- Dumping routines for database 'crime_management'
--
/*!50003 DROP FUNCTION IF EXISTS `fn_actor_district_id` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `fn_actor_district_id`() RETURNS int unsigned
    READS SQL DATA
BEGIN
    RETURN (SELECT d.district_id FROM police p JOIN department d ON d.department_id=p.department_id WHERE p.user_id=fn_actor_user_id());
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP FUNCTION IF EXISTS `fn_actor_user_id` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `fn_actor_user_id`() RETURNS int unsigned
    READS SQL DATA
BEGIN
    DECLARE v_user_id INT UNSIGNED;
    SELECT MAX(user_id) INTO v_user_id FROM user_account
    WHERE user_name=SUBSTRING_INDEX(SESSION_USER(),'@',1) AND account_status='active';
    RETURN v_user_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP FUNCTION IF EXISTS `fn_can_access_case` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `fn_can_access_case`(p_case_id INT UNSIGNED) RETURNS tinyint(1)
    READS SQL DATA
BEGIN
    IF NOT fn_has_permission('case.read') THEN RETURN FALSE; END IF;
    RETURN EXISTS(SELECT 1 FROM crime_case c LEFT JOIN police p ON p.police_id=c.lead_police_id
        WHERE c.case_id=p_case_id AND (SUBSTRING_INDEX(SESSION_USER(),'@',1)='root'
        OR p.user_id=fn_actor_user_id()
        OR (fn_has_permission('case.manage_district') AND c.district_id=fn_actor_district_id())));
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP FUNCTION IF EXISTS `fn_has_permission` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `fn_has_permission`(p_code VARCHAR(60)) RETURNS tinyint(1)
    READS SQL DATA
BEGIN
    IF fn_actor_user_id() IS NULL THEN RETURN FALSE; END IF;
    IF SUBSTRING_INDEX(SESSION_USER(),'@',1)='root' THEN RETURN TRUE; END IF;
    RETURN EXISTS(
        SELECT 1 FROM user_role ur JOIN role_permission rp ON rp.role_id=ur.role_id
        JOIN permission p ON p.permission_id=rp.permission_id
        WHERE ur.user_id=fn_actor_user_id() AND p.permission_code=p_code
    );
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_add_person` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_add_person`(IN p_case INT UNSIGNED, IN p_name VARCHAR(50), IN p_birth DATE,
IN p_id_card VARCHAR(18), IN p_phone VARCHAR(20), IN p_registered VARCHAR(200),
IN p_current VARCHAR(200), IN p_role VARCHAR(30), OUT p_person INT UNSIGNED)
BEGIN

    DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
    START TRANSACTION;
    IF NOT fn_has_permission('person.write') OR NOT fn_can_access_case(p_case) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Person access denied'; END IF;
    INSERT INTO person(person_name,birth_date,id_card,phone,registered_address,current_address)
    VALUES(p_name,p_birth,p_id_card,p_phone,p_registered,p_current);
    SET p_person=LAST_INSERT_ID();
    INSERT INTO case_person(case_id,person_id,involvement_role) VALUES(p_case,p_person,p_role);
    COMMIT;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_assign_case` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_assign_case`(IN p_id INT UNSIGNED, IN p_police INT UNSIGNED)
BEGIN

    IF NOT fn_has_permission('case.manage_district') OR NOT fn_can_access_case(p_id) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Assignment denied'; END IF;
    IF EXISTS(SELECT 1 FROM crime_case WHERE case_id=p_id AND case_status='closed') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Closed cases cannot be reassigned'; END IF;
    UPDATE crime_case SET lead_police_id=p_police WHERE case_id=p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_assign_role` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_assign_role`(IN p_user INT UNSIGNED, IN p_role VARCHAR(30))
BEGIN

    IF NOT fn_has_permission('account.manage') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Role management denied'; END IF;
    IF NOT EXISTS(SELECT 1 FROM role WHERE role_code=p_role) OR NOT EXISTS(SELECT 1 FROM user_account WHERE user_id=p_user) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Account or role not found'; END IF;
    INSERT INTO user_role(user_id,role_id) SELECT p_user,role_id FROM role r WHERE role_code=p_role
    AND NOT EXISTS(SELECT 1 FROM user_role ur WHERE ur.user_id=p_user AND ur.role_id=r.role_id);
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_create_case` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_create_case`(IN p_no VARCHAR(30), IN p_type VARCHAR(30), IN p_time DATETIME,
IN p_district INT UNSIGNED, IN p_address VARCHAR(200), IN p_file DATETIME,
IN p_lead INT UNSIGNED, IN p_desc TEXT, OUT p_id INT UNSIGNED)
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_delete_case` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_delete_case`(IN p_case INT UNSIGNED)
BEGIN

    DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
    START TRANSACTION;
    IF NOT fn_has_permission('case.manage_district') OR NOT fn_can_access_case(p_case) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Delete denied'; END IF;
    IF EXISTS(SELECT 1 FROM crime_case WHERE case_id=p_case AND case_status<>'filed') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Only filed cases may be deleted'; END IF;
    DELETE FROM case_person WHERE case_id=p_case;
    DELETE FROM crime_case WHERE case_id=p_case;
    COMMIT;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_generate_report` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_generate_report`(IN p_request INT UNSIGNED)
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_link_person` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_link_person`(IN p_case INT UNSIGNED, IN p_person INT UNSIGNED, IN p_role VARCHAR(30), IN p_desc TEXT)
BEGIN

    IF NOT fn_has_permission('person.write') OR NOT fn_can_access_case(p_case) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Person access denied'; END IF;
    IF SUBSTRING_INDEX(SESSION_USER(),'@',1)<>'root' AND NOT EXISTS(
        SELECT 1 FROM case_person cp WHERE cp.person_id=p_person AND fn_can_access_case(cp.case_id)
    ) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Existing person outside access scope'; END IF;
    INSERT INTO case_person(case_id,person_id,involvement_role,involvement_desc) VALUES(p_case,p_person,p_role,p_desc);
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_request_analysis` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_request_analysis`(IN p_start DATETIME, IN p_end DATETIME, IN p_district INT UNSIGNED, IN p_type VARCHAR(30), OUT p_id INT UNSIGNED)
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_revoke_role` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_revoke_role`(IN p_user INT UNSIGNED, IN p_role VARCHAR(30))
BEGIN

    IF NOT fn_has_permission('account.manage') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Role management denied'; END IF;
    IF p_user=fn_actor_user_id() OR EXISTS(SELECT 1 FROM user_account WHERE user_id=p_user AND user_name='root') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Cannot change protected account'; END IF;
    DELETE ur FROM user_role ur JOIN role r ON r.role_id=ur.role_id WHERE ur.user_id=p_user AND r.role_code=p_role;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_set_account_status` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_set_account_status`(IN p_user INT UNSIGNED, IN p_status VARCHAR(20))
BEGIN

    IF NOT fn_has_permission('account.manage') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Account management denied'; END IF;
    IF p_user=fn_actor_user_id() OR EXISTS(SELECT 1 FROM user_account WHERE user_id=p_user AND user_name='root') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Cannot change protected account'; END IF;
    IF NOT EXISTS(SELECT 1 FROM user_account WHERE user_id=p_user) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Account not found'; END IF;
    UPDATE user_account SET account_status=p_status WHERE user_id=p_user;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_unlink_person` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_unlink_person`(IN p_case INT UNSIGNED, IN p_person INT UNSIGNED)
BEGIN

    IF NOT fn_has_permission('person.write') OR NOT fn_can_access_case(p_case) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Person access denied'; END IF;
    DELETE FROM case_person WHERE case_id=p_case AND person_id=p_person;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_update_case` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_update_case`(IN p_id INT UNSIGNED, IN p_status VARCHAR(20), IN p_close DATETIME, IN p_desc TEXT)
BEGIN

    IF NOT fn_has_permission('case.write') OR NOT fn_can_access_case(p_id) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Case access denied'; END IF;
    IF EXISTS(SELECT 1 FROM crime_case WHERE case_id=p_id AND case_status='closed') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Closed cases are read-only'; END IF;
    UPDATE crime_case SET case_status=p_status,close_time=p_close,case_desc=p_desc WHERE case_id=p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_update_person` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_update_person`(IN p_person INT UNSIGNED, IN p_name VARCHAR(50), IN p_phone VARCHAR(20), IN p_current VARCHAR(200))
BEGIN

    IF NOT fn_has_permission('person.write') OR NOT EXISTS(SELECT 1 FROM case_person WHERE person_id=p_person AND fn_can_access_case(case_id)) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Person access denied'; END IF;
    UPDATE person SET person_name=p_name,phone=p_phone,current_address=p_current WHERE person_id=p_person;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Current Database: `crime_management`
--

USE `crime_management`;

--
-- Final view structure for view `v_analysis_reports`
--

/*!50001 DROP VIEW IF EXISTS `v_analysis_reports`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_analysis_reports` AS select `r`.`request_id` AS `request_id`,`r`.`user_id` AS `user_id`,`r`.`start_time` AS `start_time`,`r`.`end_time` AS `end_time`,`r`.`district_id` AS `district_id`,`r`.`case_type` AS `case_type`,`r`.`request_status` AS `request_status`,`p`.`report_id` AS `report_id`,`p`.`report_title` AS `report_title`,`p`.`content` AS `content`,`p`.`created_at` AS `created_at` from (`analysis_request` `r` left join `analysis_report` `p` on((`p`.`request_id` = `r`.`request_id`))) where ((0 <> `fn_has_permission`('analysis.run')) and ((`r`.`user_id` = `fn_actor_user_id`()) or (substring_index(user(),'@',1) = 'root'))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_audit_log`
--

/*!50001 DROP VIEW IF EXISTS `v_audit_log`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_audit_log` AS select `l`.`log_id` AS `log_id`,`u`.`user_name` AS `user_name`,`l`.`operation_type` AS `operation_type`,`l`.`target_table` AS `target_table`,`l`.`target_id` AS `target_id`,`l`.`operation_desc` AS `operation_desc`,`l`.`operated_at` AS `operated_at` from (`audit_log` `l` join `user_account` `u` on((`u`.`user_id` = `l`.`user_id`))) where (0 <> `fn_has_permission`('audit.read')) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_case_details`
--

/*!50001 DROP VIEW IF EXISTS `v_case_details`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_case_details` AS select `c`.`case_id` AS `case_id`,`c`.`case_no` AS `case_no`,`c`.`case_type` AS `case_type`,`c`.`case_time` AS `case_time`,`c`.`district_id` AS `district_id`,`c`.`address` AS `address`,`c`.`case_status` AS `case_status`,`c`.`file_time` AS `file_time`,`c`.`close_time` AS `close_time`,`c`.`case_desc` AS `case_desc`,`c`.`lead_police_id` AS `lead_police_id`,`d`.`district_name` AS `district_name`,`p`.`police_name` AS `police_name`,`p`.`badge_no` AS `badge_no`,`dep`.`department_name` AS `department_name` from (((`crime_case` `c` join `district` `d` on((`d`.`district_id` = `c`.`district_id`))) left join `police` `p` on((`p`.`police_id` = `c`.`lead_police_id`))) left join `department` `dep` on((`dep`.`department_id` = `p`.`department_id`))) where (0 <> `fn_can_access_case`(`c`.`case_id`)) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_case_person_details`
--

/*!50001 DROP VIEW IF EXISTS `v_case_person_details`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_case_person_details` AS select `cp`.`case_id` AS `case_id`,`cp`.`person_id` AS `person_id`,`cp`.`involvement_role` AS `involvement_role`,`cp`.`involvement_desc` AS `involvement_desc`,`p`.`person_name` AS `person_name`,`p`.`birth_date` AS `birth_date`,`p`.`id_card` AS `id_card`,`p`.`phone` AS `phone`,`p`.`registered_address` AS `registered_address`,`p`.`current_address` AS `current_address` from (`case_person` `cp` join `person` `p` on((`p`.`person_id` = `cp`.`person_id`))) where (0 <> `fn_can_access_case`(`cp`.`case_id`)) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_public_monthly_statistics`
--

/*!50001 DROP VIEW IF EXISTS `v_public_monthly_statistics`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_public_monthly_statistics` AS select date_format(`c`.`case_time`,'%Y-%m') AS `case_month`,`d`.`district_name` AS `district_name`,`c`.`case_type` AS `case_type`,count(0) AS `total_cases`,sum((`c`.`case_status` = 'closed')) AS `closed_cases` from (`crime_case` `c` join `district` `d` on((`d`.`district_id` = `c`.`district_id`))) where (0 <> `fn_has_permission`('public.read')) group by date_format(`c`.`case_time`,'%Y-%m'),`d`.`district_name`,`c`.`case_type` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_user_permissions`
--

/*!50001 DROP VIEW IF EXISTS `v_user_permissions`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_user_permissions` AS select `u`.`user_id` AS `user_id`,`u`.`user_name` AS `user_name`,`u`.`account_status` AS `account_status`,`r`.`role_code` AS `role_code`,`p`.`permission_code` AS `permission_code` from ((((`user_account` `u` left join `user_role` `ur` on((`ur`.`user_id` = `u`.`user_id`))) left join `role` `r` on((`r`.`role_id` = `ur`.`role_id`))) left join `role_permission` `rp` on((`rp`.`role_id` = `r`.`role_id`))) left join `permission` `p` on((`p`.`permission_id` = `rp`.`permission_id`))) where ((`u`.`user_id` = `fn_actor_user_id`()) or (0 <> `fn_has_permission`('account.manage'))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-11-15 16:31:15
