-- 模拟合成数据；请在独立空数据库执行一次。SQL使用MySQL通用DDL与INSERT。
-- 不包含CREATE DATABASE、DROP语句、密码或真实企业数据。
CREATE TABLE IF NOT EXISTS `organizations` (
  `org_id` VARCHAR(300) NOT NULL,
  `parent_id` VARCHAR(300) NULL,
  `org_type` VARCHAR(300) NOT NULL,
  `org_name` VARCHAR(300) NOT NULL,
  PRIMARY KEY (`org_id`)
);

INSERT INTO `organizations` (`org_id`,`parent_id`,`org_type`,`org_name`) VALUES ('CO-SIM',NULL,'COMPANY','云岚航空');

INSERT INTO `organizations` (`org_id`,`parent_id`,`org_type`,`org_name`) VALUES ('BASE-01','CO-SIM','BASE','模拟基地01');

INSERT INTO `organizations` (`org_id`,`parent_id`,`org_type`,`org_name`) VALUES ('TEAM-01-01','BASE-01','TEAM','模拟基地01乘务队01');

INSERT INTO `organizations` (`org_id`,`parent_id`,`org_type`,`org_name`) VALUES ('TEAM-01-02','BASE-01','TEAM','模拟基地01乘务队02');

INSERT INTO `organizations` (`org_id`,`parent_id`,`org_type`,`org_name`) VALUES ('TEAM-01-03','BASE-01','TEAM','模拟基地01乘务队03');

INSERT INTO `organizations` (`org_id`,`parent_id`,`org_type`,`org_name`) VALUES ('BASE-02','CO-SIM','BASE','模拟基地02');

INSERT INTO `organizations` (`org_id`,`parent_id`,`org_type`,`org_name`) VALUES ('TEAM-02-01','BASE-02','TEAM','模拟基地02乘务队01');

INSERT INTO `organizations` (`org_id`,`parent_id`,`org_type`,`org_name`) VALUES ('TEAM-02-02','BASE-02','TEAM','模拟基地02乘务队02');

INSERT INTO `organizations` (`org_id`,`parent_id`,`org_type`,`org_name`) VALUES ('TEAM-02-03','BASE-02','TEAM','模拟基地02乘务队03');

INSERT INTO `organizations` (`org_id`,`parent_id`,`org_type`,`org_name`) VALUES ('BASE-03','CO-SIM','BASE','模拟基地03');

INSERT INTO `organizations` (`org_id`,`parent_id`,`org_type`,`org_name`) VALUES ('TEAM-03-01','BASE-03','TEAM','模拟基地03乘务队01');

INSERT INTO `organizations` (`org_id`,`parent_id`,`org_type`,`org_name`) VALUES ('TEAM-03-02','BASE-03','TEAM','模拟基地03乘务队02');

INSERT INTO `organizations` (`org_id`,`parent_id`,`org_type`,`org_name`) VALUES ('TEAM-03-03','BASE-03','TEAM','模拟基地03乘务队03');

INSERT INTO `organizations` (`org_id`,`parent_id`,`org_type`,`org_name`) VALUES ('BASE-04','CO-SIM','BASE','模拟基地04');

INSERT INTO `organizations` (`org_id`,`parent_id`,`org_type`,`org_name`) VALUES ('TEAM-04-01','BASE-04','TEAM','模拟基地04乘务队01');

INSERT INTO `organizations` (`org_id`,`parent_id`,`org_type`,`org_name`) VALUES ('TEAM-04-02','BASE-04','TEAM','模拟基地04乘务队02');

INSERT INTO `organizations` (`org_id`,`parent_id`,`org_type`,`org_name`) VALUES ('TEAM-04-03','BASE-04','TEAM','模拟基地04乘务队03');

CREATE TABLE IF NOT EXISTS `employees` (
  `employee_id` VARCHAR(300) NOT NULL,
  `display_name` VARCHAR(300) NOT NULL,
  `base_id` VARCHAR(300) NOT NULL,
  `team_id` VARCHAR(300) NOT NULL,
  `qualification` VARCHAR(300) NOT NULL,
  `hire_date` DATE NOT NULL,
  `status` VARCHAR(300) NOT NULL,
  PRIMARY KEY (`employee_id`)
);

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0001','模拟员工0001','BASE-01','TEAM-01-01','MANAGER','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0002','模拟员工0002','BASE-01','TEAM-01-01','MANAGER','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0003','模拟员工0003','BASE-01','TEAM-01-01','MANAGER','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0004','模拟员工0004','BASE-01','TEAM-01-01','MANAGER','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0005','模拟员工0005','BASE-01','TEAM-01-01','MANAGER','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0006','模拟员工0006','BASE-01','TEAM-01-01','MANAGER','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0007','模拟员工0007','BASE-01','TEAM-01-01','MANAGER','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0008','模拟员工0008','BASE-01','TEAM-01-01','MANAGER','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0009','模拟员工0009','BASE-01','TEAM-01-01','CABIN','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0010','模拟员工0010','BASE-01','TEAM-01-01','CABIN','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0011','模拟员工0011','BASE-01','TEAM-01-01','CABIN','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0012','模拟员工0012','BASE-01','TEAM-01-01','CABIN','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0013','模拟员工0013','BASE-01','TEAM-01-01','CABIN','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0014','模拟员工0014','BASE-01','TEAM-01-01','CABIN','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0015','模拟员工0015','BASE-01','TEAM-01-01','CREW','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0016','模拟员工0016','BASE-01','TEAM-01-01','CREW','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0017','模拟员工0017','BASE-01','TEAM-01-01','CREW','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0018','模拟员工0018','BASE-01','TEAM-01-01','CREW','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0019','模拟员工0019','BASE-01','TEAM-01-01','CREW','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0020','模拟员工0020','BASE-01','TEAM-01-01','CREW','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0021','模拟员工0021','BASE-01','TEAM-01-02','CREW','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0022','模拟员工0022','BASE-01','TEAM-01-02','CREW','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0023','模拟员工0023','BASE-01','TEAM-01-02','CREW','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0024','模拟员工0024','BASE-01','TEAM-01-02','CREW','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0025','模拟员工0025','BASE-01','TEAM-01-02','CREW','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0026','模拟员工0026','BASE-01','TEAM-01-02','CREW','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0027','模拟员工0027','BASE-01','TEAM-01-02','CREW','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0028','模拟员工0028','BASE-01','TEAM-01-02','CREW','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0029','模拟员工0029','BASE-01','TEAM-01-02','CREW','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0030','模拟员工0030','BASE-01','TEAM-01-02','CREW','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0031','模拟员工0031','BASE-01','TEAM-01-02','CREW','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0032','模拟员工0032','BASE-01','TEAM-01-02','CREW','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0033','模拟员工0033','BASE-01','TEAM-01-02','CREW','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0034','模拟员工0034','BASE-01','TEAM-01-02','CREW','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0035','模拟员工0035','BASE-01','TEAM-01-02','CREW','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0036','模拟员工0036','BASE-01','TEAM-01-02','CREW','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0037','模拟员工0037','BASE-01','TEAM-01-02','CREW','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0038','模拟员工0038','BASE-01','TEAM-01-02','CREW','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0039','模拟员工0039','BASE-01','TEAM-01-02','CREW','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0040','模拟员工0040','BASE-01','TEAM-01-02','CREW','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0041','模拟员工0041','BASE-01','TEAM-01-03','CREW','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0042','模拟员工0042','BASE-01','TEAM-01-03','CREW','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0043','模拟员工0043','BASE-01','TEAM-01-03','CREW','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0044','模拟员工0044','BASE-01','TEAM-01-03','CREW','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0045','模拟员工0045','BASE-01','TEAM-01-03','PROBATION','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0046','模拟员工0046','BASE-01','TEAM-01-03','PROBATION','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0047','模拟员工0047','BASE-01','TEAM-01-03','PROBATION','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0048','模拟员工0048','BASE-01','TEAM-01-03','PROBATION','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0049','模拟员工0049','BASE-01','TEAM-01-03','PROBATION','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0050','模拟员工0050','BASE-01','TEAM-01-03','PROBATION','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0051','模拟员工0051','BASE-01','TEAM-01-03','PROBATION','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0052','模拟员工0052','BASE-01','TEAM-01-03','PROBATION','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0053','模拟员工0053','BASE-01','TEAM-01-03','PROBATION','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0054','模拟员工0054','BASE-01','TEAM-01-03','PROBATION','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0055','模拟员工0055','BASE-01','TEAM-01-03','TRAINEE','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0056','模拟员工0056','BASE-01','TEAM-01-03','TRAINEE','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0057','模拟员工0057','BASE-01','TEAM-01-03','TRAINEE','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0058','模拟员工0058','BASE-01','TEAM-01-03','TRAINEE','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0059','模拟员工0059','BASE-01','TEAM-01-03','TRAINEE','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0060','模拟员工0060','BASE-01','TEAM-01-03','TRAINEE','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0061','模拟员工0061','BASE-02','TEAM-02-01','MANAGER','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0062','模拟员工0062','BASE-02','TEAM-02-01','MANAGER','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0063','模拟员工0063','BASE-02','TEAM-02-01','MANAGER','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0064','模拟员工0064','BASE-02','TEAM-02-01','MANAGER','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0065','模拟员工0065','BASE-02','TEAM-02-01','MANAGER','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0066','模拟员工0066','BASE-02','TEAM-02-01','MANAGER','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0067','模拟员工0067','BASE-02','TEAM-02-01','MANAGER','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0068','模拟员工0068','BASE-02','TEAM-02-01','MANAGER','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0069','模拟员工0069','BASE-02','TEAM-02-01','CABIN','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0070','模拟员工0070','BASE-02','TEAM-02-01','CABIN','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0071','模拟员工0071','BASE-02','TEAM-02-01','CABIN','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0072','模拟员工0072','BASE-02','TEAM-02-01','CABIN','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0073','模拟员工0073','BASE-02','TEAM-02-01','CABIN','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0074','模拟员工0074','BASE-02','TEAM-02-01','CABIN','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0075','模拟员工0075','BASE-02','TEAM-02-01','CREW','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0076','模拟员工0076','BASE-02','TEAM-02-01','CREW','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0077','模拟员工0077','BASE-02','TEAM-02-01','CREW','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0078','模拟员工0078','BASE-02','TEAM-02-01','CREW','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0079','模拟员工0079','BASE-02','TEAM-02-01','CREW','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0080','模拟员工0080','BASE-02','TEAM-02-01','CREW','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0081','模拟员工0081','BASE-02','TEAM-02-02','CREW','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0082','模拟员工0082','BASE-02','TEAM-02-02','CREW','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0083','模拟员工0083','BASE-02','TEAM-02-02','CREW','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0084','模拟员工0084','BASE-02','TEAM-02-02','CREW','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0085','模拟员工0085','BASE-02','TEAM-02-02','CREW','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0086','模拟员工0086','BASE-02','TEAM-02-02','CREW','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0087','模拟员工0087','BASE-02','TEAM-02-02','CREW','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0088','模拟员工0088','BASE-02','TEAM-02-02','CREW','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0089','模拟员工0089','BASE-02','TEAM-02-02','CREW','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0090','模拟员工0090','BASE-02','TEAM-02-02','CREW','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0091','模拟员工0091','BASE-02','TEAM-02-02','CREW','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0092','模拟员工0092','BASE-02','TEAM-02-02','CREW','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0093','模拟员工0093','BASE-02','TEAM-02-02','CREW','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0094','模拟员工0094','BASE-02','TEAM-02-02','CREW','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0095','模拟员工0095','BASE-02','TEAM-02-02','CREW','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0096','模拟员工0096','BASE-02','TEAM-02-02','CREW','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0097','模拟员工0097','BASE-02','TEAM-02-02','CREW','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0098','模拟员工0098','BASE-02','TEAM-02-02','CREW','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0099','模拟员工0099','BASE-02','TEAM-02-02','CREW','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0100','模拟员工0100','BASE-02','TEAM-02-02','CREW','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0101','模拟员工0101','BASE-02','TEAM-02-03','CREW','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0102','模拟员工0102','BASE-02','TEAM-02-03','CREW','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0103','模拟员工0103','BASE-02','TEAM-02-03','CREW','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0104','模拟员工0104','BASE-02','TEAM-02-03','CREW','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0105','模拟员工0105','BASE-02','TEAM-02-03','PROBATION','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0106','模拟员工0106','BASE-02','TEAM-02-03','PROBATION','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0107','模拟员工0107','BASE-02','TEAM-02-03','PROBATION','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0108','模拟员工0108','BASE-02','TEAM-02-03','PROBATION','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0109','模拟员工0109','BASE-02','TEAM-02-03','PROBATION','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0110','模拟员工0110','BASE-02','TEAM-02-03','PROBATION','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0111','模拟员工0111','BASE-02','TEAM-02-03','PROBATION','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0112','模拟员工0112','BASE-02','TEAM-02-03','PROBATION','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0113','模拟员工0113','BASE-02','TEAM-02-03','PROBATION','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0114','模拟员工0114','BASE-02','TEAM-02-03','PROBATION','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0115','模拟员工0115','BASE-02','TEAM-02-03','TRAINEE','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0116','模拟员工0116','BASE-02','TEAM-02-03','TRAINEE','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0117','模拟员工0117','BASE-02','TEAM-02-03','TRAINEE','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0118','模拟员工0118','BASE-02','TEAM-02-03','TRAINEE','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0119','模拟员工0119','BASE-02','TEAM-02-03','TRAINEE','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0120','模拟员工0120','BASE-02','TEAM-02-03','TRAINEE','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0121','模拟员工0121','BASE-03','TEAM-03-01','MANAGER','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0122','模拟员工0122','BASE-03','TEAM-03-01','MANAGER','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0123','模拟员工0123','BASE-03','TEAM-03-01','MANAGER','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0124','模拟员工0124','BASE-03','TEAM-03-01','MANAGER','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0125','模拟员工0125','BASE-03','TEAM-03-01','MANAGER','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0126','模拟员工0126','BASE-03','TEAM-03-01','MANAGER','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0127','模拟员工0127','BASE-03','TEAM-03-01','MANAGER','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0128','模拟员工0128','BASE-03','TEAM-03-01','MANAGER','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0129','模拟员工0129','BASE-03','TEAM-03-01','CABIN','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0130','模拟员工0130','BASE-03','TEAM-03-01','CABIN','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0131','模拟员工0131','BASE-03','TEAM-03-01','CABIN','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0132','模拟员工0132','BASE-03','TEAM-03-01','CABIN','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0133','模拟员工0133','BASE-03','TEAM-03-01','CABIN','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0134','模拟员工0134','BASE-03','TEAM-03-01','CABIN','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0135','模拟员工0135','BASE-03','TEAM-03-01','CREW','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0136','模拟员工0136','BASE-03','TEAM-03-01','CREW','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0137','模拟员工0137','BASE-03','TEAM-03-01','CREW','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0138','模拟员工0138','BASE-03','TEAM-03-01','CREW','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0139','模拟员工0139','BASE-03','TEAM-03-01','CREW','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0140','模拟员工0140','BASE-03','TEAM-03-01','CREW','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0141','模拟员工0141','BASE-03','TEAM-03-02','CREW','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0142','模拟员工0142','BASE-03','TEAM-03-02','CREW','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0143','模拟员工0143','BASE-03','TEAM-03-02','CREW','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0144','模拟员工0144','BASE-03','TEAM-03-02','CREW','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0145','模拟员工0145','BASE-03','TEAM-03-02','CREW','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0146','模拟员工0146','BASE-03','TEAM-03-02','CREW','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0147','模拟员工0147','BASE-03','TEAM-03-02','CREW','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0148','模拟员工0148','BASE-03','TEAM-03-02','CREW','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0149','模拟员工0149','BASE-03','TEAM-03-02','CREW','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0150','模拟员工0150','BASE-03','TEAM-03-02','CREW','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0151','模拟员工0151','BASE-03','TEAM-03-02','CREW','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0152','模拟员工0152','BASE-03','TEAM-03-02','CREW','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0153','模拟员工0153','BASE-03','TEAM-03-02','CREW','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0154','模拟员工0154','BASE-03','TEAM-03-02','CREW','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0155','模拟员工0155','BASE-03','TEAM-03-02','CREW','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0156','模拟员工0156','BASE-03','TEAM-03-02','CREW','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0157','模拟员工0157','BASE-03','TEAM-03-02','CREW','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0158','模拟员工0158','BASE-03','TEAM-03-02','CREW','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0159','模拟员工0159','BASE-03','TEAM-03-02','CREW','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0160','模拟员工0160','BASE-03','TEAM-03-02','CREW','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0161','模拟员工0161','BASE-03','TEAM-03-03','CREW','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0162','模拟员工0162','BASE-03','TEAM-03-03','CREW','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0163','模拟员工0163','BASE-03','TEAM-03-03','CREW','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0164','模拟员工0164','BASE-03','TEAM-03-03','CREW','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0165','模拟员工0165','BASE-03','TEAM-03-03','PROBATION','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0166','模拟员工0166','BASE-03','TEAM-03-03','PROBATION','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0167','模拟员工0167','BASE-03','TEAM-03-03','PROBATION','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0168','模拟员工0168','BASE-03','TEAM-03-03','PROBATION','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0169','模拟员工0169','BASE-03','TEAM-03-03','PROBATION','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0170','模拟员工0170','BASE-03','TEAM-03-03','PROBATION','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0171','模拟员工0171','BASE-03','TEAM-03-03','PROBATION','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0172','模拟员工0172','BASE-03','TEAM-03-03','PROBATION','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0173','模拟员工0173','BASE-03','TEAM-03-03','PROBATION','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0174','模拟员工0174','BASE-03','TEAM-03-03','PROBATION','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0175','模拟员工0175','BASE-03','TEAM-03-03','TRAINEE','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0176','模拟员工0176','BASE-03','TEAM-03-03','TRAINEE','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0177','模拟员工0177','BASE-03','TEAM-03-03','TRAINEE','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0178','模拟员工0178','BASE-03','TEAM-03-03','TRAINEE','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0179','模拟员工0179','BASE-03','TEAM-03-03','TRAINEE','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0180','模拟员工0180','BASE-03','TEAM-03-03','TRAINEE','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0181','模拟员工0181','BASE-04','TEAM-04-01','MANAGER','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0182','模拟员工0182','BASE-04','TEAM-04-01','MANAGER','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0183','模拟员工0183','BASE-04','TEAM-04-01','MANAGER','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0184','模拟员工0184','BASE-04','TEAM-04-01','MANAGER','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0185','模拟员工0185','BASE-04','TEAM-04-01','MANAGER','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0186','模拟员工0186','BASE-04','TEAM-04-01','MANAGER','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0187','模拟员工0187','BASE-04','TEAM-04-01','MANAGER','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0188','模拟员工0188','BASE-04','TEAM-04-01','MANAGER','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0189','模拟员工0189','BASE-04','TEAM-04-01','CABIN','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0190','模拟员工0190','BASE-04','TEAM-04-01','CABIN','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0191','模拟员工0191','BASE-04','TEAM-04-01','CABIN','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0192','模拟员工0192','BASE-04','TEAM-04-01','CABIN','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0193','模拟员工0193','BASE-04','TEAM-04-01','CABIN','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0194','模拟员工0194','BASE-04','TEAM-04-01','CABIN','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0195','模拟员工0195','BASE-04','TEAM-04-01','CREW','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0196','模拟员工0196','BASE-04','TEAM-04-01','CREW','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0197','模拟员工0197','BASE-04','TEAM-04-01','CREW','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0198','模拟员工0198','BASE-04','TEAM-04-01','CREW','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0199','模拟员工0199','BASE-04','TEAM-04-01','CREW','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0200','模拟员工0200','BASE-04','TEAM-04-01','CREW','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0201','模拟员工0201','BASE-04','TEAM-04-02','CREW','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0202','模拟员工0202','BASE-04','TEAM-04-02','CREW','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0203','模拟员工0203','BASE-04','TEAM-04-02','CREW','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0204','模拟员工0204','BASE-04','TEAM-04-02','CREW','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0205','模拟员工0205','BASE-04','TEAM-04-02','CREW','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0206','模拟员工0206','BASE-04','TEAM-04-02','CREW','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0207','模拟员工0207','BASE-04','TEAM-04-02','CREW','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0208','模拟员工0208','BASE-04','TEAM-04-02','CREW','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0209','模拟员工0209','BASE-04','TEAM-04-02','CREW','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0210','模拟员工0210','BASE-04','TEAM-04-02','CREW','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0211','模拟员工0211','BASE-04','TEAM-04-02','CREW','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0212','模拟员工0212','BASE-04','TEAM-04-02','CREW','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0213','模拟员工0213','BASE-04','TEAM-04-02','CREW','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0214','模拟员工0214','BASE-04','TEAM-04-02','CREW','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0215','模拟员工0215','BASE-04','TEAM-04-02','CREW','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0216','模拟员工0216','BASE-04','TEAM-04-02','CREW','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0217','模拟员工0217','BASE-04','TEAM-04-02','CREW','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0218','模拟员工0218','BASE-04','TEAM-04-02','CREW','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0219','模拟员工0219','BASE-04','TEAM-04-02','CREW','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0220','模拟员工0220','BASE-04','TEAM-04-02','CREW','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0221','模拟员工0221','BASE-04','TEAM-04-03','CREW','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0222','模拟员工0222','BASE-04','TEAM-04-03','CREW','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0223','模拟员工0223','BASE-04','TEAM-04-03','CREW','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0224','模拟员工0224','BASE-04','TEAM-04-03','CREW','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0225','模拟员工0225','BASE-04','TEAM-04-03','PROBATION','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0226','模拟员工0226','BASE-04','TEAM-04-03','PROBATION','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0227','模拟员工0227','BASE-04','TEAM-04-03','PROBATION','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0228','模拟员工0228','BASE-04','TEAM-04-03','PROBATION','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0229','模拟员工0229','BASE-04','TEAM-04-03','PROBATION','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0230','模拟员工0230','BASE-04','TEAM-04-03','PROBATION','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0231','模拟员工0231','BASE-04','TEAM-04-03','PROBATION','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0232','模拟员工0232','BASE-04','TEAM-04-03','PROBATION','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0233','模拟员工0233','BASE-04','TEAM-04-03','PROBATION','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0234','模拟员工0234','BASE-04','TEAM-04-03','PROBATION','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0235','模拟员工0235','BASE-04','TEAM-04-03','TRAINEE','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0236','模拟员工0236','BASE-04','TEAM-04-03','TRAINEE','2020-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0237','模拟员工0237','BASE-04','TEAM-04-03','TRAINEE','2021-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0238','模拟员工0238','BASE-04','TEAM-04-03','TRAINEE','2022-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0239','模拟员工0239','BASE-04','TEAM-04-03','TRAINEE','2023-01-01','ACTIVE');

INSERT INTO `employees` (`employee_id`,`display_name`,`base_id`,`team_id`,`qualification`,`hire_date`,`status`) VALUES ('SIM-E0240','模拟员工0240','BASE-04','TEAM-04-03','TRAINEE','2020-01-01','ACTIVE');

CREATE TABLE IF NOT EXISTS `assignments` (
  `assignment_id` VARCHAR(300) NOT NULL,
  `employee_id` VARCHAR(300) NOT NULL,
  `home_base_id` VARCHAR(300) NOT NULL,
  `destination_base_id` VARCHAR(300) NOT NULL,
  `position_code` VARCHAR(300) NOT NULL,
  `start_at` VARCHAR(300) NOT NULL,
  `end_at` VARCHAR(300) NOT NULL,
  `status` VARCHAR(300) NOT NULL,
  PRIMARY KEY (`assignment_id`)
);

INSERT INTO `assignments` (`assignment_id`,`employee_id`,`home_base_id`,`destination_base_id`,`position_code`,`start_at`,`end_at`,`status`) VALUES ('AS-0001','SIM-E0001','BASE-01','BASE-02','MANAGER','2025-03-05T00:00:00+08:00','2025-03-09T23:59:59+08:00','APPROVED');

INSERT INTO `assignments` (`assignment_id`,`employee_id`,`home_base_id`,`destination_base_id`,`position_code`,`start_at`,`end_at`,`status`) VALUES ('AS-0002','SIM-E0002','BASE-01','BASE-02','MANAGER','2025-04-05T00:00:00+08:00','2025-04-09T23:59:59+08:00','APPROVED');

INSERT INTO `assignments` (`assignment_id`,`employee_id`,`home_base_id`,`destination_base_id`,`position_code`,`start_at`,`end_at`,`status`) VALUES ('AS-0003','SIM-E0003','BASE-01','BASE-02','MANAGER','2025-05-05T00:00:00+08:00','2025-05-09T23:59:59+08:00','APPROVED');

INSERT INTO `assignments` (`assignment_id`,`employee_id`,`home_base_id`,`destination_base_id`,`position_code`,`start_at`,`end_at`,`status`) VALUES ('AS-0004','SIM-E0004','BASE-01','BASE-02','MANAGER','2025-06-05T00:00:00+08:00','2025-06-09T23:59:59+08:00','APPROVED');

INSERT INTO `assignments` (`assignment_id`,`employee_id`,`home_base_id`,`destination_base_id`,`position_code`,`start_at`,`end_at`,`status`) VALUES ('AS-0005','SIM-E0005','BASE-01','BASE-02','MANAGER','2025-07-05T00:00:00+08:00','2025-07-09T23:59:59+08:00','APPROVED');

INSERT INTO `assignments` (`assignment_id`,`employee_id`,`home_base_id`,`destination_base_id`,`position_code`,`start_at`,`end_at`,`status`) VALUES ('AS-0006','SIM-E0006','BASE-01','BASE-02','MANAGER','2025-08-05T00:00:00+08:00','2025-08-09T23:59:59+08:00','APPROVED');

INSERT INTO `assignments` (`assignment_id`,`employee_id`,`home_base_id`,`destination_base_id`,`position_code`,`start_at`,`end_at`,`status`) VALUES ('AS-0007','SIM-E0007','BASE-01','BASE-02','MANAGER','2025-09-05T00:00:00+08:00','2025-09-09T23:59:59+08:00','APPROVED');

INSERT INTO `assignments` (`assignment_id`,`employee_id`,`home_base_id`,`destination_base_id`,`position_code`,`start_at`,`end_at`,`status`) VALUES ('AS-0008','SIM-E0008','BASE-01','BASE-02','MANAGER','2025-10-05T00:00:00+08:00','2025-10-09T23:59:59+08:00','APPROVED');

INSERT INTO `assignments` (`assignment_id`,`employee_id`,`home_base_id`,`destination_base_id`,`position_code`,`start_at`,`end_at`,`status`) VALUES ('AS-0009','SIM-E0009','BASE-01','BASE-02','CABIN','2025-11-05T00:00:00+08:00','2025-11-09T23:59:59+08:00','APPROVED');

INSERT INTO `assignments` (`assignment_id`,`employee_id`,`home_base_id`,`destination_base_id`,`position_code`,`start_at`,`end_at`,`status`) VALUES ('AS-0010','SIM-E0010','BASE-01','BASE-02','CABIN','2025-02-05T00:00:00+08:00','2025-02-09T23:59:59+08:00','APPROVED');

INSERT INTO `assignments` (`assignment_id`,`employee_id`,`home_base_id`,`destination_base_id`,`position_code`,`start_at`,`end_at`,`status`) VALUES ('AS-0011','SIM-E0011','BASE-01','BASE-02','CABIN','2025-03-05T00:00:00+08:00','2025-03-09T23:59:59+08:00','APPROVED');

INSERT INTO `assignments` (`assignment_id`,`employee_id`,`home_base_id`,`destination_base_id`,`position_code`,`start_at`,`end_at`,`status`) VALUES ('AS-0012','SIM-E0012','BASE-01','BASE-02','CABIN','2025-04-05T00:00:00+08:00','2025-04-09T23:59:59+08:00','APPROVED');

INSERT INTO `assignments` (`assignment_id`,`employee_id`,`home_base_id`,`destination_base_id`,`position_code`,`start_at`,`end_at`,`status`) VALUES ('AS-0013','SIM-E0013','BASE-01','BASE-02','CABIN','2025-05-05T00:00:00+08:00','2025-05-09T23:59:59+08:00','APPROVED');

INSERT INTO `assignments` (`assignment_id`,`employee_id`,`home_base_id`,`destination_base_id`,`position_code`,`start_at`,`end_at`,`status`) VALUES ('AS-0014','SIM-E0014','BASE-01','BASE-02','CABIN','2025-06-05T00:00:00+08:00','2025-06-09T23:59:59+08:00','APPROVED');

INSERT INTO `assignments` (`assignment_id`,`employee_id`,`home_base_id`,`destination_base_id`,`position_code`,`start_at`,`end_at`,`status`) VALUES ('AS-0015','SIM-E0015','BASE-01','BASE-02','CREW','2025-07-05T00:00:00+08:00','2025-07-09T23:59:59+08:00','APPROVED');

INSERT INTO `assignments` (`assignment_id`,`employee_id`,`home_base_id`,`destination_base_id`,`position_code`,`start_at`,`end_at`,`status`) VALUES ('AS-0016','SIM-E0016','BASE-01','BASE-02','CREW','2025-08-05T00:00:00+08:00','2025-08-09T23:59:59+08:00','APPROVED');

INSERT INTO `assignments` (`assignment_id`,`employee_id`,`home_base_id`,`destination_base_id`,`position_code`,`start_at`,`end_at`,`status`) VALUES ('AS-0017','SIM-E0017','BASE-01','BASE-02','CREW','2025-09-05T00:00:00+08:00','2025-09-09T23:59:59+08:00','APPROVED');

INSERT INTO `assignments` (`assignment_id`,`employee_id`,`home_base_id`,`destination_base_id`,`position_code`,`start_at`,`end_at`,`status`) VALUES ('AS-0018','SIM-E0018','BASE-01','BASE-02','CREW','2025-10-05T00:00:00+08:00','2025-10-09T23:59:59+08:00','APPROVED');

INSERT INTO `assignments` (`assignment_id`,`employee_id`,`home_base_id`,`destination_base_id`,`position_code`,`start_at`,`end_at`,`status`) VALUES ('AS-0019','SIM-E0019','BASE-01','BASE-02','CREW','2025-11-05T00:00:00+08:00','2025-11-09T23:59:59+08:00','APPROVED');

INSERT INTO `assignments` (`assignment_id`,`employee_id`,`home_base_id`,`destination_base_id`,`position_code`,`start_at`,`end_at`,`status`) VALUES ('AS-0020','SIM-E0020','BASE-01','BASE-02','CREW','2025-02-05T00:00:00+08:00','2025-02-09T23:59:59+08:00','APPROVED');

INSERT INTO `assignments` (`assignment_id`,`employee_id`,`home_base_id`,`destination_base_id`,`position_code`,`start_at`,`end_at`,`status`) VALUES ('AS-0021','SIM-E0021','BASE-01','BASE-02','CREW','2025-03-05T00:00:00+08:00','2025-03-09T23:59:59+08:00','APPROVED');

INSERT INTO `assignments` (`assignment_id`,`employee_id`,`home_base_id`,`destination_base_id`,`position_code`,`start_at`,`end_at`,`status`) VALUES ('AS-0022','SIM-E0022','BASE-01','BASE-02','CREW','2025-04-05T00:00:00+08:00','2025-04-09T23:59:59+08:00','APPROVED');

INSERT INTO `assignments` (`assignment_id`,`employee_id`,`home_base_id`,`destination_base_id`,`position_code`,`start_at`,`end_at`,`status`) VALUES ('AS-0023','SIM-E0023','BASE-01','BASE-02','CREW','2025-05-05T00:00:00+08:00','2025-05-09T23:59:59+08:00','APPROVED');

INSERT INTO `assignments` (`assignment_id`,`employee_id`,`home_base_id`,`destination_base_id`,`position_code`,`start_at`,`end_at`,`status`) VALUES ('AS-0024','SIM-E0024','BASE-01','BASE-02','CREW','2025-06-05T00:00:00+08:00','2025-06-09T23:59:59+08:00','APPROVED');

INSERT INTO `assignments` (`assignment_id`,`employee_id`,`home_base_id`,`destination_base_id`,`position_code`,`start_at`,`end_at`,`status`) VALUES ('AS-0025','SIM-E0025','BASE-01','BASE-02','CREW','2025-07-05T00:00:00+08:00','2025-07-09T23:59:59+08:00','APPROVED');

INSERT INTO `assignments` (`assignment_id`,`employee_id`,`home_base_id`,`destination_base_id`,`position_code`,`start_at`,`end_at`,`status`) VALUES ('AS-0026','SIM-E0026','BASE-01','BASE-02','CREW','2025-08-05T00:00:00+08:00','2025-08-09T23:59:59+08:00','APPROVED');

INSERT INTO `assignments` (`assignment_id`,`employee_id`,`home_base_id`,`destination_base_id`,`position_code`,`start_at`,`end_at`,`status`) VALUES ('AS-0027','SIM-E0027','BASE-01','BASE-02','CREW','2025-09-05T00:00:00+08:00','2025-09-09T23:59:59+08:00','APPROVED');

INSERT INTO `assignments` (`assignment_id`,`employee_id`,`home_base_id`,`destination_base_id`,`position_code`,`start_at`,`end_at`,`status`) VALUES ('AS-0028','SIM-E0028','BASE-01','BASE-02','CREW','2025-10-05T00:00:00+08:00','2025-10-09T23:59:59+08:00','APPROVED');

INSERT INTO `assignments` (`assignment_id`,`employee_id`,`home_base_id`,`destination_base_id`,`position_code`,`start_at`,`end_at`,`status`) VALUES ('AS-0029','SIM-E0029','BASE-01','BASE-02','CREW','2025-11-05T00:00:00+08:00','2025-11-09T23:59:59+08:00','APPROVED');

INSERT INTO `assignments` (`assignment_id`,`employee_id`,`home_base_id`,`destination_base_id`,`position_code`,`start_at`,`end_at`,`status`) VALUES ('AS-0030','SIM-E0030','BASE-01','BASE-02','CREW','2025-02-05T00:00:00+08:00','2025-02-09T23:59:59+08:00','APPROVED');

INSERT INTO `assignments` (`assignment_id`,`employee_id`,`home_base_id`,`destination_base_id`,`position_code`,`start_at`,`end_at`,`status`) VALUES ('AS-0031','SIM-E0031','BASE-01','BASE-02','CREW','2025-03-05T00:00:00+08:00','2025-03-09T23:59:59+08:00','APPROVED');

INSERT INTO `assignments` (`assignment_id`,`employee_id`,`home_base_id`,`destination_base_id`,`position_code`,`start_at`,`end_at`,`status`) VALUES ('AS-0032','SIM-E0032','BASE-01','BASE-02','CREW','2025-04-05T00:00:00+08:00','2025-04-09T23:59:59+08:00','APPROVED');

INSERT INTO `assignments` (`assignment_id`,`employee_id`,`home_base_id`,`destination_base_id`,`position_code`,`start_at`,`end_at`,`status`) VALUES ('AS-0033','SIM-E0033','BASE-01','BASE-02','CREW','2025-05-05T00:00:00+08:00','2025-05-09T23:59:59+08:00','APPROVED');

INSERT INTO `assignments` (`assignment_id`,`employee_id`,`home_base_id`,`destination_base_id`,`position_code`,`start_at`,`end_at`,`status`) VALUES ('AS-0034','SIM-E0034','BASE-01','BASE-02','CREW','2025-06-05T00:00:00+08:00','2025-06-09T23:59:59+08:00','APPROVED');

INSERT INTO `assignments` (`assignment_id`,`employee_id`,`home_base_id`,`destination_base_id`,`position_code`,`start_at`,`end_at`,`status`) VALUES ('AS-0035','SIM-E0035','BASE-01','BASE-02','CREW','2025-07-05T00:00:00+08:00','2025-07-09T23:59:59+08:00','APPROVED');

INSERT INTO `assignments` (`assignment_id`,`employee_id`,`home_base_id`,`destination_base_id`,`position_code`,`start_at`,`end_at`,`status`) VALUES ('AS-0036','SIM-E0036','BASE-01','BASE-02','CREW','2025-08-05T00:00:00+08:00','2025-08-09T23:59:59+08:00','APPROVED');

INSERT INTO `assignments` (`assignment_id`,`employee_id`,`home_base_id`,`destination_base_id`,`position_code`,`start_at`,`end_at`,`status`) VALUES ('AS-0037','SIM-E0037','BASE-01','BASE-02','CREW','2025-09-05T00:00:00+08:00','2025-09-09T23:59:59+08:00','APPROVED');

INSERT INTO `assignments` (`assignment_id`,`employee_id`,`home_base_id`,`destination_base_id`,`position_code`,`start_at`,`end_at`,`status`) VALUES ('AS-0038','SIM-E0038','BASE-01','BASE-02','CREW','2025-10-05T00:00:00+08:00','2025-10-09T23:59:59+08:00','APPROVED');

INSERT INTO `assignments` (`assignment_id`,`employee_id`,`home_base_id`,`destination_base_id`,`position_code`,`start_at`,`end_at`,`status`) VALUES ('AS-0039','SIM-E0039','BASE-01','BASE-02','CREW','2025-11-05T00:00:00+08:00','2025-11-09T23:59:59+08:00','APPROVED');

INSERT INTO `assignments` (`assignment_id`,`employee_id`,`home_base_id`,`destination_base_id`,`position_code`,`start_at`,`end_at`,`status`) VALUES ('AS-0040','SIM-E0040','BASE-01','BASE-02','CREW','2025-02-05T00:00:00+08:00','2025-02-09T23:59:59+08:00','APPROVED');

INSERT INTO `assignments` (`assignment_id`,`employee_id`,`home_base_id`,`destination_base_id`,`position_code`,`start_at`,`end_at`,`status`) VALUES ('AS-0041','SIM-E0041','BASE-01','BASE-02','CREW','2025-03-05T00:00:00+08:00','2025-03-09T23:59:59+08:00','APPROVED');

INSERT INTO `assignments` (`assignment_id`,`employee_id`,`home_base_id`,`destination_base_id`,`position_code`,`start_at`,`end_at`,`status`) VALUES ('AS-0042','SIM-E0042','BASE-01','BASE-02','CREW','2025-04-05T00:00:00+08:00','2025-04-09T23:59:59+08:00','APPROVED');

INSERT INTO `assignments` (`assignment_id`,`employee_id`,`home_base_id`,`destination_base_id`,`position_code`,`start_at`,`end_at`,`status`) VALUES ('AS-0043','SIM-E0043','BASE-01','BASE-02','CREW','2025-05-05T00:00:00+08:00','2025-05-09T23:59:59+08:00','APPROVED');

INSERT INTO `assignments` (`assignment_id`,`employee_id`,`home_base_id`,`destination_base_id`,`position_code`,`start_at`,`end_at`,`status`) VALUES ('AS-0044','SIM-E0044','BASE-01','BASE-02','CREW','2025-06-05T00:00:00+08:00','2025-06-09T23:59:59+08:00','APPROVED');

INSERT INTO `assignments` (`assignment_id`,`employee_id`,`home_base_id`,`destination_base_id`,`position_code`,`start_at`,`end_at`,`status`) VALUES ('AS-0045','SIM-E0045','BASE-01','BASE-02','PROBATION','2025-07-05T00:00:00+08:00','2025-07-09T23:59:59+08:00','APPROVED');

INSERT INTO `assignments` (`assignment_id`,`employee_id`,`home_base_id`,`destination_base_id`,`position_code`,`start_at`,`end_at`,`status`) VALUES ('AS-0046','SIM-E0046','BASE-01','BASE-02','PROBATION','2025-08-05T00:00:00+08:00','2025-08-09T23:59:59+08:00','APPROVED');

INSERT INTO `assignments` (`assignment_id`,`employee_id`,`home_base_id`,`destination_base_id`,`position_code`,`start_at`,`end_at`,`status`) VALUES ('AS-0047','SIM-E0047','BASE-01','BASE-02','PROBATION','2025-09-05T00:00:00+08:00','2025-09-09T23:59:59+08:00','APPROVED');

INSERT INTO `assignments` (`assignment_id`,`employee_id`,`home_base_id`,`destination_base_id`,`position_code`,`start_at`,`end_at`,`status`) VALUES ('AS-0048','SIM-E0048','BASE-01','BASE-02','PROBATION','2025-10-05T00:00:00+08:00','2025-10-09T23:59:59+08:00','APPROVED');

CREATE TABLE IF NOT EXISTS `attendance` (
  `attendance_id` VARCHAR(300) NOT NULL,
  `employee_id` VARCHAR(300) NOT NULL,
  `period_id` VARCHAR(300) NOT NULL,
  `duty_days` INTEGER NOT NULL,
  `absence_days` INTEGER NOT NULL,
  `flight_minutes` INTEGER NOT NULL,
  `flight_count` INTEGER NOT NULL,
  PRIMARY KEY (`attendance_id`)
);

CREATE UNIQUE INDEX ux_attendance_employee_period ON attendance(employee_id,period_id);

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0001','SIM-E0001','2025-01','24','0','3241','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0002','SIM-E0002','2025-01','16','0','4528','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0003','SIM-E0003','2025-01','24','0','2467','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0004','SIM-E0004','2025-01','20','0','3301','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0005','SIM-E0005','2025-01','16','0','4158','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0006','SIM-E0006','2025-01','21','1','5502','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0007','SIM-E0007','2025-01','16','0','3276','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0008','SIM-E0008','2025-01','23','0','5401','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0009','SIM-E0009','2025-01','22','0','4811','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0010','SIM-E0010','2025-01','16','0','2453','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0011','SIM-E0011','2025-01','21','0','3929','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0012','SIM-E0012','2025-01','21','0','5190','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0013','SIM-E0013','2025-01','20','0','5633','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0014','SIM-E0014','2025-01','21','0','5293','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0015','SIM-E0015','2025-01','19','2','3867','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0016','SIM-E0016','2025-01','22','0','3079','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0017','SIM-E0017','2025-01','23','0','4046','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0018','SIM-E0018','2025-01','24','0','5845','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0019','SIM-E0019','2025-01','16','0','4396','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0020','SIM-E0020','2025-01','19','0','5955','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0021','SIM-E0021','2025-01','17','0','4615','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0022','SIM-E0022','2025-01','17','3','4257','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0023','SIM-E0023','2025-01','19','0','5458','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0024','SIM-E0024','2025-01','17','0','5254','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0025','SIM-E0025','2025-01','21','0','5371','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0026','SIM-E0026','2025-01','20','0','3510','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0027','SIM-E0027','2025-01','23','0','4244','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0028','SIM-E0028','2025-01','17','0','2888','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0029','SIM-E0029','2025-01','19','0','2835','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0030','SIM-E0030','2025-01','17','0','3615','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0031','SIM-E0031','2025-01','22','0','5747','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0032','SIM-E0032','2025-01','21','0','5160','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0033','SIM-E0033','2025-01','22','0','5466','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0034','SIM-E0034','2025-01','18','0','4291','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0035','SIM-E0035','2025-01','16','0','5567','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0036','SIM-E0036','2025-01','16','2','5521','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0037','SIM-E0037','2025-01','19','0','4603','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0038','SIM-E0038','2025-01','21','3','5684','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0039','SIM-E0039','2025-01','17','0','3675','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0040','SIM-E0040','2025-01','19','0','3228','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0041','SIM-E0041','2025-01','22','0','5960','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0042','SIM-E0042','2025-01','24','0','4645','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0043','SIM-E0043','2025-01','17','1','5009','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0044','SIM-E0044','2025-01','23','0','3894','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0045','SIM-E0045','2025-01','22','0','5130','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0046','SIM-E0046','2025-01','20','0','5738','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0047','SIM-E0047','2025-01','24','0','5870','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0048','SIM-E0048','2025-01','23','0','4597','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0049','SIM-E0049','2025-01','20','0','5640','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0050','SIM-E0050','2025-01','21','0','2781','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0051','SIM-E0051','2025-01','23','0','5043','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0052','SIM-E0052','2025-01','24','0','3934','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0053','SIM-E0053','2025-01','21','0','5921','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0054','SIM-E0054','2025-01','22','0','5895','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0055','SIM-E0055','2025-01','21','0','4350','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0056','SIM-E0056','2025-01','23','0','4801','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0057','SIM-E0057','2025-01','23','0','3823','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0058','SIM-E0058','2025-01','16','0','3860','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0059','SIM-E0059','2025-01','17','0','5257','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0060','SIM-E0060','2025-01','16','0','4732','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0061','SIM-E0061','2025-01','22','2','2994','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0062','SIM-E0062','2025-01','16','3','4531','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0063','SIM-E0063','2025-01','19','1','4372','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0064','SIM-E0064','2025-01','20','0','3709','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0065','SIM-E0065','2025-01','19','0','2960','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0066','SIM-E0066','2025-01','21','0','2608','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0067','SIM-E0067','2025-01','23','1','3423','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0068','SIM-E0068','2025-01','24','0','3172','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0069','SIM-E0069','2025-01','19','0','5836','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0070','SIM-E0070','2025-01','17','0','5705','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0071','SIM-E0071','2025-01','21','0','3233','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0072','SIM-E0072','2025-01','24','0','3583','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0073','SIM-E0073','2025-01','23','0','5279','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0074','SIM-E0074','2025-01','23','0','4225','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0075','SIM-E0075','2025-01','20','2','3078','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0076','SIM-E0076','2025-01','16','0','2452','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0077','SIM-E0077','2025-01','24','0','4110','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0078','SIM-E0078','2025-01','23','0','4140','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0079','SIM-E0079','2025-01','19','0','5225','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0080','SIM-E0080','2025-01','20','0','5714','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0081','SIM-E0081','2025-01','23','0','5117','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0082','SIM-E0082','2025-01','16','0','4233','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0083','SIM-E0083','2025-01','20','0','4772','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0084','SIM-E0084','2025-01','23','0','5261','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0085','SIM-E0085','2025-01','23','0','3477','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0086','SIM-E0086','2025-01','19','0','5955','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0087','SIM-E0087','2025-01','22','0','3077','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0088','SIM-E0088','2025-01','17','0','5509','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0089','SIM-E0089','2025-01','16','0','5593','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0090','SIM-E0090','2025-01','19','0','4478','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0091','SIM-E0091','2025-01','17','0','3024','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0092','SIM-E0092','2025-01','16','0','5462','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0093','SIM-E0093','2025-01','24','2','5243','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0094','SIM-E0094','2025-01','21','0','5348','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0095','SIM-E0095','2025-01','17','3','5754','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0096','SIM-E0096','2025-01','18','0','5166','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0097','SIM-E0097','2025-01','21','0','4061','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0098','SIM-E0098','2025-01','21','0','3257','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0099','SIM-E0099','2025-01','20','0','3729','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0100','SIM-E0100','2025-01','16','0','5139','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0101','SIM-E0101','2025-01','16','0','3490','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0102','SIM-E0102','2025-01','19','0','4615','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0103','SIM-E0103','2025-01','19','0','3211','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0104','SIM-E0104','2025-01','19','2','2536','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0105','SIM-E0105','2025-01','24','0','5621','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0106','SIM-E0106','2025-01','20','0','2546','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0107','SIM-E0107','2025-01','24','0','5061','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0108','SIM-E0108','2025-01','16','2','4967','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0109','SIM-E0109','2025-01','22','0','5986','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0110','SIM-E0110','2025-01','16','0','2625','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0111','SIM-E0111','2025-01','20','0','5325','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0112','SIM-E0112','2025-01','22','0','2949','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0113','SIM-E0113','2025-01','24','0','2403','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0114','SIM-E0114','2025-01','16','2','4805','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0115','SIM-E0115','2025-01','19','3','5221','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0116','SIM-E0116','2025-01','24','0','5007','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0117','SIM-E0117','2025-01','23','0','2741','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0118','SIM-E0118','2025-01','17','3','4407','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0119','SIM-E0119','2025-01','20','0','2450','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0120','SIM-E0120','2025-01','22','0','4459','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0121','SIM-E0121','2025-01','18','0','2588','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0122','SIM-E0122','2025-01','23','0','5272','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0123','SIM-E0123','2025-01','23','0','5017','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0124','SIM-E0124','2025-01','17','1','3599','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0125','SIM-E0125','2025-01','21','0','5786','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0126','SIM-E0126','2025-01','19','1','4886','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0127','SIM-E0127','2025-01','18','0','5773','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0128','SIM-E0128','2025-01','17','0','3716','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0129','SIM-E0129','2025-01','19','0','3103','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0130','SIM-E0130','2025-01','24','0','3456','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0131','SIM-E0131','2025-01','22','0','4988','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0132','SIM-E0132','2025-01','21','2','2606','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0133','SIM-E0133','2025-01','24','0','3205','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0134','SIM-E0134','2025-01','19','0','4969','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0135','SIM-E0135','2025-01','20','0','2656','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0136','SIM-E0136','2025-01','22','0','3873','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0137','SIM-E0137','2025-01','24','2','4344','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0138','SIM-E0138','2025-01','20','0','3006','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0139','SIM-E0139','2025-01','16','0','2957','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0140','SIM-E0140','2025-01','18','0','3484','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0141','SIM-E0141','2025-01','18','0','3355','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0142','SIM-E0142','2025-01','18','0','5637','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0143','SIM-E0143','2025-01','24','0','3638','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0144','SIM-E0144','2025-01','24','0','5166','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0145','SIM-E0145','2025-01','21','0','3086','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0146','SIM-E0146','2025-01','19','0','4958','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0147','SIM-E0147','2025-01','22','0','2480','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0148','SIM-E0148','2025-01','17','0','2876','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0149','SIM-E0149','2025-01','16','0','3034','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0150','SIM-E0150','2025-01','22','0','5154','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0151','SIM-E0151','2025-01','20','2','2895','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0152','SIM-E0152','2025-01','24','0','3806','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0153','SIM-E0153','2025-01','18','0','4351','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0154','SIM-E0154','2025-01','21','3','3300','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0155','SIM-E0155','2025-01','17','0','3666','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0156','SIM-E0156','2025-01','16','0','5724','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0157','SIM-E0157','2025-01','22','0','5904','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0158','SIM-E0158','2025-01','21','3','5144','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0159','SIM-E0159','2025-01','23','0','5264','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0160','SIM-E0160','2025-01','21','0','3044','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0161','SIM-E0161','2025-01','19','0','3953','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0162','SIM-E0162','2025-01','21','3','3753','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0163','SIM-E0163','2025-01','17','1','3968','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0164','SIM-E0164','2025-01','18','0','5074','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0165','SIM-E0165','2025-01','23','2','2819','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0166','SIM-E0166','2025-01','20','0','4996','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0167','SIM-E0167','2025-01','17','0','5844','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0168','SIM-E0168','2025-01','21','0','3065','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0169','SIM-E0169','2025-01','16','0','4891','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0170','SIM-E0170','2025-01','24','0','4893','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0171','SIM-E0171','2025-01','19','0','5578','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0172','SIM-E0172','2025-01','23','0','3558','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0173','SIM-E0173','2025-01','20','3','2566','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0174','SIM-E0174','2025-01','22','0','4038','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0175','SIM-E0175','2025-01','20','2','5681','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0176','SIM-E0176','2025-01','20','0','5260','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0177','SIM-E0177','2025-01','23','0','4769','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0178','SIM-E0178','2025-01','20','2','4549','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0179','SIM-E0179','2025-01','24','0','4113','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0180','SIM-E0180','2025-01','19','0','3753','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0181','SIM-E0181','2025-01','18','0','2420','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0182','SIM-E0182','2025-01','21','0','5133','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0183','SIM-E0183','2025-01','18','0','5473','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0184','SIM-E0184','2025-01','21','0','5548','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0185','SIM-E0185','2025-01','16','0','3627','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0186','SIM-E0186','2025-01','21','0','2458','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0187','SIM-E0187','2025-01','17','2','2977','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0188','SIM-E0188','2025-01','23','0','5448','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0189','SIM-E0189','2025-01','17','0','5488','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0190','SIM-E0190','2025-01','20','0','5866','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0191','SIM-E0191','2025-01','24','0','2694','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0192','SIM-E0192','2025-01','22','0','5244','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0193','SIM-E0193','2025-01','17','0','3225','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0194','SIM-E0194','2025-01','17','0','4591','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0195','SIM-E0195','2025-01','23','0','4175','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0196','SIM-E0196','2025-01','23','0','2450','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0197','SIM-E0197','2025-01','21','0','3797','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0198','SIM-E0198','2025-01','19','0','2768','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0199','SIM-E0199','2025-01','23','1','4806','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0200','SIM-E0200','2025-01','20','0','4142','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0201','SIM-E0201','2025-01','24','0','3791','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0202','SIM-E0202','2025-01','19','3','3874','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0203','SIM-E0203','2025-01','22','0','5123','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0204','SIM-E0204','2025-01','24','0','3270','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0205','SIM-E0205','2025-01','21','0','5195','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0206','SIM-E0206','2025-01','24','3','5240','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0207','SIM-E0207','2025-01','23','0','4092','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0208','SIM-E0208','2025-01','21','0','4282','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0209','SIM-E0209','2025-01','22','0','3342','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0210','SIM-E0210','2025-01','23','0','2585','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0211','SIM-E0211','2025-01','20','2','3875','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0212','SIM-E0212','2025-01','19','0','5208','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0213','SIM-E0213','2025-01','19','0','2481','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0214','SIM-E0214','2025-01','21','0','4783','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0215','SIM-E0215','2025-01','22','0','2611','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0216','SIM-E0216','2025-01','17','0','3758','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0217','SIM-E0217','2025-01','23','0','3671','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0218','SIM-E0218','2025-01','20','0','2920','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0219','SIM-E0219','2025-01','22','1','4474','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0220','SIM-E0220','2025-01','22','0','2953','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0221','SIM-E0221','2025-01','21','0','4064','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0222','SIM-E0222','2025-01','18','0','4517','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0223','SIM-E0223','2025-01','19','0','4442','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0224','SIM-E0224','2025-01','24','0','3049','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0225','SIM-E0225','2025-01','23','0','3151','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0226','SIM-E0226','2025-01','17','0','2604','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0227','SIM-E0227','2025-01','19','0','4957','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0228','SIM-E0228','2025-01','18','2','3429','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0229','SIM-E0229','2025-01','20','0','5037','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0230','SIM-E0230','2025-01','18','0','4529','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0231','SIM-E0231','2025-01','23','0','2471','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0232','SIM-E0232','2025-01','19','0','2678','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0233','SIM-E0233','2025-01','20','0','5348','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0234','SIM-E0234','2025-01','22','0','4041','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0235','SIM-E0235','2025-01','21','0','4227','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0236','SIM-E0236','2025-01','23','0','5461','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0237','SIM-E0237','2025-01','18','1','5270','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0238','SIM-E0238','2025-01','18','3','5439','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0239','SIM-E0239','2025-01','24','0','3195','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-01-0240','SIM-E0240','2025-01','16','0','4644','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0001','SIM-E0001','2025-02','24','3','4936','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0002','SIM-E0002','2025-02','17','0','3824','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0003','SIM-E0003','2025-02','17','0','3781','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0004','SIM-E0004','2025-02','21','0','3983','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0005','SIM-E0005','2025-02','17','3','5074','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0006','SIM-E0006','2025-02','22','2','4565','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0007','SIM-E0007','2025-02','17','1','4412','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0008','SIM-E0008','2025-02','20','0','2468','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0009','SIM-E0009','2025-02','21','0','5879','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0010','SIM-E0010','2025-02','24','0','4407','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0011','SIM-E0011','2025-02','20','0','3183','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0012','SIM-E0012','2025-02','22','0','4790','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0013','SIM-E0013','2025-02','16','3','3810','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0014','SIM-E0014','2025-02','22','0','4216','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0015','SIM-E0015','2025-02','22','0','4149','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0016','SIM-E0016','2025-02','23','3','3722','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0017','SIM-E0017','2025-02','16','0','4194','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0018','SIM-E0018','2025-02','19','0','2502','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0019','SIM-E0019','2025-02','23','1','4755','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0020','SIM-E0020','2025-02','21','0','2780','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0021','SIM-E0021','2025-02','18','0','5872','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0022','SIM-E0022','2025-02','24','2','3693','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0023','SIM-E0023','2025-02','22','0','3164','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0024','SIM-E0024','2025-02','17','3','2662','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0025','SIM-E0025','2025-02','19','0','3221','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0026','SIM-E0026','2025-02','19','0','5927','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0027','SIM-E0027','2025-02','23','0','3369','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0028','SIM-E0028','2025-02','24','0','5915','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0029','SIM-E0029','2025-02','23','0','5449','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0030','SIM-E0030','2025-02','21','0','2980','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0031','SIM-E0031','2025-02','20','0','2482','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0032','SIM-E0032','2025-02','17','3','3933','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0033','SIM-E0033','2025-02','21','0','4083','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0034','SIM-E0034','2025-02','24','0','5704','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0035','SIM-E0035','2025-02','17','2','3165','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0036','SIM-E0036','2025-02','17','0','4951','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0037','SIM-E0037','2025-02','22','3','2705','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0038','SIM-E0038','2025-02','21','0','2436','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0039','SIM-E0039','2025-02','19','0','2736','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0040','SIM-E0040','2025-02','21','0','5932','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0041','SIM-E0041','2025-02','17','0','5233','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0042','SIM-E0042','2025-02','21','0','4759','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0043','SIM-E0043','2025-02','19','2','5488','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0044','SIM-E0044','2025-02','21','0','5625','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0045','SIM-E0045','2025-02','23','0','5099','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0046','SIM-E0046','2025-02','24','1','4996','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0047','SIM-E0047','2025-02','21','0','2504','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0048','SIM-E0048','2025-02','18','0','4680','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0049','SIM-E0049','2025-02','19','0','4505','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0050','SIM-E0050','2025-02','22','0','5903','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0051','SIM-E0051','2025-02','19','0','4580','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0052','SIM-E0052','2025-02','19','0','2487','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0053','SIM-E0053','2025-02','22','0','2978','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0054','SIM-E0054','2025-02','16','0','4601','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0055','SIM-E0055','2025-02','19','0','3405','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0056','SIM-E0056','2025-02','23','2','4691','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0057','SIM-E0057','2025-02','24','0','2482','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0058','SIM-E0058','2025-02','18','0','3754','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0059','SIM-E0059','2025-02','24','0','2416','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0060','SIM-E0060','2025-02','20','0','5857','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0061','SIM-E0061','2025-02','24','0','5610','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0062','SIM-E0062','2025-02','22','0','4978','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0063','SIM-E0063','2025-02','20','0','4213','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0064','SIM-E0064','2025-02','17','0','3825','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0065','SIM-E0065','2025-02','22','0','2580','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0066','SIM-E0066','2025-02','18','0','4516','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0067','SIM-E0067','2025-02','22','0','2670','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0068','SIM-E0068','2025-02','19','1','5480','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0069','SIM-E0069','2025-02','22','0','5735','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0070','SIM-E0070','2025-02','18','0','5206','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0071','SIM-E0071','2025-02','20','0','2619','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0072','SIM-E0072','2025-02','18','0','3008','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0073','SIM-E0073','2025-02','16','0','5784','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0074','SIM-E0074','2025-02','22','0','5657','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0075','SIM-E0075','2025-02','17','0','3103','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0076','SIM-E0076','2025-02','21','0','2767','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0077','SIM-E0077','2025-02','24','2','3802','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0078','SIM-E0078','2025-02','18','0','2946','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0079','SIM-E0079','2025-02','17','0','3523','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0080','SIM-E0080','2025-02','21','0','3124','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0081','SIM-E0081','2025-02','18','0','4376','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0082','SIM-E0082','2025-02','18','0','2784','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0083','SIM-E0083','2025-02','24','0','2564','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0084','SIM-E0084','2025-02','16','2','5995','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0085','SIM-E0085','2025-02','24','0','3425','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0086','SIM-E0086','2025-02','22','0','2904','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0087','SIM-E0087','2025-02','23','1','4187','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0088','SIM-E0088','2025-02','24','2','3243','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0089','SIM-E0089','2025-02','20','1','3457','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0090','SIM-E0090','2025-02','17','0','4543','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0091','SIM-E0091','2025-02','18','0','5636','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0092','SIM-E0092','2025-02','16','0','4112','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0093','SIM-E0093','2025-02','19','0','5648','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0094','SIM-E0094','2025-02','24','0','3247','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0095','SIM-E0095','2025-02','16','2','5669','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0096','SIM-E0096','2025-02','23','0','2535','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0097','SIM-E0097','2025-02','18','1','2459','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0098','SIM-E0098','2025-02','17','0','3572','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0099','SIM-E0099','2025-02','16','0','5536','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0100','SIM-E0100','2025-02','20','0','3646','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0101','SIM-E0101','2025-02','22','3','5607','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0102','SIM-E0102','2025-02','21','0','2615','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0103','SIM-E0103','2025-02','24','0','3241','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0104','SIM-E0104','2025-02','17','0','3073','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0105','SIM-E0105','2025-02','20','2','4334','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0106','SIM-E0106','2025-02','17','0','4452','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0107','SIM-E0107','2025-02','20','0','5365','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0108','SIM-E0108','2025-02','17','0','3608','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0109','SIM-E0109','2025-02','22','0','3703','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0110','SIM-E0110','2025-02','24','0','4925','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0111','SIM-E0111','2025-02','23','0','3913','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0112','SIM-E0112','2025-02','23','0','5490','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0113','SIM-E0113','2025-02','23','1','2901','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0114','SIM-E0114','2025-02','19','0','3210','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0115','SIM-E0115','2025-02','20','0','4035','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0116','SIM-E0116','2025-02','16','2','4273','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0117','SIM-E0117','2025-02','19','0','5353','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0118','SIM-E0118','2025-02','16','0','3566','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0119','SIM-E0119','2025-02','16','0','3936','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0120','SIM-E0120','2025-02','19','0','3047','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0121','SIM-E0121','2025-02','17','0','5600','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0122','SIM-E0122','2025-02','24','0','5211','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0123','SIM-E0123','2025-02','24','0','4447','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0124','SIM-E0124','2025-02','20','0','4524','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0125','SIM-E0125','2025-02','18','0','4914','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0126','SIM-E0126','2025-02','21','0','4130','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0127','SIM-E0127','2025-02','24','0','2450','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0128','SIM-E0128','2025-02','23','0','2951','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0129','SIM-E0129','2025-02','23','0','5353','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0130','SIM-E0130','2025-02','20','0','4957','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0131','SIM-E0131','2025-02','16','0','5281','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0132','SIM-E0132','2025-02','17','0','3806','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0133','SIM-E0133','2025-02','20','0','5445','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0134','SIM-E0134','2025-02','16','0','3459','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0135','SIM-E0135','2025-02','20','0','2577','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0136','SIM-E0136','2025-02','23','0','3492','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0137','SIM-E0137','2025-02','18','0','4003','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0138','SIM-E0138','2025-02','23','3','3337','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0139','SIM-E0139','2025-02','20','0','4724','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0140','SIM-E0140','2025-02','17','0','3139','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0141','SIM-E0141','2025-02','18','0','5552','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0142','SIM-E0142','2025-02','18','2','3214','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0143','SIM-E0143','2025-02','20','0','4737','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0144','SIM-E0144','2025-02','23','0','3917','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0145','SIM-E0145','2025-02','24','0','5473','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0146','SIM-E0146','2025-02','19','0','2833','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0147','SIM-E0147','2025-02','23','0','4770','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0148','SIM-E0148','2025-02','23','0','5227','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0149','SIM-E0149','2025-02','23','0','3458','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0150','SIM-E0150','2025-02','18','0','5906','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0151','SIM-E0151','2025-02','16','0','3846','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0152','SIM-E0152','2025-02','21','3','5083','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0153','SIM-E0153','2025-02','16','0','3489','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0154','SIM-E0154','2025-02','18','3','5230','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0155','SIM-E0155','2025-02','22','0','3222','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0156','SIM-E0156','2025-02','22','0','5128','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0157','SIM-E0157','2025-02','20','1','5236','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0158','SIM-E0158','2025-02','16','0','5593','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0159','SIM-E0159','2025-02','20','0','4012','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0160','SIM-E0160','2025-02','18','0','2739','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0161','SIM-E0161','2025-02','20','0','2769','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0162','SIM-E0162','2025-02','23','0','4531','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0163','SIM-E0163','2025-02','16','0','4209','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0164','SIM-E0164','2025-02','19','0','3759','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0165','SIM-E0165','2025-02','22','3','3023','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0166','SIM-E0166','2025-02','22','1','4561','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0167','SIM-E0167','2025-02','24','0','5659','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0168','SIM-E0168','2025-02','16','0','2820','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0169','SIM-E0169','2025-02','22','2','3944','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0170','SIM-E0170','2025-02','24','0','3814','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0171','SIM-E0171','2025-02','17','0','4456','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0172','SIM-E0172','2025-02','19','0','4331','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0173','SIM-E0173','2025-02','22','0','4612','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0174','SIM-E0174','2025-02','21','0','2469','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0175','SIM-E0175','2025-02','17','1','2943','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0176','SIM-E0176','2025-02','20','2','4166','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0177','SIM-E0177','2025-02','20','0','4306','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0178','SIM-E0178','2025-02','20','0','5142','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0179','SIM-E0179','2025-02','17','0','3898','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0180','SIM-E0180','2025-02','17','0','2820','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0181','SIM-E0181','2025-02','17','0','4310','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0182','SIM-E0182','2025-02','20','0','5769','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0183','SIM-E0183','2025-02','19','0','5392','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0184','SIM-E0184','2025-02','18','0','4798','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0185','SIM-E0185','2025-02','19','0','3782','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0186','SIM-E0186','2025-02','20','0','2718','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0187','SIM-E0187','2025-02','18','0','4497','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0188','SIM-E0188','2025-02','16','0','5737','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0189','SIM-E0189','2025-02','20','0','2417','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0190','SIM-E0190','2025-02','20','0','4845','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0191','SIM-E0191','2025-02','23','0','4906','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0192','SIM-E0192','2025-02','17','0','2419','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0193','SIM-E0193','2025-02','16','0','4031','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0194','SIM-E0194','2025-02','23','2','5779','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0195','SIM-E0195','2025-02','20','0','3486','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0196','SIM-E0196','2025-02','19','0','2962','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0197','SIM-E0197','2025-02','17','0','4199','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0198','SIM-E0198','2025-02','23','0','2670','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0199','SIM-E0199','2025-02','16','0','5213','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0200','SIM-E0200','2025-02','16','0','5447','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0201','SIM-E0201','2025-02','16','2','4216','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0202','SIM-E0202','2025-02','24','0','2804','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0203','SIM-E0203','2025-02','16','1','3676','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0204','SIM-E0204','2025-02','17','0','3636','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0205','SIM-E0205','2025-02','18','0','3767','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0206','SIM-E0206','2025-02','21','0','5746','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0207','SIM-E0207','2025-02','19','2','5145','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0208','SIM-E0208','2025-02','18','0','2688','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0209','SIM-E0209','2025-02','22','0','2691','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0210','SIM-E0210','2025-02','22','0','5524','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0211','SIM-E0211','2025-02','20','3','3460','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0212','SIM-E0212','2025-02','18','0','4789','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0213','SIM-E0213','2025-02','24','0','2456','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0214','SIM-E0214','2025-02','22','0','3317','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0215','SIM-E0215','2025-02','21','0','3010','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0216','SIM-E0216','2025-02','22','0','3531','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0217','SIM-E0217','2025-02','17','0','4626','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0218','SIM-E0218','2025-02','18','0','5326','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0219','SIM-E0219','2025-02','17','0','5468','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0220','SIM-E0220','2025-02','16','0','4851','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0221','SIM-E0221','2025-02','21','1','5722','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0222','SIM-E0222','2025-02','19','0','5463','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0223','SIM-E0223','2025-02','20','0','3227','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0224','SIM-E0224','2025-02','18','0','4683','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0225','SIM-E0225','2025-02','20','0','2893','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0226','SIM-E0226','2025-02','19','0','4322','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0227','SIM-E0227','2025-02','24','0','5022','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0228','SIM-E0228','2025-02','22','0','3861','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0229','SIM-E0229','2025-02','21','0','3702','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0230','SIM-E0230','2025-02','20','0','5333','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0231','SIM-E0231','2025-02','19','1','5081','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0232','SIM-E0232','2025-02','17','3','2778','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0233','SIM-E0233','2025-02','17','0','5946','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0234','SIM-E0234','2025-02','24','0','5485','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0235','SIM-E0235','2025-02','18','0','2596','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0236','SIM-E0236','2025-02','19','0','2516','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0237','SIM-E0237','2025-02','20','0','3401','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0238','SIM-E0238','2025-02','21','0','4222','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0239','SIM-E0239','2025-02','16','0','5027','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-02-0240','SIM-E0240','2025-02','16','0','3168','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0001','SIM-E0001','2025-03','19','0','4071','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0002','SIM-E0002','2025-03','16','0','5231','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0003','SIM-E0003','2025-03','21','0','3678','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0004','SIM-E0004','2025-03','23','0','4833','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0005','SIM-E0005','2025-03','20','0','5385','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0006','SIM-E0006','2025-03','23','0','2590','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0007','SIM-E0007','2025-03','20','0','5731','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0008','SIM-E0008','2025-03','19','0','4094','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0009','SIM-E0009','2025-03','17','0','5469','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0010','SIM-E0010','2025-03','17','0','4052','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0011','SIM-E0011','2025-03','19','0','2503','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0012','SIM-E0012','2025-03','19','0','2485','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0013','SIM-E0013','2025-03','21','0','4314','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0014','SIM-E0014','2025-03','22','2','2431','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0015','SIM-E0015','2025-03','20','0','3522','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0016','SIM-E0016','2025-03','23','0','3457','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0017','SIM-E0017','2025-03','21','0','4684','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0018','SIM-E0018','2025-03','21','0','3938','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0019','SIM-E0019','2025-03','17','0','3853','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0020','SIM-E0020','2025-03','16','0','5098','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0021','SIM-E0021','2025-03','23','0','2522','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0022','SIM-E0022','2025-03','20','0','5350','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0023','SIM-E0023','2025-03','16','0','5308','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0024','SIM-E0024','2025-03','20','0','5770','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0025','SIM-E0025','2025-03','16','1','5470','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0026','SIM-E0026','2025-03','19','0','2924','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0027','SIM-E0027','2025-03','17','0','4633','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0028','SIM-E0028','2025-03','19','0','5650','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0029','SIM-E0029','2025-03','21','0','4466','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0030','SIM-E0030','2025-03','16','0','3881','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0031','SIM-E0031','2025-03','20','0','4992','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0032','SIM-E0032','2025-03','17','0','3117','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0033','SIM-E0033','2025-03','17','0','4403','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0034','SIM-E0034','2025-03','19','0','3654','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0035','SIM-E0035','2025-03','17','0','4798','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0036','SIM-E0036','2025-03','17','0','4431','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0037','SIM-E0037','2025-03','23','0','2711','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0038','SIM-E0038','2025-03','19','0','2760','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0039','SIM-E0039','2025-03','21','0','5113','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0040','SIM-E0040','2025-03','19','0','2971','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0041','SIM-E0041','2025-03','21','0','5839','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0042','SIM-E0042','2025-03','17','0','2742','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0043','SIM-E0043','2025-03','23','0','5821','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0044','SIM-E0044','2025-03','16','0','4854','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0045','SIM-E0045','2025-03','22','0','5865','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0046','SIM-E0046','2025-03','21','0','2403','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0047','SIM-E0047','2025-03','21','0','4431','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0048','SIM-E0048','2025-03','23','2','5944','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0049','SIM-E0049','2025-03','20','0','4786','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0050','SIM-E0050','2025-03','20','0','3368','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0051','SIM-E0051','2025-03','23','0','5037','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0052','SIM-E0052','2025-03','23','0','2540','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0053','SIM-E0053','2025-03','17','0','2693','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0054','SIM-E0054','2025-03','20','0','4871','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0055','SIM-E0055','2025-03','18','0','5564','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0056','SIM-E0056','2025-03','24','0','5777','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0057','SIM-E0057','2025-03','17','0','5207','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0058','SIM-E0058','2025-03','17','1','3892','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0059','SIM-E0059','2025-03','24','2','4228','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0060','SIM-E0060','2025-03','18','0','3843','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0061','SIM-E0061','2025-03','23','0','4136','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0062','SIM-E0062','2025-03','20','0','4939','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0063','SIM-E0063','2025-03','19','1','5853','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0064','SIM-E0064','2025-03','21','3','3518','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0065','SIM-E0065','2025-03','16','1','2660','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0066','SIM-E0066','2025-03','21','0','4318','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0067','SIM-E0067','2025-03','22','0','5310','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0068','SIM-E0068','2025-03','18','0','5168','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0069','SIM-E0069','2025-03','17','2','3141','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0070','SIM-E0070','2025-03','19','0','4477','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0071','SIM-E0071','2025-03','16','1','4839','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0072','SIM-E0072','2025-03','23','0','4600','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0073','SIM-E0073','2025-03','19','0','3648','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0074','SIM-E0074','2025-03','20','0','4356','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0075','SIM-E0075','2025-03','16','0','4509','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0076','SIM-E0076','2025-03','23','0','4841','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0077','SIM-E0077','2025-03','18','0','4857','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0078','SIM-E0078','2025-03','24','0','3294','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0079','SIM-E0079','2025-03','23','2','5921','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0080','SIM-E0080','2025-03','18','0','2761','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0081','SIM-E0081','2025-03','22','0','3372','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0082','SIM-E0082','2025-03','22','0','2773','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0083','SIM-E0083','2025-03','21','0','4303','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0084','SIM-E0084','2025-03','17','0','4803','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0085','SIM-E0085','2025-03','17','0','4541','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0086','SIM-E0086','2025-03','16','0','5612','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0087','SIM-E0087','2025-03','17','0','4625','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0088','SIM-E0088','2025-03','19','0','3555','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0089','SIM-E0089','2025-03','19','0','4513','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0090','SIM-E0090','2025-03','24','0','3382','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0091','SIM-E0091','2025-03','22','0','5331','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0092','SIM-E0092','2025-03','21','0','5166','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0093','SIM-E0093','2025-03','23','1','3495','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0094','SIM-E0094','2025-03','18','0','2402','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0095','SIM-E0095','2025-03','20','0','4081','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0096','SIM-E0096','2025-03','16','3','4804','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0097','SIM-E0097','2025-03','23','0','5645','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0098','SIM-E0098','2025-03','19','0','5010','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0099','SIM-E0099','2025-03','16','0','4881','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0100','SIM-E0100','2025-03','18','0','2923','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0101','SIM-E0101','2025-03','21','0','3601','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0102','SIM-E0102','2025-03','22','0','5275','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0103','SIM-E0103','2025-03','17','0','3278','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0104','SIM-E0104','2025-03','19','0','2441','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0105','SIM-E0105','2025-03','21','0','4283','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0106','SIM-E0106','2025-03','22','0','5652','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0107','SIM-E0107','2025-03','19','0','2926','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0108','SIM-E0108','2025-03','19','0','3527','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0109','SIM-E0109','2025-03','22','2','4175','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0110','SIM-E0110','2025-03','23','0','4492','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0111','SIM-E0111','2025-03','24','0','3049','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0112','SIM-E0112','2025-03','18','0','3366','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0113','SIM-E0113','2025-03','21','0','5874','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0114','SIM-E0114','2025-03','22','0','3405','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0115','SIM-E0115','2025-03','24','0','5138','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0116','SIM-E0116','2025-03','16','0','2828','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0117','SIM-E0117','2025-03','24','0','5817','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0118','SIM-E0118','2025-03','24','0','3469','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0119','SIM-E0119','2025-03','16','0','4669','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0120','SIM-E0120','2025-03','19','0','3986','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0121','SIM-E0121','2025-03','16','0','3785','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0122','SIM-E0122','2025-03','21','3','2460','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0123','SIM-E0123','2025-03','21','0','3015','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0124','SIM-E0124','2025-03','22','0','5304','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0125','SIM-E0125','2025-03','19','0','4222','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0126','SIM-E0126','2025-03','17','0','4302','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0127','SIM-E0127','2025-03','24','0','3146','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0128','SIM-E0128','2025-03','16','3','4290','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0129','SIM-E0129','2025-03','24','0','4384','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0130','SIM-E0130','2025-03','20','0','3484','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0131','SIM-E0131','2025-03','16','0','4399','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0132','SIM-E0132','2025-03','19','0','2969','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0133','SIM-E0133','2025-03','18','0','4730','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0134','SIM-E0134','2025-03','23','0','4409','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0135','SIM-E0135','2025-03','19','2','3685','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0136','SIM-E0136','2025-03','21','0','3988','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0137','SIM-E0137','2025-03','19','0','5103','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0138','SIM-E0138','2025-03','24','0','5722','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0139','SIM-E0139','2025-03','20','0','5646','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0140','SIM-E0140','2025-03','18','0','2417','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0141','SIM-E0141','2025-03','22','0','2768','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0142','SIM-E0142','2025-03','18','0','5838','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0143','SIM-E0143','2025-03','23','0','2995','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0144','SIM-E0144','2025-03','21','0','4327','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0145','SIM-E0145','2025-03','22','0','3339','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0146','SIM-E0146','2025-03','23','0','2642','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0147','SIM-E0147','2025-03','17','0','5867','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0148','SIM-E0148','2025-03','17','0','4162','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0149','SIM-E0149','2025-03','20','0','3255','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0150','SIM-E0150','2025-03','17','0','5963','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0151','SIM-E0151','2025-03','19','0','2978','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0152','SIM-E0152','2025-03','16','0','3059','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0153','SIM-E0153','2025-03','19','3','5689','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0154','SIM-E0154','2025-03','22','0','3391','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0155','SIM-E0155','2025-03','21','0','3760','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0156','SIM-E0156','2025-03','23','0','3012','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0157','SIM-E0157','2025-03','24','1','2808','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0158','SIM-E0158','2025-03','16','3','2815','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0159','SIM-E0159','2025-03','23','0','5794','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0160','SIM-E0160','2025-03','17','0','4178','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0161','SIM-E0161','2025-03','19','0','2718','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0162','SIM-E0162','2025-03','22','0','2428','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0163','SIM-E0163','2025-03','22','0','3427','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0164','SIM-E0164','2025-03','16','0','3805','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0165','SIM-E0165','2025-03','16','0','5040','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0166','SIM-E0166','2025-03','20','0','3545','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0167','SIM-E0167','2025-03','19','0','3439','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0168','SIM-E0168','2025-03','16','0','4545','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0169','SIM-E0169','2025-03','20','1','3294','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0170','SIM-E0170','2025-03','17','0','5841','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0171','SIM-E0171','2025-03','17','0','4322','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0172','SIM-E0172','2025-03','23','0','4512','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0173','SIM-E0173','2025-03','17','0','5867','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0174','SIM-E0174','2025-03','19','0','4639','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0175','SIM-E0175','2025-03','18','0','5101','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0176','SIM-E0176','2025-03','18','2','5698','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0177','SIM-E0177','2025-03','19','0','4617','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0178','SIM-E0178','2025-03','21','0','3603','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0179','SIM-E0179','2025-03','20','0','3850','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0180','SIM-E0180','2025-03','18','0','5395','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0181','SIM-E0181','2025-03','24','0','5314','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0182','SIM-E0182','2025-03','21','1','3188','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0183','SIM-E0183','2025-03','17','1','2894','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0184','SIM-E0184','2025-03','17','0','5305','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0185','SIM-E0185','2025-03','17','3','4747','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0186','SIM-E0186','2025-03','23','0','3672','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0187','SIM-E0187','2025-03','22','3','5670','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0188','SIM-E0188','2025-03','21','0','4369','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0189','SIM-E0189','2025-03','22','0','2761','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0190','SIM-E0190','2025-03','19','0','5404','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0191','SIM-E0191','2025-03','16','0','5246','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0192','SIM-E0192','2025-03','19','0','5920','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0193','SIM-E0193','2025-03','16','0','3887','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0194','SIM-E0194','2025-03','22','0','5295','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0195','SIM-E0195','2025-03','20','0','3096','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0196','SIM-E0196','2025-03','24','0','2590','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0197','SIM-E0197','2025-03','18','0','4337','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0198','SIM-E0198','2025-03','24','0','4348','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0199','SIM-E0199','2025-03','17','0','5296','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0200','SIM-E0200','2025-03','23','0','5236','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0201','SIM-E0201','2025-03','20','0','4185','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0202','SIM-E0202','2025-03','24','0','4494','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0203','SIM-E0203','2025-03','19','0','2980','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0204','SIM-E0204','2025-03','21','0','2916','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0205','SIM-E0205','2025-03','20','0','3291','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0206','SIM-E0206','2025-03','24','2','5805','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0207','SIM-E0207','2025-03','20','0','4380','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0208','SIM-E0208','2025-03','17','0','4842','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0209','SIM-E0209','2025-03','21','3','3129','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0210','SIM-E0210','2025-03','21','0','5132','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0211','SIM-E0211','2025-03','20','0','2990','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0212','SIM-E0212','2025-03','19','0','5680','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0213','SIM-E0213','2025-03','23','1','5434','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0214','SIM-E0214','2025-03','24','3','4132','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0215','SIM-E0215','2025-03','19','0','5414','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0216','SIM-E0216','2025-03','20','0','4434','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0217','SIM-E0217','2025-03','21','0','4739','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0218','SIM-E0218','2025-03','18','0','3502','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0219','SIM-E0219','2025-03','23','0','5672','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0220','SIM-E0220','2025-03','22','0','2853','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0221','SIM-E0221','2025-03','19','2','5927','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0222','SIM-E0222','2025-03','17','0','2878','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0223','SIM-E0223','2025-03','19','0','4717','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0224','SIM-E0224','2025-03','16','0','3991','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0225','SIM-E0225','2025-03','17','0','4513','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0226','SIM-E0226','2025-03','20','3','3384','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0227','SIM-E0227','2025-03','18','0','5615','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0228','SIM-E0228','2025-03','20','0','3332','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0229','SIM-E0229','2025-03','16','0','2639','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0230','SIM-E0230','2025-03','16','0','3257','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0231','SIM-E0231','2025-03','24','0','4535','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0232','SIM-E0232','2025-03','19','3','4369','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0233','SIM-E0233','2025-03','21','1','3433','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0234','SIM-E0234','2025-03','18','0','4703','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0235','SIM-E0235','2025-03','21','0','3670','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0236','SIM-E0236','2025-03','16','3','4998','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0237','SIM-E0237','2025-03','20','0','2637','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0238','SIM-E0238','2025-03','19','0','4363','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0239','SIM-E0239','2025-03','22','3','2814','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-03-0240','SIM-E0240','2025-03','22','0','5880','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0001','SIM-E0001','2025-04','17','0','3598','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0002','SIM-E0002','2025-04','18','0','3778','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0003','SIM-E0003','2025-04','23','0','2493','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0004','SIM-E0004','2025-04','16','0','2974','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0005','SIM-E0005','2025-04','18','3','5827','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0006','SIM-E0006','2025-04','23','0','3525','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0007','SIM-E0007','2025-04','19','2','5139','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0008','SIM-E0008','2025-04','21','3','2429','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0009','SIM-E0009','2025-04','18','0','5943','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0010','SIM-E0010','2025-04','19','0','3083','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0011','SIM-E0011','2025-04','24','2','3090','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0012','SIM-E0012','2025-04','18','0','5097','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0013','SIM-E0013','2025-04','23','0','3470','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0014','SIM-E0014','2025-04','18','0','5642','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0015','SIM-E0015','2025-04','21','0','3053','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0016','SIM-E0016','2025-04','21','0','4866','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0017','SIM-E0017','2025-04','22','0','4196','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0018','SIM-E0018','2025-04','18','0','5020','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0019','SIM-E0019','2025-04','16','1','4716','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0020','SIM-E0020','2025-04','16','0','3084','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0021','SIM-E0021','2025-04','20','0','3293','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0022','SIM-E0022','2025-04','24','0','5923','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0023','SIM-E0023','2025-04','20','1','4674','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0024','SIM-E0024','2025-04','20','3','3315','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0025','SIM-E0025','2025-04','22','0','2546','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0026','SIM-E0026','2025-04','16','0','2965','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0027','SIM-E0027','2025-04','21','0','4192','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0028','SIM-E0028','2025-04','18','0','5538','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0029','SIM-E0029','2025-04','22','0','4955','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0030','SIM-E0030','2025-04','20','0','5563','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0031','SIM-E0031','2025-04','19','0','3696','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0032','SIM-E0032','2025-04','23','0','5351','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0033','SIM-E0033','2025-04','16','0','4604','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0034','SIM-E0034','2025-04','21','2','2514','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0035','SIM-E0035','2025-04','16','0','4248','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0036','SIM-E0036','2025-04','17','0','4689','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0037','SIM-E0037','2025-04','23','0','4357','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0038','SIM-E0038','2025-04','24','0','2542','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0039','SIM-E0039','2025-04','21','0','5529','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0040','SIM-E0040','2025-04','18','0','3218','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0041','SIM-E0041','2025-04','19','2','3210','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0042','SIM-E0042','2025-04','16','0','4769','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0043','SIM-E0043','2025-04','18','0','3535','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0044','SIM-E0044','2025-04','21','0','4599','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0045','SIM-E0045','2025-04','24','0','5620','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0046','SIM-E0046','2025-04','24','0','2723','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0047','SIM-E0047','2025-04','20','0','3057','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0048','SIM-E0048','2025-04','20','1','5857','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0049','SIM-E0049','2025-04','16','0','4689','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0050','SIM-E0050','2025-04','16','0','3808','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0051','SIM-E0051','2025-04','16','0','4968','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0052','SIM-E0052','2025-04','21','0','4709','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0053','SIM-E0053','2025-04','24','0','3302','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0054','SIM-E0054','2025-04','17','0','3158','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0055','SIM-E0055','2025-04','16','0','3032','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0056','SIM-E0056','2025-04','18','0','5629','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0057','SIM-E0057','2025-04','24','0','3097','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0058','SIM-E0058','2025-04','18','0','3291','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0059','SIM-E0059','2025-04','18','0','5086','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0060','SIM-E0060','2025-04','17','0','4938','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0061','SIM-E0061','2025-04','16','1','3336','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0062','SIM-E0062','2025-04','18','0','2836','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0063','SIM-E0063','2025-04','20','0','3310','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0064','SIM-E0064','2025-04','19','0','4954','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0065','SIM-E0065','2025-04','19','0','2905','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0066','SIM-E0066','2025-04','21','2','5332','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0067','SIM-E0067','2025-04','22','0','4498','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0068','SIM-E0068','2025-04','21','0','4139','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0069','SIM-E0069','2025-04','21','0','5131','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0070','SIM-E0070','2025-04','19','0','4902','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0071','SIM-E0071','2025-04','22','0','2923','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0072','SIM-E0072','2025-04','23','0','4786','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0073','SIM-E0073','2025-04','21','0','5916','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0074','SIM-E0074','2025-04','22','0','3359','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0075','SIM-E0075','2025-04','20','0','3234','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0076','SIM-E0076','2025-04','19','0','5302','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0077','SIM-E0077','2025-04','22','0','4110','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0078','SIM-E0078','2025-04','17','2','3059','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0079','SIM-E0079','2025-04','20','0','4271','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0080','SIM-E0080','2025-04','20','0','3090','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0081','SIM-E0081','2025-04','20','0','4070','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0082','SIM-E0082','2025-04','17','0','2578','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0083','SIM-E0083','2025-04','19','0','2535','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0084','SIM-E0084','2025-04','23','0','5863','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0085','SIM-E0085','2025-04','23','0','4836','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0086','SIM-E0086','2025-04','20','0','3845','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0087','SIM-E0087','2025-04','24','0','5024','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0088','SIM-E0088','2025-04','17','0','2567','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0089','SIM-E0089','2025-04','18','0','4107','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0090','SIM-E0090','2025-04','22','0','3097','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0091','SIM-E0091','2025-04','19','0','4114','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0092','SIM-E0092','2025-04','17','0','4582','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0093','SIM-E0093','2025-04','24','0','5679','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0094','SIM-E0094','2025-04','20','0','4391','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0095','SIM-E0095','2025-04','16','0','4759','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0096','SIM-E0096','2025-04','21','3','4977','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0097','SIM-E0097','2025-04','24','3','5263','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0098','SIM-E0098','2025-04','18','1','3715','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0099','SIM-E0099','2025-04','17','0','2827','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0100','SIM-E0100','2025-04','17','0','4975','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0101','SIM-E0101','2025-04','18','0','3526','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0102','SIM-E0102','2025-04','17','0','3222','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0103','SIM-E0103','2025-04','18','0','4434','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0104','SIM-E0104','2025-04','23','0','5515','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0105','SIM-E0105','2025-04','23','0','4209','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0106','SIM-E0106','2025-04','24','0','2445','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0107','SIM-E0107','2025-04','20','1','3720','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0108','SIM-E0108','2025-04','20','0','5003','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0109','SIM-E0109','2025-04','17','0','4398','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0110','SIM-E0110','2025-04','24','0','5784','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0111','SIM-E0111','2025-04','23','3','4349','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0112','SIM-E0112','2025-04','17','0','3446','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0113','SIM-E0113','2025-04','19','0','3217','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0114','SIM-E0114','2025-04','16','0','5312','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0115','SIM-E0115','2025-04','18','0','3341','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0116','SIM-E0116','2025-04','17','0','4097','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0117','SIM-E0117','2025-04','24','0','3068','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0118','SIM-E0118','2025-04','22','0','4236','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0119','SIM-E0119','2025-04','19','0','4063','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0120','SIM-E0120','2025-04','17','0','4302','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0121','SIM-E0121','2025-04','22','1','4329','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0122','SIM-E0122','2025-04','19','0','3316','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0123','SIM-E0123','2025-04','16','0','3458','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0124','SIM-E0124','2025-04','19','0','4005','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0125','SIM-E0125','2025-04','23','0','2669','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0126','SIM-E0126','2025-04','22','0','2752','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0127','SIM-E0127','2025-04','16','0','3459','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0128','SIM-E0128','2025-04','16','0','5828','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0129','SIM-E0129','2025-04','16','0','4074','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0130','SIM-E0130','2025-04','16','0','2573','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0131','SIM-E0131','2025-04','16','3','4895','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0132','SIM-E0132','2025-04','19','0','2468','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0133','SIM-E0133','2025-04','22','0','4773','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0134','SIM-E0134','2025-04','20','0','2666','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0135','SIM-E0135','2025-04','23','0','4035','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0136','SIM-E0136','2025-04','22','1','4718','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0137','SIM-E0137','2025-04','18','0','5234','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0138','SIM-E0138','2025-04','23','0','3124','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0139','SIM-E0139','2025-04','21','0','4150','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0140','SIM-E0140','2025-04','20','0','2918','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0141','SIM-E0141','2025-04','23','0','3945','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0142','SIM-E0142','2025-04','23','0','3481','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0143','SIM-E0143','2025-04','16','1','3286','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0144','SIM-E0144','2025-04','18','0','3648','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0145','SIM-E0145','2025-04','24','0','3112','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0146','SIM-E0146','2025-04','19','0','4611','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0147','SIM-E0147','2025-04','17','0','3064','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0148','SIM-E0148','2025-04','16','2','3210','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0149','SIM-E0149','2025-04','24','0','2616','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0150','SIM-E0150','2025-04','21','0','2407','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0151','SIM-E0151','2025-04','16','0','2794','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0152','SIM-E0152','2025-04','24','0','2836','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0153','SIM-E0153','2025-04','17','2','3313','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0154','SIM-E0154','2025-04','20','0','4235','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0155','SIM-E0155','2025-04','22','3','4022','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0156','SIM-E0156','2025-04','20','0','4668','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0157','SIM-E0157','2025-04','20','0','2988','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0158','SIM-E0158','2025-04','23','0','3446','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0159','SIM-E0159','2025-04','24','0','2471','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0160','SIM-E0160','2025-04','22','0','5370','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0161','SIM-E0161','2025-04','17','2','4368','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0162','SIM-E0162','2025-04','20','0','5184','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0163','SIM-E0163','2025-04','18','0','3785','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0164','SIM-E0164','2025-04','19','2','2750','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0165','SIM-E0165','2025-04','20','0','4835','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0166','SIM-E0166','2025-04','19','0','3817','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0167','SIM-E0167','2025-04','20','0','3894','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0168','SIM-E0168','2025-04','23','0','4100','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0169','SIM-E0169','2025-04','18','0','4426','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0170','SIM-E0170','2025-04','17','0','5324','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0171','SIM-E0171','2025-04','20','0','4949','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0172','SIM-E0172','2025-04','24','0','4261','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0173','SIM-E0173','2025-04','18','0','5070','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0174','SIM-E0174','2025-04','21','1','5272','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0175','SIM-E0175','2025-04','17','0','3316','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0176','SIM-E0176','2025-04','20','0','3047','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0177','SIM-E0177','2025-04','24','0','4659','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0178','SIM-E0178','2025-04','21','1','4929','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0179','SIM-E0179','2025-04','18','0','3390','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0180','SIM-E0180','2025-04','23','0','5593','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0181','SIM-E0181','2025-04','22','0','5961','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0182','SIM-E0182','2025-04','16','1','2899','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0183','SIM-E0183','2025-04','22','0','3948','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0184','SIM-E0184','2025-04','23','0','3101','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0185','SIM-E0185','2025-04','22','0','4640','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0186','SIM-E0186','2025-04','20','0','3668','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0187','SIM-E0187','2025-04','24','0','4462','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0188','SIM-E0188','2025-04','22','0','4562','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0189','SIM-E0189','2025-04','16','0','2696','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0190','SIM-E0190','2025-04','20','0','5272','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0191','SIM-E0191','2025-04','21','0','3310','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0192','SIM-E0192','2025-04','18','0','4969','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0193','SIM-E0193','2025-04','21','0','5124','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0194','SIM-E0194','2025-04','18','0','3756','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0195','SIM-E0195','2025-04','23','0','2503','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0196','SIM-E0196','2025-04','24','0','2890','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0197','SIM-E0197','2025-04','18','0','5127','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0198','SIM-E0198','2025-04','17','0','2923','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0199','SIM-E0199','2025-04','19','0','4606','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0200','SIM-E0200','2025-04','21','0','5300','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0201','SIM-E0201','2025-04','17','2','2464','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0202','SIM-E0202','2025-04','16','0','3630','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0203','SIM-E0203','2025-04','22','1','3090','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0204','SIM-E0204','2025-04','19','0','4089','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0205','SIM-E0205','2025-04','20','0','5073','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0206','SIM-E0206','2025-04','20','0','5514','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0207','SIM-E0207','2025-04','16','0','3626','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0208','SIM-E0208','2025-04','23','0','5112','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0209','SIM-E0209','2025-04','24','1','4399','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0210','SIM-E0210','2025-04','16','0','3617','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0211','SIM-E0211','2025-04','24','0','3735','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0212','SIM-E0212','2025-04','20','0','4298','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0213','SIM-E0213','2025-04','21','0','2727','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0214','SIM-E0214','2025-04','22','0','3166','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0215','SIM-E0215','2025-04','22','0','2698','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0216','SIM-E0216','2025-04','16','1','2731','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0217','SIM-E0217','2025-04','21','0','3443','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0218','SIM-E0218','2025-04','21','0','5522','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0219','SIM-E0219','2025-04','19','0','5101','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0220','SIM-E0220','2025-04','24','0','4747','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0221','SIM-E0221','2025-04','18','0','3926','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0222','SIM-E0222','2025-04','16','1','4418','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0223','SIM-E0223','2025-04','17','0','3528','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0224','SIM-E0224','2025-04','18','1','5042','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0225','SIM-E0225','2025-04','20','0','2417','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0226','SIM-E0226','2025-04','22','0','3301','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0227','SIM-E0227','2025-04','20','0','5598','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0228','SIM-E0228','2025-04','17','0','4865','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0229','SIM-E0229','2025-04','19','0','3220','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0230','SIM-E0230','2025-04','23','0','3573','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0231','SIM-E0231','2025-04','20','0','3756','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0232','SIM-E0232','2025-04','18','0','4622','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0233','SIM-E0233','2025-04','19','0','3135','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0234','SIM-E0234','2025-04','18','0','2471','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0235','SIM-E0235','2025-04','20','0','3282','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0236','SIM-E0236','2025-04','17','0','5633','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0237','SIM-E0237','2025-04','24','0','3616','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0238','SIM-E0238','2025-04','17','0','2961','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0239','SIM-E0239','2025-04','21','0','4550','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-04-0240','SIM-E0240','2025-04','19','0','2626','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0001','SIM-E0001','2025-05','21','0','2884','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0002','SIM-E0002','2025-05','19','2','2501','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0003','SIM-E0003','2025-05','17','0','2790','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0004','SIM-E0004','2025-05','23','0','5630','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0005','SIM-E0005','2025-05','19','0','2653','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0006','SIM-E0006','2025-05','18','0','3750','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0007','SIM-E0007','2025-05','21','2','3183','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0008','SIM-E0008','2025-05','19','0','5511','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0009','SIM-E0009','2025-05','21','0','5822','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0010','SIM-E0010','2025-05','24','0','2632','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0011','SIM-E0011','2025-05','20','0','2803','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0012','SIM-E0012','2025-05','17','0','2760','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0013','SIM-E0013','2025-05','22','0','2494','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0014','SIM-E0014','2025-05','23','0','4780','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0015','SIM-E0015','2025-05','19','0','4839','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0016','SIM-E0016','2025-05','16','0','4219','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0017','SIM-E0017','2025-05','24','0','4632','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0018','SIM-E0018','2025-05','16','0','2806','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0019','SIM-E0019','2025-05','24','0','3086','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0020','SIM-E0020','2025-05','24','0','5118','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0021','SIM-E0021','2025-05','22','0','5149','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0022','SIM-E0022','2025-05','24','2','3856','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0023','SIM-E0023','2025-05','18','0','5069','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0024','SIM-E0024','2025-05','23','0','2875','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0025','SIM-E0025','2025-05','19','0','4057','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0026','SIM-E0026','2025-05','16','0','2945','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0027','SIM-E0027','2025-05','16','1','5992','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0028','SIM-E0028','2025-05','19','0','3971','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0029','SIM-E0029','2025-05','20','0','3008','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0030','SIM-E0030','2025-05','23','0','2908','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0031','SIM-E0031','2025-05','21','0','2698','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0032','SIM-E0032','2025-05','20','0','2514','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0033','SIM-E0033','2025-05','18','0','2451','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0034','SIM-E0034','2025-05','18','0','2798','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0035','SIM-E0035','2025-05','20','3','3815','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0036','SIM-E0036','2025-05','16','0','5006','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0037','SIM-E0037','2025-05','21','0','4626','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0038','SIM-E0038','2025-05','20','0','5954','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0039','SIM-E0039','2025-05','20','0','4833','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0040','SIM-E0040','2025-05','22','0','4463','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0041','SIM-E0041','2025-05','20','0','3004','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0042','SIM-E0042','2025-05','21','0','2560','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0043','SIM-E0043','2025-05','20','0','3138','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0044','SIM-E0044','2025-05','16','0','5671','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0045','SIM-E0045','2025-05','20','0','5126','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0046','SIM-E0046','2025-05','18','0','2704','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0047','SIM-E0047','2025-05','18','2','5189','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0048','SIM-E0048','2025-05','22','3','4397','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0049','SIM-E0049','2025-05','24','1','4819','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0050','SIM-E0050','2025-05','17','0','4961','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0051','SIM-E0051','2025-05','19','0','2970','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0052','SIM-E0052','2025-05','19','3','2839','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0053','SIM-E0053','2025-05','18','0','4733','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0054','SIM-E0054','2025-05','23','0','2716','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0055','SIM-E0055','2025-05','24','3','3482','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0056','SIM-E0056','2025-05','16','0','3780','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0057','SIM-E0057','2025-05','20','0','5847','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0058','SIM-E0058','2025-05','20','0','3057','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0059','SIM-E0059','2025-05','19','3','3230','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0060','SIM-E0060','2025-05','21','0','4133','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0061','SIM-E0061','2025-05','18','0','4845','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0062','SIM-E0062','2025-05','16','0','4375','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0063','SIM-E0063','2025-05','24','0','4832','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0064','SIM-E0064','2025-05','21','3','3739','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0065','SIM-E0065','2025-05','22','0','5147','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0066','SIM-E0066','2025-05','17','0','5834','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0067','SIM-E0067','2025-05','23','0','4191','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0068','SIM-E0068','2025-05','22','2','3213','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0069','SIM-E0069','2025-05','21','0','2654','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0070','SIM-E0070','2025-05','16','0','3312','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0071','SIM-E0071','2025-05','18','0','3045','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0072','SIM-E0072','2025-05','21','0','5830','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0073','SIM-E0073','2025-05','19','0','3589','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0074','SIM-E0074','2025-05','22','0','3738','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0075','SIM-E0075','2025-05','17','2','3206','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0076','SIM-E0076','2025-05','21','2','5588','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0077','SIM-E0077','2025-05','23','0','4319','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0078','SIM-E0078','2025-05','23','0','3349','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0079','SIM-E0079','2025-05','23','0','5247','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0080','SIM-E0080','2025-05','23','0','5921','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0081','SIM-E0081','2025-05','24','0','4276','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0082','SIM-E0082','2025-05','23','0','2603','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0083','SIM-E0083','2025-05','16','0','5645','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0084','SIM-E0084','2025-05','17','0','2719','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0085','SIM-E0085','2025-05','20','0','5434','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0086','SIM-E0086','2025-05','20','0','5175','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0087','SIM-E0087','2025-05','16','0','5726','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0088','SIM-E0088','2025-05','23','0','3182','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0089','SIM-E0089','2025-05','23','0','2963','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0090','SIM-E0090','2025-05','20','0','5317','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0091','SIM-E0091','2025-05','23','0','5383','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0092','SIM-E0092','2025-05','20','0','3291','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0093','SIM-E0093','2025-05','24','0','3289','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0094','SIM-E0094','2025-05','24','0','4190','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0095','SIM-E0095','2025-05','21','0','2675','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0096','SIM-E0096','2025-05','23','0','5221','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0097','SIM-E0097','2025-05','16','1','3223','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0098','SIM-E0098','2025-05','22','1','4297','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0099','SIM-E0099','2025-05','23','0','2938','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0100','SIM-E0100','2025-05','20','0','4186','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0101','SIM-E0101','2025-05','19','0','5568','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0102','SIM-E0102','2025-05','18','0','3062','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0103','SIM-E0103','2025-05','22','0','3328','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0104','SIM-E0104','2025-05','18','0','4948','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0105','SIM-E0105','2025-05','20','0','2492','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0106','SIM-E0106','2025-05','24','0','5216','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0107','SIM-E0107','2025-05','17','0','3663','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0108','SIM-E0108','2025-05','22','0','5983','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0109','SIM-E0109','2025-05','22','0','3621','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0110','SIM-E0110','2025-05','17','0','3322','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0111','SIM-E0111','2025-05','24','0','3763','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0112','SIM-E0112','2025-05','21','0','3482','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0113','SIM-E0113','2025-05','22','3','4222','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0114','SIM-E0114','2025-05','22','3','5057','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0115','SIM-E0115','2025-05','23','0','2579','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0116','SIM-E0116','2025-05','17','0','3954','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0117','SIM-E0117','2025-05','20','0','4631','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0118','SIM-E0118','2025-05','23','0','4390','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0119','SIM-E0119','2025-05','21','2','5247','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0120','SIM-E0120','2025-05','17','0','3353','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0121','SIM-E0121','2025-05','17','0','5924','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0122','SIM-E0122','2025-05','19','3','4841','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0123','SIM-E0123','2025-05','24','0','3836','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0124','SIM-E0124','2025-05','19','0','3407','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0125','SIM-E0125','2025-05','21','0','3877','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0126','SIM-E0126','2025-05','20','0','2455','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0127','SIM-E0127','2025-05','17','0','3964','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0128','SIM-E0128','2025-05','22','0','5496','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0129','SIM-E0129','2025-05','22','0','4762','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0130','SIM-E0130','2025-05','24','0','3725','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0131','SIM-E0131','2025-05','18','1','4287','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0132','SIM-E0132','2025-05','22','0','5920','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0133','SIM-E0133','2025-05','16','0','4260','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0134','SIM-E0134','2025-05','21','0','5423','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0135','SIM-E0135','2025-05','19','0','4082','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0136','SIM-E0136','2025-05','16','0','5532','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0137','SIM-E0137','2025-05','24','0','4102','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0138','SIM-E0138','2025-05','19','0','5743','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0139','SIM-E0139','2025-05','23','0','5592','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0140','SIM-E0140','2025-05','23','0','2907','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0141','SIM-E0141','2025-05','21','0','3130','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0142','SIM-E0142','2025-05','23','2','4854','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0143','SIM-E0143','2025-05','17','0','3962','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0144','SIM-E0144','2025-05','24','3','3646','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0145','SIM-E0145','2025-05','16','0','4445','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0146','SIM-E0146','2025-05','22','3','3423','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0147','SIM-E0147','2025-05','16','0','2484','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0148','SIM-E0148','2025-05','23','0','4277','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0149','SIM-E0149','2025-05','19','0','2698','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0150','SIM-E0150','2025-05','22','0','5879','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0151','SIM-E0151','2025-05','23','0','2768','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0152','SIM-E0152','2025-05','22','0','2541','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0153','SIM-E0153','2025-05','24','0','5341','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0154','SIM-E0154','2025-05','18','2','3161','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0155','SIM-E0155','2025-05','18','0','4268','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0156','SIM-E0156','2025-05','17','0','4387','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0157','SIM-E0157','2025-05','21','0','3912','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0158','SIM-E0158','2025-05','23','0','4852','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0159','SIM-E0159','2025-05','20','0','4799','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0160','SIM-E0160','2025-05','24','0','4445','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0161','SIM-E0161','2025-05','21','0','4552','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0162','SIM-E0162','2025-05','17','0','3104','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0163','SIM-E0163','2025-05','22','0','4486','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0164','SIM-E0164','2025-05','18','0','4879','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0165','SIM-E0165','2025-05','17','0','4946','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0166','SIM-E0166','2025-05','23','0','4557','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0167','SIM-E0167','2025-05','22','0','2798','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0168','SIM-E0168','2025-05','20','2','4542','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0169','SIM-E0169','2025-05','20','0','2446','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0170','SIM-E0170','2025-05','19','0','5411','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0171','SIM-E0171','2025-05','20','0','4868','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0172','SIM-E0172','2025-05','18','0','5563','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0173','SIM-E0173','2025-05','17','0','4147','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0174','SIM-E0174','2025-05','24','0','4041','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0175','SIM-E0175','2025-05','21','0','2803','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0176','SIM-E0176','2025-05','23','0','5164','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0177','SIM-E0177','2025-05','17','0','2417','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0178','SIM-E0178','2025-05','24','0','2717','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0179','SIM-E0179','2025-05','16','0','3134','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0180','SIM-E0180','2025-05','18','0','3320','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0181','SIM-E0181','2025-05','22','0','4879','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0182','SIM-E0182','2025-05','18','0','4729','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0183','SIM-E0183','2025-05','17','0','5912','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0184','SIM-E0184','2025-05','19','0','5683','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0185','SIM-E0185','2025-05','24','0','4122','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0186','SIM-E0186','2025-05','16','0','3272','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0187','SIM-E0187','2025-05','23','0','4960','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0188','SIM-E0188','2025-05','17','0','3524','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0189','SIM-E0189','2025-05','19','0','3298','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0190','SIM-E0190','2025-05','23','0','5180','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0191','SIM-E0191','2025-05','16','0','3231','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0192','SIM-E0192','2025-05','18','1','4049','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0193','SIM-E0193','2025-05','21','0','4410','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0194','SIM-E0194','2025-05','16','0','4059','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0195','SIM-E0195','2025-05','17','0','2553','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0196','SIM-E0196','2025-05','20','1','4296','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0197','SIM-E0197','2025-05','17','0','4794','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0198','SIM-E0198','2025-05','17','0','5600','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0199','SIM-E0199','2025-05','17','0','3082','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0200','SIM-E0200','2025-05','23','0','2464','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0201','SIM-E0201','2025-05','24','0','4583','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0202','SIM-E0202','2025-05','16','0','4756','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0203','SIM-E0203','2025-05','19','0','4292','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0204','SIM-E0204','2025-05','24','0','4041','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0205','SIM-E0205','2025-05','21','1','3552','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0206','SIM-E0206','2025-05','16','1','2968','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0207','SIM-E0207','2025-05','22','2','5899','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0208','SIM-E0208','2025-05','18','0','5442','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0209','SIM-E0209','2025-05','19','0','3494','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0210','SIM-E0210','2025-05','16','0','3443','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0211','SIM-E0211','2025-05','20','2','4228','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0212','SIM-E0212','2025-05','19','0','2651','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0213','SIM-E0213','2025-05','22','0','3225','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0214','SIM-E0214','2025-05','20','1','5039','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0215','SIM-E0215','2025-05','23','0','4553','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0216','SIM-E0216','2025-05','16','0','3482','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0217','SIM-E0217','2025-05','17','0','2465','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0218','SIM-E0218','2025-05','16','3','4194','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0219','SIM-E0219','2025-05','17','0','4595','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0220','SIM-E0220','2025-05','20','0','5160','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0221','SIM-E0221','2025-05','17','0','4627','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0222','SIM-E0222','2025-05','17','0','3000','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0223','SIM-E0223','2025-05','17','0','3552','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0224','SIM-E0224','2025-05','16','1','5171','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0225','SIM-E0225','2025-05','19','0','5562','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0226','SIM-E0226','2025-05','19','0','2480','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0227','SIM-E0227','2025-05','21','0','5832','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0228','SIM-E0228','2025-05','16','0','5694','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0229','SIM-E0229','2025-05','18','2','3995','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0230','SIM-E0230','2025-05','21','0','5871','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0231','SIM-E0231','2025-05','16','0','4288','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0232','SIM-E0232','2025-05','22','1','4088','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0233','SIM-E0233','2025-05','21','0','3902','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0234','SIM-E0234','2025-05','16','0','4487','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0235','SIM-E0235','2025-05','16','0','4041','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0236','SIM-E0236','2025-05','23','0','5861','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0237','SIM-E0237','2025-05','22','1','4776','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0238','SIM-E0238','2025-05','19','1','5835','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0239','SIM-E0239','2025-05','24','2','4697','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-05-0240','SIM-E0240','2025-05','23','0','4336','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0001','SIM-E0001','2025-06','23','0','4342','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0002','SIM-E0002','2025-06','24','0','3364','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0003','SIM-E0003','2025-06','23','1','5471','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0004','SIM-E0004','2025-06','16','0','4250','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0005','SIM-E0005','2025-06','16','0','5833','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0006','SIM-E0006','2025-06','23','0','3376','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0007','SIM-E0007','2025-06','21','0','5038','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0008','SIM-E0008','2025-06','22','0','4882','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0009','SIM-E0009','2025-06','24','0','4129','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0010','SIM-E0010','2025-06','24','0','5898','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0011','SIM-E0011','2025-06','19','0','5469','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0012','SIM-E0012','2025-06','21','0','3188','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0013','SIM-E0013','2025-06','22','0','4984','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0014','SIM-E0014','2025-06','20','0','5847','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0015','SIM-E0015','2025-06','19','0','5200','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0016','SIM-E0016','2025-06','17','0','4648','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0017','SIM-E0017','2025-06','24','1','4543','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0018','SIM-E0018','2025-06','18','0','3898','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0019','SIM-E0019','2025-06','16','0','2828','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0020','SIM-E0020','2025-06','17','0','2419','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0021','SIM-E0021','2025-06','16','0','3994','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0022','SIM-E0022','2025-06','21','0','2629','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0023','SIM-E0023','2025-06','23','0','5170','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0024','SIM-E0024','2025-06','24','1','3203','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0025','SIM-E0025','2025-06','23','0','3878','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0026','SIM-E0026','2025-06','20','0','3350','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0027','SIM-E0027','2025-06','23','0','5705','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0028','SIM-E0028','2025-06','19','1','3799','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0029','SIM-E0029','2025-06','16','0','2497','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0030','SIM-E0030','2025-06','18','0','4675','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0031','SIM-E0031','2025-06','18','0','5286','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0032','SIM-E0032','2025-06','24','0','2698','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0033','SIM-E0033','2025-06','24','2','3021','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0034','SIM-E0034','2025-06','20','3','5981','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0035','SIM-E0035','2025-06','20','0','3301','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0036','SIM-E0036','2025-06','24','0','5063','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0037','SIM-E0037','2025-06','21','0','3434','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0038','SIM-E0038','2025-06','19','0','3650','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0039','SIM-E0039','2025-06','24','3','5888','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0040','SIM-E0040','2025-06','24','0','2927','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0041','SIM-E0041','2025-06','20','0','4413','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0042','SIM-E0042','2025-06','19','0','3737','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0043','SIM-E0043','2025-06','19','0','5437','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0044','SIM-E0044','2025-06','17','0','3623','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0045','SIM-E0045','2025-06','24','0','4696','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0046','SIM-E0046','2025-06','21','0','2531','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0047','SIM-E0047','2025-06','24','0','3524','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0048','SIM-E0048','2025-06','19','3','3109','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0049','SIM-E0049','2025-06','19','2','3326','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0050','SIM-E0050','2025-06','24','0','5729','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0051','SIM-E0051','2025-06','19','3','4401','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0052','SIM-E0052','2025-06','19','0','5227','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0053','SIM-E0053','2025-06','19','2','4911','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0054','SIM-E0054','2025-06','21','2','2770','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0055','SIM-E0055','2025-06','17','0','4803','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0056','SIM-E0056','2025-06','19','1','3645','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0057','SIM-E0057','2025-06','23','0','2628','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0058','SIM-E0058','2025-06','16','0','5132','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0059','SIM-E0059','2025-06','21','0','5439','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0060','SIM-E0060','2025-06','17','0','3394','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0061','SIM-E0061','2025-06','19','0','3454','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0062','SIM-E0062','2025-06','19','0','4813','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0063','SIM-E0063','2025-06','22','0','4231','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0064','SIM-E0064','2025-06','18','1','3316','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0065','SIM-E0065','2025-06','16','0','5536','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0066','SIM-E0066','2025-06','20','0','2783','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0067','SIM-E0067','2025-06','21','0','4220','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0068','SIM-E0068','2025-06','19','3','2720','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0069','SIM-E0069','2025-06','18','0','4363','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0070','SIM-E0070','2025-06','19','0','4498','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0071','SIM-E0071','2025-06','23','0','4961','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0072','SIM-E0072','2025-06','23','0','5524','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0073','SIM-E0073','2025-06','22','0','5067','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0074','SIM-E0074','2025-06','24','0','5069','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0075','SIM-E0075','2025-06','24','0','2922','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0076','SIM-E0076','2025-06','18','0','3771','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0077','SIM-E0077','2025-06','24','0','3411','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0078','SIM-E0078','2025-06','24','0','5645','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0079','SIM-E0079','2025-06','24','0','4717','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0080','SIM-E0080','2025-06','21','0','2778','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0081','SIM-E0081','2025-06','20','0','3962','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0082','SIM-E0082','2025-06','17','0','4818','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0083','SIM-E0083','2025-06','20','0','5668','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0084','SIM-E0084','2025-06','23','0','2943','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0085','SIM-E0085','2025-06','17','2','4309','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0086','SIM-E0086','2025-06','21','0','3446','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0087','SIM-E0087','2025-06','23','0','4896','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0088','SIM-E0088','2025-06','24','0','4323','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0089','SIM-E0089','2025-06','16','0','3148','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0090','SIM-E0090','2025-06','19','0','3365','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0091','SIM-E0091','2025-06','19','0','3105','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0092','SIM-E0092','2025-06','17','0','5183','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0093','SIM-E0093','2025-06','18','1','5265','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0094','SIM-E0094','2025-06','24','0','2471','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0095','SIM-E0095','2025-06','23','0','4953','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0096','SIM-E0096','2025-06','17','0','3419','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0097','SIM-E0097','2025-06','20','0','3445','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0098','SIM-E0098','2025-06','24','0','3101','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0099','SIM-E0099','2025-06','17','0','5665','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0100','SIM-E0100','2025-06','24','0','5692','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0101','SIM-E0101','2025-06','24','2','4335','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0102','SIM-E0102','2025-06','18','0','4455','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0103','SIM-E0103','2025-06','22','0','2905','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0104','SIM-E0104','2025-06','20','0','3614','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0105','SIM-E0105','2025-06','22','0','5563','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0106','SIM-E0106','2025-06','16','0','2731','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0107','SIM-E0107','2025-06','17','3','3333','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0108','SIM-E0108','2025-06','21','0','3312','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0109','SIM-E0109','2025-06','21','2','4725','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0110','SIM-E0110','2025-06','22','0','3469','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0111','SIM-E0111','2025-06','16','0','2424','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0112','SIM-E0112','2025-06','17','0','3998','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0113','SIM-E0113','2025-06','24','0','5335','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0114','SIM-E0114','2025-06','19','0','3625','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0115','SIM-E0115','2025-06','20','0','5645','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0116','SIM-E0116','2025-06','19','0','2596','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0117','SIM-E0117','2025-06','19','0','4978','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0118','SIM-E0118','2025-06','24','0','3253','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0119','SIM-E0119','2025-06','23','0','3507','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0120','SIM-E0120','2025-06','20','0','3986','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0121','SIM-E0121','2025-06','18','0','2705','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0122','SIM-E0122','2025-06','17','0','4096','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0123','SIM-E0123','2025-06','19','0','5294','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0124','SIM-E0124','2025-06','24','0','3340','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0125','SIM-E0125','2025-06','19','0','3293','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0126','SIM-E0126','2025-06','19','1','5208','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0127','SIM-E0127','2025-06','18','0','2520','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0128','SIM-E0128','2025-06','18','0','4970','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0129','SIM-E0129','2025-06','22','0','3324','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0130','SIM-E0130','2025-06','23','0','5378','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0131','SIM-E0131','2025-06','20','0','5663','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0132','SIM-E0132','2025-06','22','0','5870','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0133','SIM-E0133','2025-06','16','0','5134','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0134','SIM-E0134','2025-06','17','0','3976','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0135','SIM-E0135','2025-06','24','0','5176','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0136','SIM-E0136','2025-06','23','0','3058','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0137','SIM-E0137','2025-06','18','0','3280','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0138','SIM-E0138','2025-06','22','0','5620','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0139','SIM-E0139','2025-06','19','1','3127','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0140','SIM-E0140','2025-06','21','0','5077','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0141','SIM-E0141','2025-06','22','0','4606','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0142','SIM-E0142','2025-06','18','1','4109','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0143','SIM-E0143','2025-06','18','0','5695','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0144','SIM-E0144','2025-06','24','0','3732','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0145','SIM-E0145','2025-06','23','3','4320','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0146','SIM-E0146','2025-06','19','3','5090','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0147','SIM-E0147','2025-06','17','0','4521','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0148','SIM-E0148','2025-06','18','0','4978','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0149','SIM-E0149','2025-06','16','0','5681','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0150','SIM-E0150','2025-06','20','0','2456','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0151','SIM-E0151','2025-06','19','0','5872','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0152','SIM-E0152','2025-06','23','2','4625','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0153','SIM-E0153','2025-06','23','0','4540','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0154','SIM-E0154','2025-06','16','0','3465','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0155','SIM-E0155','2025-06','16','2','4444','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0156','SIM-E0156','2025-06','24','0','4572','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0157','SIM-E0157','2025-06','21','0','4998','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0158','SIM-E0158','2025-06','20','1','5704','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0159','SIM-E0159','2025-06','24','2','2757','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0160','SIM-E0160','2025-06','21','0','4901','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0161','SIM-E0161','2025-06','18','0','4212','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0162','SIM-E0162','2025-06','18','0','5751','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0163','SIM-E0163','2025-06','17','0','4935','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0164','SIM-E0164','2025-06','21','0','5964','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0165','SIM-E0165','2025-06','16','0','3481','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0166','SIM-E0166','2025-06','16','0','5963','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0167','SIM-E0167','2025-06','23','0','5835','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0168','SIM-E0168','2025-06','23','0','3668','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0169','SIM-E0169','2025-06','18','0','3324','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0170','SIM-E0170','2025-06','17','0','4278','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0171','SIM-E0171','2025-06','20','0','2898','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0172','SIM-E0172','2025-06','17','3','2652','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0173','SIM-E0173','2025-06','20','0','5064','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0174','SIM-E0174','2025-06','23','0','4885','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0175','SIM-E0175','2025-06','24','0','5271','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0176','SIM-E0176','2025-06','20','0','4450','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0177','SIM-E0177','2025-06','23','2','5720','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0178','SIM-E0178','2025-06','20','0','3727','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0179','SIM-E0179','2025-06','21','0','5003','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0180','SIM-E0180','2025-06','17','0','3482','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0181','SIM-E0181','2025-06','21','0','2604','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0182','SIM-E0182','2025-06','24','0','3700','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0183','SIM-E0183','2025-06','17','0','2768','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0184','SIM-E0184','2025-06','19','0','3447','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0185','SIM-E0185','2025-06','24','0','4405','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0186','SIM-E0186','2025-06','20','0','4167','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0187','SIM-E0187','2025-06','22','0','3490','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0188','SIM-E0188','2025-06','21','0','2806','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0189','SIM-E0189','2025-06','21','3','3372','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0190','SIM-E0190','2025-06','23','0','4452','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0191','SIM-E0191','2025-06','17','0','5929','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0192','SIM-E0192','2025-06','18','0','3065','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0193','SIM-E0193','2025-06','17','0','4571','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0194','SIM-E0194','2025-06','24','0','3808','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0195','SIM-E0195','2025-06','16','1','4044','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0196','SIM-E0196','2025-06','17','0','5354','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0197','SIM-E0197','2025-06','16','0','4940','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0198','SIM-E0198','2025-06','21','0','2789','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0199','SIM-E0199','2025-06','22','3','3791','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0200','SIM-E0200','2025-06','18','0','3682','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0201','SIM-E0201','2025-06','16','0','3711','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0202','SIM-E0202','2025-06','24','0','5408','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0203','SIM-E0203','2025-06','20','1','2571','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0204','SIM-E0204','2025-06','16','0','4010','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0205','SIM-E0205','2025-06','18','0','4985','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0206','SIM-E0206','2025-06','20','0','5847','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0207','SIM-E0207','2025-06','22','0','4510','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0208','SIM-E0208','2025-06','18','0','3133','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0209','SIM-E0209','2025-06','21','0','2486','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0210','SIM-E0210','2025-06','17','0','4702','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0211','SIM-E0211','2025-06','24','0','5337','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0212','SIM-E0212','2025-06','23','0','5094','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0213','SIM-E0213','2025-06','23','0','4871','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0214','SIM-E0214','2025-06','17','0','3153','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0215','SIM-E0215','2025-06','23','0','3106','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0216','SIM-E0216','2025-06','22','0','5610','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0217','SIM-E0217','2025-06','19','1','3128','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0218','SIM-E0218','2025-06','18','0','5017','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0219','SIM-E0219','2025-06','22','0','3681','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0220','SIM-E0220','2025-06','16','0','3943','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0221','SIM-E0221','2025-06','24','0','2921','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0222','SIM-E0222','2025-06','23','0','3600','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0223','SIM-E0223','2025-06','20','0','4048','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0224','SIM-E0224','2025-06','22','3','5534','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0225','SIM-E0225','2025-06','18','0','3791','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0226','SIM-E0226','2025-06','19','2','5411','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0227','SIM-E0227','2025-06','17','0','2754','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0228','SIM-E0228','2025-06','20','0','5100','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0229','SIM-E0229','2025-06','16','0','5589','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0230','SIM-E0230','2025-06','20','0','3614','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0231','SIM-E0231','2025-06','16','0','4442','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0232','SIM-E0232','2025-06','21','0','4259','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0233','SIM-E0233','2025-06','18','0','3036','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0234','SIM-E0234','2025-06','19','0','5344','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0235','SIM-E0235','2025-06','22','0','5488','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0236','SIM-E0236','2025-06','21','0','5051','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0237','SIM-E0237','2025-06','17','0','3911','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0238','SIM-E0238','2025-06','23','0','2962','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0239','SIM-E0239','2025-06','22','0','2435','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-06-0240','SIM-E0240','2025-06','17','0','3167','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0001','SIM-E0001','2025-07','20','0','4764','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0002','SIM-E0002','2025-07','23','0','4623','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0003','SIM-E0003','2025-07','21','0','5970','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0004','SIM-E0004','2025-07','18','3','5635','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0005','SIM-E0005','2025-07','21','0','4360','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0006','SIM-E0006','2025-07','23','0','3110','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0007','SIM-E0007','2025-07','18','0','5470','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0008','SIM-E0008','2025-07','19','1','4719','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0009','SIM-E0009','2025-07','23','0','4930','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0010','SIM-E0010','2025-07','22','0','4506','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0011','SIM-E0011','2025-07','24','3','3567','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0012','SIM-E0012','2025-07','19','0','3869','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0013','SIM-E0013','2025-07','18','0','4854','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0014','SIM-E0014','2025-07','23','0','3339','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0015','SIM-E0015','2025-07','20','0','5935','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0016','SIM-E0016','2025-07','22','0','3065','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0017','SIM-E0017','2025-07','20','0','3518','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0018','SIM-E0018','2025-07','20','0','4821','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0019','SIM-E0019','2025-07','20','3','5979','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0020','SIM-E0020','2025-07','23','0','2566','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0021','SIM-E0021','2025-07','20','3','3540','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0022','SIM-E0022','2025-07','17','0','4078','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0023','SIM-E0023','2025-07','24','0','3366','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0024','SIM-E0024','2025-07','24','0','3412','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0025','SIM-E0025','2025-07','19','0','5205','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0026','SIM-E0026','2025-07','19','0','2893','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0027','SIM-E0027','2025-07','16','0','2616','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0028','SIM-E0028','2025-07','16','0','4572','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0029','SIM-E0029','2025-07','21','0','4835','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0030','SIM-E0030','2025-07','16','0','2939','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0031','SIM-E0031','2025-07','17','0','2598','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0032','SIM-E0032','2025-07','24','0','5785','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0033','SIM-E0033','2025-07','20','0','5801','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0034','SIM-E0034','2025-07','23','0','4194','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0035','SIM-E0035','2025-07','23','0','5240','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0036','SIM-E0036','2025-07','24','1','3282','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0037','SIM-E0037','2025-07','21','0','2475','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0038','SIM-E0038','2025-07','16','2','4439','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0039','SIM-E0039','2025-07','22','0','5962','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0040','SIM-E0040','2025-07','17','0','5984','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0041','SIM-E0041','2025-07','21','0','3647','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0042','SIM-E0042','2025-07','24','0','4002','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0043','SIM-E0043','2025-07','21','0','4844','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0044','SIM-E0044','2025-07','18','0','2842','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0045','SIM-E0045','2025-07','23','0','2965','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0046','SIM-E0046','2025-07','22','0','3173','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0047','SIM-E0047','2025-07','23','0','3213','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0048','SIM-E0048','2025-07','16','0','4836','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0049','SIM-E0049','2025-07','16','0','2462','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0050','SIM-E0050','2025-07','23','0','2632','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0051','SIM-E0051','2025-07','24','0','2898','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0052','SIM-E0052','2025-07','24','3','4565','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0053','SIM-E0053','2025-07','16','0','4351','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0054','SIM-E0054','2025-07','17','3','5226','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0055','SIM-E0055','2025-07','21','0','5196','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0056','SIM-E0056','2025-07','16','2','3494','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0057','SIM-E0057','2025-07','23','0','3120','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0058','SIM-E0058','2025-07','24','0','5733','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0059','SIM-E0059','2025-07','20','3','2962','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0060','SIM-E0060','2025-07','19','0','2446','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0061','SIM-E0061','2025-07','22','0','5122','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0062','SIM-E0062','2025-07','22','0','4487','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0063','SIM-E0063','2025-07','17','3','5021','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0064','SIM-E0064','2025-07','22','0','2414','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0065','SIM-E0065','2025-07','21','2','3152','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0066','SIM-E0066','2025-07','20','0','5112','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0067','SIM-E0067','2025-07','19','0','5955','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0068','SIM-E0068','2025-07','21','0','5224','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0069','SIM-E0069','2025-07','22','0','5112','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0070','SIM-E0070','2025-07','23','0','4850','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0071','SIM-E0071','2025-07','17','0','2957','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0072','SIM-E0072','2025-07','21','0','5749','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0073','SIM-E0073','2025-07','16','0','5628','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0074','SIM-E0074','2025-07','17','0','3053','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0075','SIM-E0075','2025-07','16','1','5551','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0076','SIM-E0076','2025-07','21','0','3424','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0077','SIM-E0077','2025-07','17','0','3815','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0078','SIM-E0078','2025-07','21','0','5087','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0079','SIM-E0079','2025-07','16','3','4211','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0080','SIM-E0080','2025-07','16','0','3255','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0081','SIM-E0081','2025-07','22','0','4515','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0082','SIM-E0082','2025-07','20','0','5376','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0083','SIM-E0083','2025-07','16','0','4777','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0084','SIM-E0084','2025-07','24','0','3566','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0085','SIM-E0085','2025-07','16','3','3924','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0086','SIM-E0086','2025-07','23','0','5579','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0087','SIM-E0087','2025-07','19','0','3070','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0088','SIM-E0088','2025-07','24','0','5888','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0089','SIM-E0089','2025-07','16','0','4897','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0090','SIM-E0090','2025-07','21','0','4708','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0091','SIM-E0091','2025-07','22','0','5460','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0092','SIM-E0092','2025-07','16','1','2856','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0093','SIM-E0093','2025-07','18','0','4060','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0094','SIM-E0094','2025-07','19','0','3527','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0095','SIM-E0095','2025-07','17','0','4997','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0096','SIM-E0096','2025-07','19','0','2925','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0097','SIM-E0097','2025-07','20','0','4850','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0098','SIM-E0098','2025-07','18','0','3880','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0099','SIM-E0099','2025-07','19','0','4832','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0100','SIM-E0100','2025-07','20','0','3299','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0101','SIM-E0101','2025-07','16','0','3411','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0102','SIM-E0102','2025-07','20','0','5477','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0103','SIM-E0103','2025-07','16','0','4032','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0104','SIM-E0104','2025-07','24','0','3791','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0105','SIM-E0105','2025-07','19','3','5969','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0106','SIM-E0106','2025-07','18','0','4913','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0107','SIM-E0107','2025-07','24','0','3438','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0108','SIM-E0108','2025-07','20','0','4140','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0109','SIM-E0109','2025-07','23','0','3501','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0110','SIM-E0110','2025-07','24','0','5187','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0111','SIM-E0111','2025-07','24','1','3402','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0112','SIM-E0112','2025-07','23','0','4626','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0113','SIM-E0113','2025-07','19','0','5752','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0114','SIM-E0114','2025-07','17','0','3220','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0115','SIM-E0115','2025-07','18','0','4764','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0116','SIM-E0116','2025-07','16','0','2654','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0117','SIM-E0117','2025-07','17','0','2974','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0118','SIM-E0118','2025-07','24','0','5382','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0119','SIM-E0119','2025-07','22','0','5099','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0120','SIM-E0120','2025-07','23','0','5195','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0121','SIM-E0121','2025-07','16','0','4600','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0122','SIM-E0122','2025-07','19','0','4306','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0123','SIM-E0123','2025-07','23','0','5826','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0124','SIM-E0124','2025-07','24','1','5220','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0125','SIM-E0125','2025-07','18','0','3202','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0126','SIM-E0126','2025-07','22','0','5599','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0127','SIM-E0127','2025-07','24','1','2850','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0128','SIM-E0128','2025-07','18','0','3413','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0129','SIM-E0129','2025-07','16','0','2552','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0130','SIM-E0130','2025-07','16','0','5049','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0131','SIM-E0131','2025-07','21','0','2455','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0132','SIM-E0132','2025-07','19','0','4006','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0133','SIM-E0133','2025-07','16','0','4905','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0134','SIM-E0134','2025-07','22','0','2540','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0135','SIM-E0135','2025-07','24','0','2432','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0136','SIM-E0136','2025-07','24','0','4908','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0137','SIM-E0137','2025-07','19','0','4929','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0138','SIM-E0138','2025-07','19','0','5723','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0139','SIM-E0139','2025-07','23','0','2997','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0140','SIM-E0140','2025-07','16','0','5870','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0141','SIM-E0141','2025-07','22','2','4310','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0142','SIM-E0142','2025-07','17','0','5348','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0143','SIM-E0143','2025-07','16','0','5432','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0144','SIM-E0144','2025-07','20','1','3328','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0145','SIM-E0145','2025-07','23','0','4432','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0146','SIM-E0146','2025-07','24','0','3922','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0147','SIM-E0147','2025-07','23','0','4457','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0148','SIM-E0148','2025-07','17','3','2830','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0149','SIM-E0149','2025-07','23','0','3788','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0150','SIM-E0150','2025-07','23','0','4331','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0151','SIM-E0151','2025-07','21','0','3119','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0152','SIM-E0152','2025-07','22','0','3594','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0153','SIM-E0153','2025-07','16','3','5795','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0154','SIM-E0154','2025-07','21','0','3199','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0155','SIM-E0155','2025-07','24','0','2770','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0156','SIM-E0156','2025-07','24','0','3711','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0157','SIM-E0157','2025-07','24','0','3080','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0158','SIM-E0158','2025-07','23','0','3814','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0159','SIM-E0159','2025-07','18','0','3250','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0160','SIM-E0160','2025-07','19','0','4102','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0161','SIM-E0161','2025-07','20','0','4932','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0162','SIM-E0162','2025-07','17','0','5949','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0163','SIM-E0163','2025-07','24','0','5151','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0164','SIM-E0164','2025-07','24','0','3485','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0165','SIM-E0165','2025-07','23','0','3357','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0166','SIM-E0166','2025-07','18','0','2739','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0167','SIM-E0167','2025-07','20','0','5762','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0168','SIM-E0168','2025-07','17','0','5343','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0169','SIM-E0169','2025-07','19','0','4626','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0170','SIM-E0170','2025-07','24','0','4272','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0171','SIM-E0171','2025-07','21','0','2933','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0172','SIM-E0172','2025-07','21','0','5337','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0173','SIM-E0173','2025-07','24','0','3970','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0174','SIM-E0174','2025-07','17','0','4507','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0175','SIM-E0175','2025-07','20','0','3832','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0176','SIM-E0176','2025-07','22','0','5935','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0177','SIM-E0177','2025-07','20','0','5182','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0178','SIM-E0178','2025-07','21','0','5134','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0179','SIM-E0179','2025-07','22','1','2428','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0180','SIM-E0180','2025-07','24','0','5411','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0181','SIM-E0181','2025-07','21','0','4705','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0182','SIM-E0182','2025-07','20','0','3030','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0183','SIM-E0183','2025-07','16','0','3275','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0184','SIM-E0184','2025-07','23','0','5773','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0185','SIM-E0185','2025-07','16','0','5627','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0186','SIM-E0186','2025-07','23','0','2787','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0187','SIM-E0187','2025-07','24','0','3954','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0188','SIM-E0188','2025-07','16','0','4764','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0189','SIM-E0189','2025-07','23','0','4773','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0190','SIM-E0190','2025-07','22','0','2545','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0191','SIM-E0191','2025-07','21','0','5526','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0192','SIM-E0192','2025-07','21','0','3494','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0193','SIM-E0193','2025-07','21','0','5508','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0194','SIM-E0194','2025-07','20','0','3232','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0195','SIM-E0195','2025-07','17','0','4407','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0196','SIM-E0196','2025-07','23','0','4520','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0197','SIM-E0197','2025-07','17','0','5841','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0198','SIM-E0198','2025-07','18','0','5904','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0199','SIM-E0199','2025-07','16','0','5388','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0200','SIM-E0200','2025-07','22','0','2525','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0201','SIM-E0201','2025-07','18','2','5376','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0202','SIM-E0202','2025-07','17','0','4037','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0203','SIM-E0203','2025-07','20','0','5844','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0204','SIM-E0204','2025-07','20','0','2418','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0205','SIM-E0205','2025-07','19','0','2882','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0206','SIM-E0206','2025-07','21','2','4442','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0207','SIM-E0207','2025-07','21','0','4903','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0208','SIM-E0208','2025-07','16','0','5145','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0209','SIM-E0209','2025-07','21','0','3494','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0210','SIM-E0210','2025-07','20','0','4839','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0211','SIM-E0211','2025-07','17','0','5073','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0212','SIM-E0212','2025-07','18','0','3289','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0213','SIM-E0213','2025-07','16','1','3158','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0214','SIM-E0214','2025-07','24','0','2732','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0215','SIM-E0215','2025-07','18','0','4009','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0216','SIM-E0216','2025-07','20','0','4367','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0217','SIM-E0217','2025-07','22','0','5125','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0218','SIM-E0218','2025-07','21','0','5748','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0219','SIM-E0219','2025-07','22','0','4688','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0220','SIM-E0220','2025-07','18','0','4777','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0221','SIM-E0221','2025-07','16','0','4685','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0222','SIM-E0222','2025-07','20','0','3728','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0223','SIM-E0223','2025-07','17','1','4058','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0224','SIM-E0224','2025-07','16','0','5211','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0225','SIM-E0225','2025-07','24','0','5273','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0226','SIM-E0226','2025-07','24','0','3715','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0227','SIM-E0227','2025-07','18','0','4336','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0228','SIM-E0228','2025-07','18','0','3331','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0229','SIM-E0229','2025-07','17','0','4125','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0230','SIM-E0230','2025-07','16','0','5108','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0231','SIM-E0231','2025-07','22','0','3243','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0232','SIM-E0232','2025-07','20','0','3455','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0233','SIM-E0233','2025-07','17','0','3090','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0234','SIM-E0234','2025-07','16','0','3155','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0235','SIM-E0235','2025-07','18','0','5117','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0236','SIM-E0236','2025-07','24','2','3003','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0237','SIM-E0237','2025-07','17','0','5514','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0238','SIM-E0238','2025-07','23','1','3692','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0239','SIM-E0239','2025-07','22','0','2966','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-07-0240','SIM-E0240','2025-07','18','0','5024','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0001','SIM-E0001','2025-08','20','0','3842','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0002','SIM-E0002','2025-08','23','0','3913','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0003','SIM-E0003','2025-08','20','0','5863','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0004','SIM-E0004','2025-08','16','3','5876','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0005','SIM-E0005','2025-08','21','0','3528','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0006','SIM-E0006','2025-08','23','2','3408','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0007','SIM-E0007','2025-08','16','0','3384','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0008','SIM-E0008','2025-08','17','0','4014','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0009','SIM-E0009','2025-08','23','0','5709','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0010','SIM-E0010','2025-08','21','0','4849','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0011','SIM-E0011','2025-08','18','0','3470','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0012','SIM-E0012','2025-08','21','1','5439','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0013','SIM-E0013','2025-08','18','0','2640','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0014','SIM-E0014','2025-08','19','0','5876','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0015','SIM-E0015','2025-08','19','0','4269','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0016','SIM-E0016','2025-08','23','0','5943','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0017','SIM-E0017','2025-08','19','0','4704','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0018','SIM-E0018','2025-08','20','1','4276','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0019','SIM-E0019','2025-08','23','0','5564','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0020','SIM-E0020','2025-08','21','0','3298','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0021','SIM-E0021','2025-08','24','0','2409','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0022','SIM-E0022','2025-08','16','0','3703','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0023','SIM-E0023','2025-08','18','0','2414','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0024','SIM-E0024','2025-08','17','0','4548','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0025','SIM-E0025','2025-08','18','0','3997','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0026','SIM-E0026','2025-08','24','3','5823','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0027','SIM-E0027','2025-08','17','0','5171','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0028','SIM-E0028','2025-08','23','0','4972','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0029','SIM-E0029','2025-08','22','0','5938','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0030','SIM-E0030','2025-08','18','0','4935','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0031','SIM-E0031','2025-08','21','1','5913','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0032','SIM-E0032','2025-08','19','0','5258','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0033','SIM-E0033','2025-08','17','0','5025','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0034','SIM-E0034','2025-08','16','0','5197','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0035','SIM-E0035','2025-08','21','0','5217','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0036','SIM-E0036','2025-08','23','0','4720','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0037','SIM-E0037','2025-08','20','0','5564','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0038','SIM-E0038','2025-08','19','2','3595','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0039','SIM-E0039','2025-08','22','0','3126','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0040','SIM-E0040','2025-08','20','0','5228','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0041','SIM-E0041','2025-08','19','0','3251','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0042','SIM-E0042','2025-08','24','2','4456','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0043','SIM-E0043','2025-08','20','2','3598','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0044','SIM-E0044','2025-08','19','0','5753','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0045','SIM-E0045','2025-08','24','0','3847','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0046','SIM-E0046','2025-08','24','0','2853','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0047','SIM-E0047','2025-08','24','0','5755','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0048','SIM-E0048','2025-08','23','0','2954','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0049','SIM-E0049','2025-08','22','0','4809','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0050','SIM-E0050','2025-08','21','0','5725','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0051','SIM-E0051','2025-08','19','0','4474','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0052','SIM-E0052','2025-08','16','0','2898','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0053','SIM-E0053','2025-08','23','0','5767','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0054','SIM-E0054','2025-08','20','0','2671','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0055','SIM-E0055','2025-08','23','0','5884','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0056','SIM-E0056','2025-08','19','0','5870','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0057','SIM-E0057','2025-08','18','0','3323','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0058','SIM-E0058','2025-08','17','0','5769','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0059','SIM-E0059','2025-08','18','0','4445','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0060','SIM-E0060','2025-08','19','0','5759','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0061','SIM-E0061','2025-08','20','0','5726','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0062','SIM-E0062','2025-08','24','0','2530','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0063','SIM-E0063','2025-08','22','0','3450','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0064','SIM-E0064','2025-08','23','0','4656','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0065','SIM-E0065','2025-08','17','2','5219','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0066','SIM-E0066','2025-08','17','0','4517','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0067','SIM-E0067','2025-08','23','3','5430','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0068','SIM-E0068','2025-08','20','0','5748','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0069','SIM-E0069','2025-08','16','3','3407','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0070','SIM-E0070','2025-08','17','0','2669','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0071','SIM-E0071','2025-08','18','2','5610','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0072','SIM-E0072','2025-08','24','0','4750','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0073','SIM-E0073','2025-08','21','0','5260','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0074','SIM-E0074','2025-08','20','0','3339','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0075','SIM-E0075','2025-08','20','0','3723','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0076','SIM-E0076','2025-08','23','1','5762','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0077','SIM-E0077','2025-08','22','0','2879','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0078','SIM-E0078','2025-08','16','0','5362','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0079','SIM-E0079','2025-08','23','2','3487','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0080','SIM-E0080','2025-08','21','0','5396','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0081','SIM-E0081','2025-08','17','0','4957','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0082','SIM-E0082','2025-08','24','0','5702','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0083','SIM-E0083','2025-08','21','3','5838','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0084','SIM-E0084','2025-08','16','0','5257','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0085','SIM-E0085','2025-08','23','3','3145','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0086','SIM-E0086','2025-08','18','1','3397','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0087','SIM-E0087','2025-08','18','0','4409','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0088','SIM-E0088','2025-08','20','0','5153','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0089','SIM-E0089','2025-08','21','0','5947','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0090','SIM-E0090','2025-08','16','0','5466','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0091','SIM-E0091','2025-08','16','0','3585','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0092','SIM-E0092','2025-08','24','0','4213','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0093','SIM-E0093','2025-08','22','0','3094','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0094','SIM-E0094','2025-08','22','2','3375','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0095','SIM-E0095','2025-08','23','0','5873','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0096','SIM-E0096','2025-08','19','0','3806','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0097','SIM-E0097','2025-08','17','2','3274','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0098','SIM-E0098','2025-08','18','3','5387','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0099','SIM-E0099','2025-08','22','0','3719','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0100','SIM-E0100','2025-08','22','0','2437','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0101','SIM-E0101','2025-08','20','0','3392','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0102','SIM-E0102','2025-08','24','0','2644','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0103','SIM-E0103','2025-08','17','0','5424','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0104','SIM-E0104','2025-08','19','0','4044','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0105','SIM-E0105','2025-08','16','0','2574','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0106','SIM-E0106','2025-08','18','2','4918','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0107','SIM-E0107','2025-08','22','0','4143','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0108','SIM-E0108','2025-08','24','3','4628','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0109','SIM-E0109','2025-08','19','0','5012','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0110','SIM-E0110','2025-08','16','0','5211','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0111','SIM-E0111','2025-08','22','3','5793','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0112','SIM-E0112','2025-08','17','0','2658','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0113','SIM-E0113','2025-08','18','0','5764','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0114','SIM-E0114','2025-08','16','2','4734','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0115','SIM-E0115','2025-08','18','0','4599','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0116','SIM-E0116','2025-08','23','0','2707','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0117','SIM-E0117','2025-08','19','0','4755','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0118','SIM-E0118','2025-08','23','0','2824','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0119','SIM-E0119','2025-08','21','1','4898','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0120','SIM-E0120','2025-08','17','0','5415','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0121','SIM-E0121','2025-08','21','0','4450','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0122','SIM-E0122','2025-08','22','0','3143','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0123','SIM-E0123','2025-08','22','0','3102','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0124','SIM-E0124','2025-08','23','0','3676','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0125','SIM-E0125','2025-08','17','0','5075','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0126','SIM-E0126','2025-08','20','0','4651','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0127','SIM-E0127','2025-08','20','0','5723','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0128','SIM-E0128','2025-08','16','0','3941','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0129','SIM-E0129','2025-08','16','0','4416','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0130','SIM-E0130','2025-08','20','0','2401','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0131','SIM-E0131','2025-08','16','0','5272','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0132','SIM-E0132','2025-08','23','0','4599','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0133','SIM-E0133','2025-08','21','0','4255','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0134','SIM-E0134','2025-08','18','0','3915','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0135','SIM-E0135','2025-08','20','0','5816','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0136','SIM-E0136','2025-08','22','1','4329','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0137','SIM-E0137','2025-08','23','3','5215','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0138','SIM-E0138','2025-08','16','0','3647','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0139','SIM-E0139','2025-08','18','0','2656','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0140','SIM-E0140','2025-08','18','0','5556','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0141','SIM-E0141','2025-08','18','0','5214','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0142','SIM-E0142','2025-08','21','0','5477','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0143','SIM-E0143','2025-08','21','0','3205','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0144','SIM-E0144','2025-08','20','0','4242','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0145','SIM-E0145','2025-08','21','0','5603','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0146','SIM-E0146','2025-08','18','0','4607','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0147','SIM-E0147','2025-08','18','0','3384','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0148','SIM-E0148','2025-08','21','0','4107','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0149','SIM-E0149','2025-08','21','0','3258','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0150','SIM-E0150','2025-08','16','0','3994','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0151','SIM-E0151','2025-08','17','2','5936','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0152','SIM-E0152','2025-08','19','1','2603','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0153','SIM-E0153','2025-08','21','0','5994','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0154','SIM-E0154','2025-08','17','0','4051','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0155','SIM-E0155','2025-08','16','1','5955','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0156','SIM-E0156','2025-08','21','2','4436','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0157','SIM-E0157','2025-08','23','0','4329','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0158','SIM-E0158','2025-08','20','0','3067','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0159','SIM-E0159','2025-08','18','3','4706','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0160','SIM-E0160','2025-08','20','0','5110','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0161','SIM-E0161','2025-08','18','0','3504','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0162','SIM-E0162','2025-08','17','0','5031','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0163','SIM-E0163','2025-08','19','0','3830','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0164','SIM-E0164','2025-08','20','3','4823','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0165','SIM-E0165','2025-08','22','0','3398','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0166','SIM-E0166','2025-08','17','0','5155','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0167','SIM-E0167','2025-08','22','0','2661','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0168','SIM-E0168','2025-08','20','0','2809','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0169','SIM-E0169','2025-08','17','0','4091','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0170','SIM-E0170','2025-08','24','0','4056','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0171','SIM-E0171','2025-08','19','0','4408','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0172','SIM-E0172','2025-08','23','0','3542','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0173','SIM-E0173','2025-08','22','0','3652','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0174','SIM-E0174','2025-08','23','0','2614','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0175','SIM-E0175','2025-08','23','0','5308','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0176','SIM-E0176','2025-08','23','0','4946','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0177','SIM-E0177','2025-08','18','0','4710','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0178','SIM-E0178','2025-08','19','0','4923','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0179','SIM-E0179','2025-08','22','0','3252','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0180','SIM-E0180','2025-08','21','0','2700','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0181','SIM-E0181','2025-08','24','0','3635','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0182','SIM-E0182','2025-08','23','0','4933','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0183','SIM-E0183','2025-08','17','0','4333','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0184','SIM-E0184','2025-08','18','0','5712','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0185','SIM-E0185','2025-08','24','0','5171','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0186','SIM-E0186','2025-08','20','0','2524','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0187','SIM-E0187','2025-08','19','0','3183','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0188','SIM-E0188','2025-08','24','0','5047','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0189','SIM-E0189','2025-08','18','2','2483','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0190','SIM-E0190','2025-08','24','0','4334','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0191','SIM-E0191','2025-08','23','2','3707','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0192','SIM-E0192','2025-08','24','0','5910','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0193','SIM-E0193','2025-08','23','0','2417','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0194','SIM-E0194','2025-08','22','0','2952','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0195','SIM-E0195','2025-08','21','0','3410','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0196','SIM-E0196','2025-08','24','0','5265','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0197','SIM-E0197','2025-08','22','0','5615','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0198','SIM-E0198','2025-08','23','0','5868','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0199','SIM-E0199','2025-08','16','0','2920','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0200','SIM-E0200','2025-08','20','0','5633','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0201','SIM-E0201','2025-08','19','0','3695','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0202','SIM-E0202','2025-08','16','0','2919','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0203','SIM-E0203','2025-08','22','0','5097','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0204','SIM-E0204','2025-08','22','0','4453','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0205','SIM-E0205','2025-08','23','0','3526','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0206','SIM-E0206','2025-08','24','1','2893','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0207','SIM-E0207','2025-08','24','0','3936','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0208','SIM-E0208','2025-08','16','0','4666','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0209','SIM-E0209','2025-08','19','0','5024','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0210','SIM-E0210','2025-08','22','0','3665','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0211','SIM-E0211','2025-08','21','0','3367','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0212','SIM-E0212','2025-08','21','0','4841','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0213','SIM-E0213','2025-08','22','0','4060','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0214','SIM-E0214','2025-08','23','0','3771','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0215','SIM-E0215','2025-08','16','0','4529','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0216','SIM-E0216','2025-08','21','0','3848','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0217','SIM-E0217','2025-08','22','0','5861','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0218','SIM-E0218','2025-08','19','0','3113','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0219','SIM-E0219','2025-08','20','0','5833','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0220','SIM-E0220','2025-08','16','0','4461','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0221','SIM-E0221','2025-08','22','0','4984','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0222','SIM-E0222','2025-08','20','0','5203','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0223','SIM-E0223','2025-08','21','0','3550','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0224','SIM-E0224','2025-08','22','0','3586','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0225','SIM-E0225','2025-08','23','0','4574','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0226','SIM-E0226','2025-08','22','0','3084','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0227','SIM-E0227','2025-08','21','0','4060','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0228','SIM-E0228','2025-08','24','0','4876','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0229','SIM-E0229','2025-08','16','0','4547','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0230','SIM-E0230','2025-08','20','0','3888','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0231','SIM-E0231','2025-08','21','0','4545','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0232','SIM-E0232','2025-08','21','0','4212','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0233','SIM-E0233','2025-08','17','0','4616','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0234','SIM-E0234','2025-08','23','0','3098','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0235','SIM-E0235','2025-08','20','0','2610','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0236','SIM-E0236','2025-08','16','0','5238','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0237','SIM-E0237','2025-08','21','2','4841','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0238','SIM-E0238','2025-08','22','0','5325','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0239','SIM-E0239','2025-08','16','0','3478','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-08-0240','SIM-E0240','2025-08','18','0','5170','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0001','SIM-E0001','2025-09','21','2','5892','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0002','SIM-E0002','2025-09','16','0','3349','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0003','SIM-E0003','2025-09','23','0','3927','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0004','SIM-E0004','2025-09','20','0','3493','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0005','SIM-E0005','2025-09','16','2','5870','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0006','SIM-E0006','2025-09','20','0','4349','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0007','SIM-E0007','2025-09','17','3','2651','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0008','SIM-E0008','2025-09','20','0','4625','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0009','SIM-E0009','2025-09','16','3','5408','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0010','SIM-E0010','2025-09','18','0','3134','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0011','SIM-E0011','2025-09','23','0','5353','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0012','SIM-E0012','2025-09','21','0','5415','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0013','SIM-E0013','2025-09','23','0','2519','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0014','SIM-E0014','2025-09','22','0','3175','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0015','SIM-E0015','2025-09','20','0','4152','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0016','SIM-E0016','2025-09','20','0','3013','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0017','SIM-E0017','2025-09','18','0','3436','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0018','SIM-E0018','2025-09','24','0','5389','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0019','SIM-E0019','2025-09','23','0','4652','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0020','SIM-E0020','2025-09','22','0','4811','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0021','SIM-E0021','2025-09','21','0','5272','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0022','SIM-E0022','2025-09','17','0','3846','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0023','SIM-E0023','2025-09','20','3','4860','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0024','SIM-E0024','2025-09','23','0','4412','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0025','SIM-E0025','2025-09','22','0','3978','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0026','SIM-E0026','2025-09','19','0','5042','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0027','SIM-E0027','2025-09','16','0','4744','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0028','SIM-E0028','2025-09','16','0','4264','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0029','SIM-E0029','2025-09','20','0','3975','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0030','SIM-E0030','2025-09','23','0','4515','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0031','SIM-E0031','2025-09','23','0','5551','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0032','SIM-E0032','2025-09','19','0','5779','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0033','SIM-E0033','2025-09','17','0','3743','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0034','SIM-E0034','2025-09','21','0','3511','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0035','SIM-E0035','2025-09','18','2','5930','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0036','SIM-E0036','2025-09','16','0','3999','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0037','SIM-E0037','2025-09','20','1','4930','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0038','SIM-E0038','2025-09','21','0','3754','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0039','SIM-E0039','2025-09','22','1','4234','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0040','SIM-E0040','2025-09','18','0','3762','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0041','SIM-E0041','2025-09','20','3','4780','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0042','SIM-E0042','2025-09','23','0','5313','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0043','SIM-E0043','2025-09','21','0','5726','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0044','SIM-E0044','2025-09','24','0','3696','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0045','SIM-E0045','2025-09','21','0','2454','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0046','SIM-E0046','2025-09','23','0','2634','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0047','SIM-E0047','2025-09','23','1','3324','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0048','SIM-E0048','2025-09','17','0','3109','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0049','SIM-E0049','2025-09','19','0','4284','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0050','SIM-E0050','2025-09','21','0','2712','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0051','SIM-E0051','2025-09','18','1','5580','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0052','SIM-E0052','2025-09','19','3','5990','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0053','SIM-E0053','2025-09','21','0','4450','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0054','SIM-E0054','2025-09','22','0','4729','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0055','SIM-E0055','2025-09','21','0','3457','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0056','SIM-E0056','2025-09','24','0','4336','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0057','SIM-E0057','2025-09','22','0','4314','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0058','SIM-E0058','2025-09','19','2','3581','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0059','SIM-E0059','2025-09','16','0','5788','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0060','SIM-E0060','2025-09','18','0','4565','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0061','SIM-E0061','2025-09','21','0','5801','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0062','SIM-E0062','2025-09','17','0','5405','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0063','SIM-E0063','2025-09','20','0','4895','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0064','SIM-E0064','2025-09','18','0','2829','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0065','SIM-E0065','2025-09','19','0','3534','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0066','SIM-E0066','2025-09','22','0','2857','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0067','SIM-E0067','2025-09','20','0','3205','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0068','SIM-E0068','2025-09','23','0','5389','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0069','SIM-E0069','2025-09','19','0','4191','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0070','SIM-E0070','2025-09','18','0','3741','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0071','SIM-E0071','2025-09','18','0','3926','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0072','SIM-E0072','2025-09','19','0','4025','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0073','SIM-E0073','2025-09','19','1','3776','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0074','SIM-E0074','2025-09','23','0','3003','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0075','SIM-E0075','2025-09','22','0','5978','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0076','SIM-E0076','2025-09','24','0','5710','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0077','SIM-E0077','2025-09','22','3','2719','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0078','SIM-E0078','2025-09','18','0','4171','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0079','SIM-E0079','2025-09','23','3','3136','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0080','SIM-E0080','2025-09','21','0','4465','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0081','SIM-E0081','2025-09','16','0','4321','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0082','SIM-E0082','2025-09','21','3','5216','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0083','SIM-E0083','2025-09','16','0','2565','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0084','SIM-E0084','2025-09','17','0','2577','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0085','SIM-E0085','2025-09','16','0','3227','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0086','SIM-E0086','2025-09','18','1','3595','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0087','SIM-E0087','2025-09','21','0','4768','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0088','SIM-E0088','2025-09','22','3','5922','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0089','SIM-E0089','2025-09','21','0','4693','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0090','SIM-E0090','2025-09','21','0','5866','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0091','SIM-E0091','2025-09','22','1','5248','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0092','SIM-E0092','2025-09','19','0','4142','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0093','SIM-E0093','2025-09','19','0','5019','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0094','SIM-E0094','2025-09','19','0','2662','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0095','SIM-E0095','2025-09','21','0','2867','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0096','SIM-E0096','2025-09','16','2','3666','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0097','SIM-E0097','2025-09','18','0','5675','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0098','SIM-E0098','2025-09','22','0','5170','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0099','SIM-E0099','2025-09','23','0','3878','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0100','SIM-E0100','2025-09','17','0','2704','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0101','SIM-E0101','2025-09','24','0','3231','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0102','SIM-E0102','2025-09','20','1','4312','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0103','SIM-E0103','2025-09','24','0','4288','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0104','SIM-E0104','2025-09','23','2','3110','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0105','SIM-E0105','2025-09','22','0','4419','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0106','SIM-E0106','2025-09','21','0','3549','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0107','SIM-E0107','2025-09','22','0','5436','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0108','SIM-E0108','2025-09','19','0','5609','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0109','SIM-E0109','2025-09','24','0','5273','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0110','SIM-E0110','2025-09','19','0','5526','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0111','SIM-E0111','2025-09','22','0','4584','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0112','SIM-E0112','2025-09','22','0','5567','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0113','SIM-E0113','2025-09','16','0','4518','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0114','SIM-E0114','2025-09','20','0','3270','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0115','SIM-E0115','2025-09','22','0','4911','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0116','SIM-E0116','2025-09','22','3','3497','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0117','SIM-E0117','2025-09','19','3','3540','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0118','SIM-E0118','2025-09','19','0','5218','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0119','SIM-E0119','2025-09','19','0','4844','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0120','SIM-E0120','2025-09','19','0','3115','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0121','SIM-E0121','2025-09','22','0','2623','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0122','SIM-E0122','2025-09','20','0','4556','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0123','SIM-E0123','2025-09','16','0','4819','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0124','SIM-E0124','2025-09','21','0','4114','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0125','SIM-E0125','2025-09','22','1','5350','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0126','SIM-E0126','2025-09','23','0','3236','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0127','SIM-E0127','2025-09','17','1','3696','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0128','SIM-E0128','2025-09','21','0','2400','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0129','SIM-E0129','2025-09','22','0','3195','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0130','SIM-E0130','2025-09','16','0','5433','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0131','SIM-E0131','2025-09','21','0','3049','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0132','SIM-E0132','2025-09','24','0','4278','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0133','SIM-E0133','2025-09','21','1','4087','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0134','SIM-E0134','2025-09','20','0','3304','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0135','SIM-E0135','2025-09','24','0','4980','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0136','SIM-E0136','2025-09','18','0','3136','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0137','SIM-E0137','2025-09','16','0','5110','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0138','SIM-E0138','2025-09','19','0','2685','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0139','SIM-E0139','2025-09','22','1','5271','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0140','SIM-E0140','2025-09','21','0','2815','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0141','SIM-E0141','2025-09','24','0','3352','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0142','SIM-E0142','2025-09','18','0','5901','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0143','SIM-E0143','2025-09','21','0','3551','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0144','SIM-E0144','2025-09','20','0','3683','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0145','SIM-E0145','2025-09','22','1','3787','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0146','SIM-E0146','2025-09','17','0','3623','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0147','SIM-E0147','2025-09','19','0','5696','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0148','SIM-E0148','2025-09','24','0','3918','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0149','SIM-E0149','2025-09','24','0','5315','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0150','SIM-E0150','2025-09','23','0','5987','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0151','SIM-E0151','2025-09','20','3','3512','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0152','SIM-E0152','2025-09','22','1','3563','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0153','SIM-E0153','2025-09','24','0','2918','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0154','SIM-E0154','2025-09','19','0','2434','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0155','SIM-E0155','2025-09','21','0','2612','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0156','SIM-E0156','2025-09','21','0','2604','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0157','SIM-E0157','2025-09','17','0','3813','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0158','SIM-E0158','2025-09','24','0','5567','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0159','SIM-E0159','2025-09','16','0','4155','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0160','SIM-E0160','2025-09','16','0','2424','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0161','SIM-E0161','2025-09','19','0','2934','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0162','SIM-E0162','2025-09','22','0','4444','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0163','SIM-E0163','2025-09','23','0','3548','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0164','SIM-E0164','2025-09','20','2','4572','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0165','SIM-E0165','2025-09','19','0','3161','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0166','SIM-E0166','2025-09','18','0','3803','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0167','SIM-E0167','2025-09','22','0','4463','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0168','SIM-E0168','2025-09','21','0','5643','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0169','SIM-E0169','2025-09','20','0','3060','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0170','SIM-E0170','2025-09','20','0','4485','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0171','SIM-E0171','2025-09','24','0','3631','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0172','SIM-E0172','2025-09','17','0','5830','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0173','SIM-E0173','2025-09','17','0','3585','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0174','SIM-E0174','2025-09','24','1','5246','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0175','SIM-E0175','2025-09','19','0','4283','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0176','SIM-E0176','2025-09','16','0','3570','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0177','SIM-E0177','2025-09','16','0','3002','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0178','SIM-E0178','2025-09','21','0','4942','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0179','SIM-E0179','2025-09','21','0','4693','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0180','SIM-E0180','2025-09','17','0','2689','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0181','SIM-E0181','2025-09','17','0','5208','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0182','SIM-E0182','2025-09','22','0','2750','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0183','SIM-E0183','2025-09','23','0','4350','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0184','SIM-E0184','2025-09','23','0','3906','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0185','SIM-E0185','2025-09','23','0','3813','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0186','SIM-E0186','2025-09','19','0','5970','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0187','SIM-E0187','2025-09','22','3','5343','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0188','SIM-E0188','2025-09','16','0','4692','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0189','SIM-E0189','2025-09','17','0','5565','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0190','SIM-E0190','2025-09','24','0','5767','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0191','SIM-E0191','2025-09','19','0','3636','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0192','SIM-E0192','2025-09','24','0','5999','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0193','SIM-E0193','2025-09','18','0','5290','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0194','SIM-E0194','2025-09','21','0','4597','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0195','SIM-E0195','2025-09','20','0','3756','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0196','SIM-E0196','2025-09','16','0','4124','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0197','SIM-E0197','2025-09','17','0','4838','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0198','SIM-E0198','2025-09','19','0','5433','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0199','SIM-E0199','2025-09','21','0','4724','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0200','SIM-E0200','2025-09','22','0','2582','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0201','SIM-E0201','2025-09','16','0','2676','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0202','SIM-E0202','2025-09','24','2','2684','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0203','SIM-E0203','2025-09','20','0','3231','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0204','SIM-E0204','2025-09','22','0','4242','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0205','SIM-E0205','2025-09','20','0','3578','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0206','SIM-E0206','2025-09','22','2','2790','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0207','SIM-E0207','2025-09','16','0','5426','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0208','SIM-E0208','2025-09','22','0','4788','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0209','SIM-E0209','2025-09','21','1','3061','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0210','SIM-E0210','2025-09','22','0','3063','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0211','SIM-E0211','2025-09','20','0','5653','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0212','SIM-E0212','2025-09','17','0','3370','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0213','SIM-E0213','2025-09','21','0','2462','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0214','SIM-E0214','2025-09','20','0','3024','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0215','SIM-E0215','2025-09','24','0','3982','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0216','SIM-E0216','2025-09','24','0','2618','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0217','SIM-E0217','2025-09','18','0','2963','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0218','SIM-E0218','2025-09','22','0','4319','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0219','SIM-E0219','2025-09','19','0','4275','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0220','SIM-E0220','2025-09','24','0','4121','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0221','SIM-E0221','2025-09','20','2','2764','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0222','SIM-E0222','2025-09','21','0','4981','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0223','SIM-E0223','2025-09','24','1','4248','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0224','SIM-E0224','2025-09','18','0','3986','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0225','SIM-E0225','2025-09','18','0','5356','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0226','SIM-E0226','2025-09','22','3','4793','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0227','SIM-E0227','2025-09','21','0','2829','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0228','SIM-E0228','2025-09','22','0','5473','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0229','SIM-E0229','2025-09','17','0','4515','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0230','SIM-E0230','2025-09','24','0','3405','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0231','SIM-E0231','2025-09','21','0','4472','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0232','SIM-E0232','2025-09','17','0','2899','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0233','SIM-E0233','2025-09','18','0','3138','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0234','SIM-E0234','2025-09','18','2','4213','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0235','SIM-E0235','2025-09','17','0','4074','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0236','SIM-E0236','2025-09','21','0','5915','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0237','SIM-E0237','2025-09','22','0','2428','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0238','SIM-E0238','2025-09','19','2','4342','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0239','SIM-E0239','2025-09','18','0','5049','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-09-0240','SIM-E0240','2025-09','19','0','5191','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0001','SIM-E0001','2025-10','18','2','4024','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0002','SIM-E0002','2025-10','16','0','5640','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0003','SIM-E0003','2025-10','19','0','5571','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0004','SIM-E0004','2025-10','21','0','3709','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0005','SIM-E0005','2025-10','23','0','3173','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0006','SIM-E0006','2025-10','17','2','4069','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0007','SIM-E0007','2025-10','18','0','5822','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0008','SIM-E0008','2025-10','21','2','2569','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0009','SIM-E0009','2025-10','19','0','2507','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0010','SIM-E0010','2025-10','22','0','4738','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0011','SIM-E0011','2025-10','20','0','2709','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0012','SIM-E0012','2025-10','16','0','4406','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0013','SIM-E0013','2025-10','16','0','4738','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0014','SIM-E0014','2025-10','18','0','4121','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0015','SIM-E0015','2025-10','21','0','3482','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0016','SIM-E0016','2025-10','17','0','3587','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0017','SIM-E0017','2025-10','22','2','4452','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0018','SIM-E0018','2025-10','19','0','3706','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0019','SIM-E0019','2025-10','24','0','3641','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0020','SIM-E0020','2025-10','20','0','5396','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0021','SIM-E0021','2025-10','22','0','4755','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0022','SIM-E0022','2025-10','16','0','5966','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0023','SIM-E0023','2025-10','22','0','5673','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0024','SIM-E0024','2025-10','22','3','5445','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0025','SIM-E0025','2025-10','17','3','3100','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0026','SIM-E0026','2025-10','16','3','4627','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0027','SIM-E0027','2025-10','21','0','2801','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0028','SIM-E0028','2025-10','17','0','4480','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0029','SIM-E0029','2025-10','23','0','5294','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0030','SIM-E0030','2025-10','24','0','5341','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0031','SIM-E0031','2025-10','24','1','4239','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0032','SIM-E0032','2025-10','21','0','3722','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0033','SIM-E0033','2025-10','20','2','5123','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0034','SIM-E0034','2025-10','20','0','2966','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0035','SIM-E0035','2025-10','16','0','3340','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0036','SIM-E0036','2025-10','22','0','4119','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0037','SIM-E0037','2025-10','17','0','5097','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0038','SIM-E0038','2025-10','23','0','3379','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0039','SIM-E0039','2025-10','19','0','5685','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0040','SIM-E0040','2025-10','20','0','4519','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0041','SIM-E0041','2025-10','18','0','3727','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0042','SIM-E0042','2025-10','24','2','5927','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0043','SIM-E0043','2025-10','24','2','4529','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0044','SIM-E0044','2025-10','19','0','5897','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0045','SIM-E0045','2025-10','24','0','2965','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0046','SIM-E0046','2025-10','17','0','4872','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0047','SIM-E0047','2025-10','16','0','2538','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0048','SIM-E0048','2025-10','18','0','5655','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0049','SIM-E0049','2025-10','24','0','5140','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0050','SIM-E0050','2025-10','17','0','5163','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0051','SIM-E0051','2025-10','16','2','3700','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0052','SIM-E0052','2025-10','21','0','2673','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0053','SIM-E0053','2025-10','17','0','2592','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0054','SIM-E0054','2025-10','22','0','4438','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0055','SIM-E0055','2025-10','17','0','2408','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0056','SIM-E0056','2025-10','18','0','5749','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0057','SIM-E0057','2025-10','22','0','5845','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0058','SIM-E0058','2025-10','16','0','3205','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0059','SIM-E0059','2025-10','23','0','5943','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0060','SIM-E0060','2025-10','20','0','2983','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0061','SIM-E0061','2025-10','20','2','4711','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0062','SIM-E0062','2025-10','20','0','3295','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0063','SIM-E0063','2025-10','18','0','5575','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0064','SIM-E0064','2025-10','16','2','2972','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0065','SIM-E0065','2025-10','18','0','3676','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0066','SIM-E0066','2025-10','16','1','4875','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0067','SIM-E0067','2025-10','21','2','2746','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0068','SIM-E0068','2025-10','18','0','5304','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0069','SIM-E0069','2025-10','21','0','3166','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0070','SIM-E0070','2025-10','24','0','5451','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0071','SIM-E0071','2025-10','17','0','4156','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0072','SIM-E0072','2025-10','19','0','2956','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0073','SIM-E0073','2025-10','23','0','5526','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0074','SIM-E0074','2025-10','21','0','5146','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0075','SIM-E0075','2025-10','22','0','5933','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0076','SIM-E0076','2025-10','20','1','5846','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0077','SIM-E0077','2025-10','22','0','3203','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0078','SIM-E0078','2025-10','21','2','4219','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0079','SIM-E0079','2025-10','19','0','5241','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0080','SIM-E0080','2025-10','23','0','4004','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0081','SIM-E0081','2025-10','23','0','3082','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0082','SIM-E0082','2025-10','19','3','4574','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0083','SIM-E0083','2025-10','17','0','2519','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0084','SIM-E0084','2025-10','23','0','5419','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0085','SIM-E0085','2025-10','23','0','5740','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0086','SIM-E0086','2025-10','21','2','5201','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0087','SIM-E0087','2025-10','22','0','3107','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0088','SIM-E0088','2025-10','16','0','2565','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0089','SIM-E0089','2025-10','19','0','2866','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0090','SIM-E0090','2025-10','17','0','3413','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0091','SIM-E0091','2025-10','17','0','3584','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0092','SIM-E0092','2025-10','18','3','3634','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0093','SIM-E0093','2025-10','18','0','2704','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0094','SIM-E0094','2025-10','20','0','4050','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0095','SIM-E0095','2025-10','21','0','5692','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0096','SIM-E0096','2025-10','24','0','4981','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0097','SIM-E0097','2025-10','20','0','3475','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0098','SIM-E0098','2025-10','17','0','3015','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0099','SIM-E0099','2025-10','16','2','5231','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0100','SIM-E0100','2025-10','19','0','5781','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0101','SIM-E0101','2025-10','20','0','4770','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0102','SIM-E0102','2025-10','21','0','5060','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0103','SIM-E0103','2025-10','23','2','4931','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0104','SIM-E0104','2025-10','17','3','3694','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0105','SIM-E0105','2025-10','22','0','3413','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0106','SIM-E0106','2025-10','24','0','5555','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0107','SIM-E0107','2025-10','22','0','5866','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0108','SIM-E0108','2025-10','19','0','4221','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0109','SIM-E0109','2025-10','17','3','2989','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0110','SIM-E0110','2025-10','21','0','4744','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0111','SIM-E0111','2025-10','19','0','4615','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0112','SIM-E0112','2025-10','22','0','4072','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0113','SIM-E0113','2025-10','16','2','5231','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0114','SIM-E0114','2025-10','22','0','5636','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0115','SIM-E0115','2025-10','19','0','5071','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0116','SIM-E0116','2025-10','21','0','3025','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0117','SIM-E0117','2025-10','19','0','4125','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0118','SIM-E0118','2025-10','18','0','4199','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0119','SIM-E0119','2025-10','21','0','3188','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0120','SIM-E0120','2025-10','17','0','2680','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0121','SIM-E0121','2025-10','23','0','3122','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0122','SIM-E0122','2025-10','18','0','5398','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0123','SIM-E0123','2025-10','19','0','4548','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0124','SIM-E0124','2025-10','16','0','5431','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0125','SIM-E0125','2025-10','24','2','2518','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0126','SIM-E0126','2025-10','21','0','3801','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0127','SIM-E0127','2025-10','18','0','3456','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0128','SIM-E0128','2025-10','21','0','4442','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0129','SIM-E0129','2025-10','22','0','2748','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0130','SIM-E0130','2025-10','16','0','5621','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0131','SIM-E0131','2025-10','17','3','2810','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0132','SIM-E0132','2025-10','23','0','5023','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0133','SIM-E0133','2025-10','22','0','4735','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0134','SIM-E0134','2025-10','18','0','5028','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0135','SIM-E0135','2025-10','17','0','3249','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0136','SIM-E0136','2025-10','20','0','3846','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0137','SIM-E0137','2025-10','19','2','4231','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0138','SIM-E0138','2025-10','19','0','4213','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0139','SIM-E0139','2025-10','22','0','2688','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0140','SIM-E0140','2025-10','22','0','3357','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0141','SIM-E0141','2025-10','20','0','3611','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0142','SIM-E0142','2025-10','16','3','5145','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0143','SIM-E0143','2025-10','16','0','3782','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0144','SIM-E0144','2025-10','20','1','3647','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0145','SIM-E0145','2025-10','16','0','4097','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0146','SIM-E0146','2025-10','16','0','5794','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0147','SIM-E0147','2025-10','23','2','5684','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0148','SIM-E0148','2025-10','20','1','4846','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0149','SIM-E0149','2025-10','22','3','5441','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0150','SIM-E0150','2025-10','22','0','5247','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0151','SIM-E0151','2025-10','20','1','4451','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0152','SIM-E0152','2025-10','19','0','3865','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0153','SIM-E0153','2025-10','21','0','4504','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0154','SIM-E0154','2025-10','20','0','4432','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0155','SIM-E0155','2025-10','22','2','5244','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0156','SIM-E0156','2025-10','23','0','5811','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0157','SIM-E0157','2025-10','17','3','3636','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0158','SIM-E0158','2025-10','17','2','5246','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0159','SIM-E0159','2025-10','17','0','5734','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0160','SIM-E0160','2025-10','20','0','3173','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0161','SIM-E0161','2025-10','17','0','4027','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0162','SIM-E0162','2025-10','19','0','5816','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0163','SIM-E0163','2025-10','17','0','3828','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0164','SIM-E0164','2025-10','23','0','2918','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0165','SIM-E0165','2025-10','21','0','4198','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0166','SIM-E0166','2025-10','23','0','4571','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0167','SIM-E0167','2025-10','23','0','3550','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0168','SIM-E0168','2025-10','20','0','4755','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0169','SIM-E0169','2025-10','17','1','3757','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0170','SIM-E0170','2025-10','18','0','4899','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0171','SIM-E0171','2025-10','24','0','4715','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0172','SIM-E0172','2025-10','23','0','2571','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0173','SIM-E0173','2025-10','22','0','4733','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0174','SIM-E0174','2025-10','24','0','3528','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0175','SIM-E0175','2025-10','19','0','4621','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0176','SIM-E0176','2025-10','17','0','2890','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0177','SIM-E0177','2025-10','24','0','5959','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0178','SIM-E0178','2025-10','24','0','3872','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0179','SIM-E0179','2025-10','22','0','5264','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0180','SIM-E0180','2025-10','16','0','3385','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0181','SIM-E0181','2025-10','24','2','3871','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0182','SIM-E0182','2025-10','24','0','5111','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0183','SIM-E0183','2025-10','21','3','3330','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0184','SIM-E0184','2025-10','19','0','3967','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0185','SIM-E0185','2025-10','17','0','2565','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0186','SIM-E0186','2025-10','21','0','4986','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0187','SIM-E0187','2025-10','18','0','3502','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0188','SIM-E0188','2025-10','20','0','5163','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0189','SIM-E0189','2025-10','19','0','5824','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0190','SIM-E0190','2025-10','17','0','2972','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0191','SIM-E0191','2025-10','21','0','2921','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0192','SIM-E0192','2025-10','19','0','5180','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0193','SIM-E0193','2025-10','16','0','4738','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0194','SIM-E0194','2025-10','22','3','3970','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0195','SIM-E0195','2025-10','23','3','3966','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0196','SIM-E0196','2025-10','18','0','4608','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0197','SIM-E0197','2025-10','20','0','5524','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0198','SIM-E0198','2025-10','19','1','2471','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0199','SIM-E0199','2025-10','21','0','2501','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0200','SIM-E0200','2025-10','21','0','5509','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0201','SIM-E0201','2025-10','23','0','3502','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0202','SIM-E0202','2025-10','19','0','3145','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0203','SIM-E0203','2025-10','21','0','5323','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0204','SIM-E0204','2025-10','23','0','3513','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0205','SIM-E0205','2025-10','21','0','4850','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0206','SIM-E0206','2025-10','16','0','3549','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0207','SIM-E0207','2025-10','16','0','5891','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0208','SIM-E0208','2025-10','22','0','2949','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0209','SIM-E0209','2025-10','17','0','5952','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0210','SIM-E0210','2025-10','17','0','4281','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0211','SIM-E0211','2025-10','19','2','2903','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0212','SIM-E0212','2025-10','20','0','3238','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0213','SIM-E0213','2025-10','21','3','4493','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0214','SIM-E0214','2025-10','16','1','2829','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0215','SIM-E0215','2025-10','20','0','5237','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0216','SIM-E0216','2025-10','16','0','5764','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0217','SIM-E0217','2025-10','21','3','5938','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0218','SIM-E0218','2025-10','16','3','3299','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0219','SIM-E0219','2025-10','22','0','5153','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0220','SIM-E0220','2025-10','16','0','2930','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0221','SIM-E0221','2025-10','18','0','3316','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0222','SIM-E0222','2025-10','22','0','5948','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0223','SIM-E0223','2025-10','16','0','5311','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0224','SIM-E0224','2025-10','22','0','4829','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0225','SIM-E0225','2025-10','20','0','2503','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0226','SIM-E0226','2025-10','18','0','5470','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0227','SIM-E0227','2025-10','22','1','2864','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0228','SIM-E0228','2025-10','19','0','5514','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0229','SIM-E0229','2025-10','21','3','4102','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0230','SIM-E0230','2025-10','22','0','3754','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0231','SIM-E0231','2025-10','16','0','5484','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0232','SIM-E0232','2025-10','16','0','5396','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0233','SIM-E0233','2025-10','16','0','3786','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0234','SIM-E0234','2025-10','23','0','2596','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0235','SIM-E0235','2025-10','19','0','5329','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0236','SIM-E0236','2025-10','17','0','5353','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0237','SIM-E0237','2025-10','18','0','4755','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0238','SIM-E0238','2025-10','23','0','4109','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0239','SIM-E0239','2025-10','22','0','5853','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-10-0240','SIM-E0240','2025-10','24','0','2638','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0001','SIM-E0001','2025-11','24','0','3567','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0002','SIM-E0002','2025-11','22','0','5765','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0003','SIM-E0003','2025-11','21','0','4830','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0004','SIM-E0004','2025-11','21','1','4130','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0005','SIM-E0005','2025-11','17','0','2875','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0006','SIM-E0006','2025-11','21','0','3039','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0007','SIM-E0007','2025-11','18','0','4824','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0008','SIM-E0008','2025-11','19','0','3742','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0009','SIM-E0009','2025-11','20','0','2731','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0010','SIM-E0010','2025-11','20','0','4170','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0011','SIM-E0011','2025-11','19','0','4242','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0012','SIM-E0012','2025-11','18','0','5084','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0013','SIM-E0013','2025-11','16','0','5345','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0014','SIM-E0014','2025-11','19','1','4318','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0015','SIM-E0015','2025-11','24','2','5669','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0016','SIM-E0016','2025-11','20','0','2487','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0017','SIM-E0017','2025-11','23','0','3050','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0018','SIM-E0018','2025-11','24','0','5044','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0019','SIM-E0019','2025-11','24','0','5346','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0020','SIM-E0020','2025-11','16','0','3520','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0021','SIM-E0021','2025-11','19','0','3370','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0022','SIM-E0022','2025-11','21','0','3385','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0023','SIM-E0023','2025-11','20','0','4383','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0024','SIM-E0024','2025-11','23','0','5944','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0025','SIM-E0025','2025-11','19','0','3932','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0026','SIM-E0026','2025-11','20','0','3626','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0027','SIM-E0027','2025-11','21','0','5703','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0028','SIM-E0028','2025-11','16','0','4124','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0029','SIM-E0029','2025-11','21','0','5218','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0030','SIM-E0030','2025-11','23','0','4394','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0031','SIM-E0031','2025-11','24','0','4095','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0032','SIM-E0032','2025-11','17','1','3787','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0033','SIM-E0033','2025-11','17','0','5918','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0034','SIM-E0034','2025-11','19','0','5653','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0035','SIM-E0035','2025-11','23','0','2699','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0036','SIM-E0036','2025-11','21','3','5808','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0037','SIM-E0037','2025-11','19','0','3984','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0038','SIM-E0038','2025-11','19','0','5029','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0039','SIM-E0039','2025-11','23','0','5787','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0040','SIM-E0040','2025-11','17','0','3495','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0041','SIM-E0041','2025-11','16','0','5466','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0042','SIM-E0042','2025-11','23','0','2671','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0043','SIM-E0043','2025-11','24','0','5772','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0044','SIM-E0044','2025-11','20','0','3789','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0045','SIM-E0045','2025-11','19','0','3697','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0046','SIM-E0046','2025-11','18','2','2687','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0047','SIM-E0047','2025-11','19','0','2409','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0048','SIM-E0048','2025-11','16','0','4062','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0049','SIM-E0049','2025-11','16','0','3206','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0050','SIM-E0050','2025-11','20','0','3820','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0051','SIM-E0051','2025-11','24','0','4600','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0052','SIM-E0052','2025-11','21','2','2797','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0053','SIM-E0053','2025-11','19','0','2605','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0054','SIM-E0054','2025-11','17','0','3250','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0055','SIM-E0055','2025-11','21','0','3425','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0056','SIM-E0056','2025-11','22','3','3283','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0057','SIM-E0057','2025-11','21','0','5977','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0058','SIM-E0058','2025-11','24','0','4998','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0059','SIM-E0059','2025-11','20','0','2447','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0060','SIM-E0060','2025-11','24','0','4637','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0061','SIM-E0061','2025-11','22','0','4692','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0062','SIM-E0062','2025-11','24','0','3918','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0063','SIM-E0063','2025-11','17','0','5277','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0064','SIM-E0064','2025-11','20','0','5433','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0065','SIM-E0065','2025-11','17','0','5045','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0066','SIM-E0066','2025-11','23','0','4961','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0067','SIM-E0067','2025-11','17','0','3639','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0068','SIM-E0068','2025-11','21','0','5740','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0069','SIM-E0069','2025-11','16','0','5372','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0070','SIM-E0070','2025-11','18','0','3223','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0071','SIM-E0071','2025-11','20','0','5765','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0072','SIM-E0072','2025-11','18','0','4781','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0073','SIM-E0073','2025-11','19','0','5257','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0074','SIM-E0074','2025-11','24','0','5306','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0075','SIM-E0075','2025-11','18','2','3055','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0076','SIM-E0076','2025-11','18','0','4755','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0077','SIM-E0077','2025-11','16','0','2608','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0078','SIM-E0078','2025-11','21','0','4033','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0079','SIM-E0079','2025-11','16','0','3730','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0080','SIM-E0080','2025-11','18','0','4010','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0081','SIM-E0081','2025-11','16','0','4222','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0082','SIM-E0082','2025-11','22','0','4438','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0083','SIM-E0083','2025-11','21','0','3928','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0084','SIM-E0084','2025-11','20','0','3784','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0085','SIM-E0085','2025-11','24','0','4164','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0086','SIM-E0086','2025-11','24','0','5808','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0087','SIM-E0087','2025-11','17','0','5307','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0088','SIM-E0088','2025-11','17','0','4280','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0089','SIM-E0089','2025-11','21','2','3990','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0090','SIM-E0090','2025-11','21','0','3652','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0091','SIM-E0091','2025-11','23','0','3816','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0092','SIM-E0092','2025-11','22','0','4014','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0093','SIM-E0093','2025-11','18','0','4130','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0094','SIM-E0094','2025-11','23','1','4524','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0095','SIM-E0095','2025-11','18','0','2927','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0096','SIM-E0096','2025-11','19','0','5177','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0097','SIM-E0097','2025-11','23','0','5493','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0098','SIM-E0098','2025-11','20','0','3928','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0099','SIM-E0099','2025-11','19','0','4785','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0100','SIM-E0100','2025-11','23','0','3025','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0101','SIM-E0101','2025-11','24','0','4815','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0102','SIM-E0102','2025-11','18','0','2990','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0103','SIM-E0103','2025-11','16','0','5160','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0104','SIM-E0104','2025-11','21','0','5306','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0105','SIM-E0105','2025-11','18','0','5719','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0106','SIM-E0106','2025-11','22','0','5063','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0107','SIM-E0107','2025-11','16','2','3287','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0108','SIM-E0108','2025-11','18','0','4290','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0109','SIM-E0109','2025-11','22','0','3720','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0110','SIM-E0110','2025-11','18','0','4837','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0111','SIM-E0111','2025-11','18','0','5353','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0112','SIM-E0112','2025-11','24','0','5038','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0113','SIM-E0113','2025-11','19','0','4878','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0114','SIM-E0114','2025-11','19','1','4482','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0115','SIM-E0115','2025-11','20','1','5153','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0116','SIM-E0116','2025-11','17','0','5159','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0117','SIM-E0117','2025-11','23','0','2911','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0118','SIM-E0118','2025-11','16','0','4694','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0119','SIM-E0119','2025-11','17','0','4395','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0120','SIM-E0120','2025-11','22','0','4383','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0121','SIM-E0121','2025-11','20','0','3461','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0122','SIM-E0122','2025-11','19','0','2551','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0123','SIM-E0123','2025-11','24','0','3611','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0124','SIM-E0124','2025-11','23','0','5556','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0125','SIM-E0125','2025-11','24','0','3982','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0126','SIM-E0126','2025-11','19','0','3819','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0127','SIM-E0127','2025-11','17','2','2513','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0128','SIM-E0128','2025-11','21','0','3788','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0129','SIM-E0129','2025-11','17','0','4376','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0130','SIM-E0130','2025-11','22','0','5093','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0131','SIM-E0131','2025-11','19','1','2531','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0132','SIM-E0132','2025-11','22','0','2650','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0133','SIM-E0133','2025-11','21','0','2694','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0134','SIM-E0134','2025-11','16','0','2949','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0135','SIM-E0135','2025-11','16','3','3184','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0136','SIM-E0136','2025-11','22','0','5143','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0137','SIM-E0137','2025-11','21','0','4952','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0138','SIM-E0138','2025-11','23','0','2583','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0139','SIM-E0139','2025-11','21','0','3363','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0140','SIM-E0140','2025-11','22','0','2733','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0141','SIM-E0141','2025-11','18','0','3738','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0142','SIM-E0142','2025-11','19','0','4604','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0143','SIM-E0143','2025-11','21','0','2628','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0144','SIM-E0144','2025-11','16','0','5321','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0145','SIM-E0145','2025-11','19','0','4185','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0146','SIM-E0146','2025-11','16','0','3574','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0147','SIM-E0147','2025-11','19','0','5137','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0148','SIM-E0148','2025-11','21','0','4146','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0149','SIM-E0149','2025-11','23','0','3651','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0150','SIM-E0150','2025-11','24','0','4902','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0151','SIM-E0151','2025-11','20','0','2829','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0152','SIM-E0152','2025-11','19','0','5912','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0153','SIM-E0153','2025-11','17','0','3121','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0154','SIM-E0154','2025-11','22','0','4765','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0155','SIM-E0155','2025-11','17','0','3014','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0156','SIM-E0156','2025-11','21','0','3206','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0157','SIM-E0157','2025-11','22','0','5935','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0158','SIM-E0158','2025-11','19','0','3495','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0159','SIM-E0159','2025-11','19','0','4869','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0160','SIM-E0160','2025-11','20','0','3088','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0161','SIM-E0161','2025-11','23','2','4467','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0162','SIM-E0162','2025-11','23','0','4282','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0163','SIM-E0163','2025-11','16','0','2651','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0164','SIM-E0164','2025-11','24','0','4458','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0165','SIM-E0165','2025-11','24','0','5786','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0166','SIM-E0166','2025-11','24','0','2929','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0167','SIM-E0167','2025-11','19','0','3708','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0168','SIM-E0168','2025-11','19','0','5513','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0169','SIM-E0169','2025-11','20','2','3595','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0170','SIM-E0170','2025-11','21','0','5509','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0171','SIM-E0171','2025-11','16','3','2405','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0172','SIM-E0172','2025-11','18','0','4414','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0173','SIM-E0173','2025-11','18','0','4754','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0174','SIM-E0174','2025-11','22','0','2784','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0175','SIM-E0175','2025-11','17','0','4099','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0176','SIM-E0176','2025-11','24','0','5755','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0177','SIM-E0177','2025-11','24','2','2728','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0178','SIM-E0178','2025-11','24','0','5203','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0179','SIM-E0179','2025-11','17','0','2755','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0180','SIM-E0180','2025-11','23','0','4155','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0181','SIM-E0181','2025-11','16','0','5700','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0182','SIM-E0182','2025-11','16','0','4078','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0183','SIM-E0183','2025-11','18','0','4843','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0184','SIM-E0184','2025-11','19','0','4167','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0185','SIM-E0185','2025-11','19','0','3587','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0186','SIM-E0186','2025-11','23','0','5836','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0187','SIM-E0187','2025-11','23','0','3514','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0188','SIM-E0188','2025-11','16','3','3663','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0189','SIM-E0189','2025-11','17','0','4481','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0190','SIM-E0190','2025-11','21','0','3158','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0191','SIM-E0191','2025-11','17','0','3927','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0192','SIM-E0192','2025-11','22','0','5522','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0193','SIM-E0193','2025-11','16','2','2939','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0194','SIM-E0194','2025-11','21','0','4545','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0195','SIM-E0195','2025-11','21','0','2532','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0196','SIM-E0196','2025-11','17','0','2830','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0197','SIM-E0197','2025-11','16','0','5616','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0198','SIM-E0198','2025-11','24','0','3464','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0199','SIM-E0199','2025-11','24','2','3754','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0200','SIM-E0200','2025-11','16','0','5845','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0201','SIM-E0201','2025-11','16','3','2997','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0202','SIM-E0202','2025-11','20','0','3928','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0203','SIM-E0203','2025-11','24','0','5829','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0204','SIM-E0204','2025-11','21','0','5011','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0205','SIM-E0205','2025-11','21','0','5742','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0206','SIM-E0206','2025-11','22','0','2687','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0207','SIM-E0207','2025-11','20','0','3275','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0208','SIM-E0208','2025-11','21','1','2570','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0209','SIM-E0209','2025-11','20','0','5322','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0210','SIM-E0210','2025-11','22','0','5689','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0211','SIM-E0211','2025-11','22','0','3767','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0212','SIM-E0212','2025-11','19','0','4794','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0213','SIM-E0213','2025-11','20','3','3787','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0214','SIM-E0214','2025-11','22','0','5992','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0215','SIM-E0215','2025-11','22','0','4941','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0216','SIM-E0216','2025-11','17','0','5460','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0217','SIM-E0217','2025-11','18','0','2889','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0218','SIM-E0218','2025-11','17','3','5741','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0219','SIM-E0219','2025-11','23','0','3340','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0220','SIM-E0220','2025-11','19','0','5215','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0221','SIM-E0221','2025-11','18','2','5895','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0222','SIM-E0222','2025-11','23','3','5976','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0223','SIM-E0223','2025-11','20','0','5772','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0224','SIM-E0224','2025-11','17','0','5887','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0225','SIM-E0225','2025-11','18','0','5483','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0226','SIM-E0226','2025-11','22','0','4588','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0227','SIM-E0227','2025-11','19','0','3993','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0228','SIM-E0228','2025-11','19','0','3100','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0229','SIM-E0229','2025-11','16','0','3389','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0230','SIM-E0230','2025-11','24','0','2669','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0231','SIM-E0231','2025-11','22','0','4141','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0232','SIM-E0232','2025-11','20','0','4457','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0233','SIM-E0233','2025-11','16','0','3651','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0234','SIM-E0234','2025-11','16','0','4434','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0235','SIM-E0235','2025-11','19','0','3222','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0236','SIM-E0236','2025-11','19','0','2646','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0237','SIM-E0237','2025-11','20','3','5156','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0238','SIM-E0238','2025-11','22','0','4201','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0239','SIM-E0239','2025-11','17','3','5608','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-11-0240','SIM-E0240','2025-11','16','0','3509','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0001','SIM-E0001','2025-12','24','0','4169','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0002','SIM-E0002','2025-12','17','0','5024','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0003','SIM-E0003','2025-12','24','0','3036','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0004','SIM-E0004','2025-12','16','0','2674','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0005','SIM-E0005','2025-12','18','1','5083','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0006','SIM-E0006','2025-12','16','0','2679','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0007','SIM-E0007','2025-12','24','1','4956','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0008','SIM-E0008','2025-12','24','0','4306','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0009','SIM-E0009','2025-12','24','0','2986','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0010','SIM-E0010','2025-12','22','0','2819','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0011','SIM-E0011','2025-12','23','0','4387','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0012','SIM-E0012','2025-12','20','0','4746','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0013','SIM-E0013','2025-12','23','0','3643','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0014','SIM-E0014','2025-12','18','0','5411','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0015','SIM-E0015','2025-12','18','0','3164','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0016','SIM-E0016','2025-12','22','0','3990','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0017','SIM-E0017','2025-12','21','0','4349','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0018','SIM-E0018','2025-12','22','0','2490','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0019','SIM-E0019','2025-12','23','1','3582','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0020','SIM-E0020','2025-12','19','0','4116','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0021','SIM-E0021','2025-12','24','0','3164','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0022','SIM-E0022','2025-12','20','1','5990','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0023','SIM-E0023','2025-12','22','0','3024','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0024','SIM-E0024','2025-12','19','0','2983','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0025','SIM-E0025','2025-12','17','0','3380','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0026','SIM-E0026','2025-12','23','0','4822','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0027','SIM-E0027','2025-12','21','0','5242','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0028','SIM-E0028','2025-12','24','1','3523','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0029','SIM-E0029','2025-12','17','2','5429','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0030','SIM-E0030','2025-12','19','0','5556','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0031','SIM-E0031','2025-12','16','0','4857','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0032','SIM-E0032','2025-12','21','0','5208','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0033','SIM-E0033','2025-12','18','0','5789','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0034','SIM-E0034','2025-12','21','0','2495','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0035','SIM-E0035','2025-12','17','0','4767','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0036','SIM-E0036','2025-12','17','2','4196','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0037','SIM-E0037','2025-12','19','0','3226','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0038','SIM-E0038','2025-12','24','0','4001','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0039','SIM-E0039','2025-12','20','0','5718','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0040','SIM-E0040','2025-12','24','0','3228','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0041','SIM-E0041','2025-12','20','0','3898','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0042','SIM-E0042','2025-12','24','0','5607','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0043','SIM-E0043','2025-12','24','0','3978','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0044','SIM-E0044','2025-12','20','3','3005','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0045','SIM-E0045','2025-12','22','0','3168','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0046','SIM-E0046','2025-12','23','0','2685','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0047','SIM-E0047','2025-12','24','0','5075','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0048','SIM-E0048','2025-12','19','0','4539','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0049','SIM-E0049','2025-12','16','0','3146','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0050','SIM-E0050','2025-12','19','0','3951','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0051','SIM-E0051','2025-12','20','1','2503','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0052','SIM-E0052','2025-12','22','3','3630','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0053','SIM-E0053','2025-12','21','2','3377','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0054','SIM-E0054','2025-12','16','3','4221','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0055','SIM-E0055','2025-12','22','3','2959','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0056','SIM-E0056','2025-12','23','0','5706','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0057','SIM-E0057','2025-12','18','0','2442','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0058','SIM-E0058','2025-12','21','0','2410','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0059','SIM-E0059','2025-12','18','0','5066','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0060','SIM-E0060','2025-12','23','0','4424','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0061','SIM-E0061','2025-12','22','0','5008','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0062','SIM-E0062','2025-12','18','0','5815','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0063','SIM-E0063','2025-12','17','0','5265','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0064','SIM-E0064','2025-12','20','2','4633','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0065','SIM-E0065','2025-12','16','0','4492','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0066','SIM-E0066','2025-12','21','2','4376','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0067','SIM-E0067','2025-12','20','0','2951','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0068','SIM-E0068','2025-12','16','0','5788','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0069','SIM-E0069','2025-12','24','0','3685','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0070','SIM-E0070','2025-12','19','0','5489','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0071','SIM-E0071','2025-12','23','0','2740','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0072','SIM-E0072','2025-12','20','0','5550','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0073','SIM-E0073','2025-12','20','2','3283','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0074','SIM-E0074','2025-12','16','0','3247','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0075','SIM-E0075','2025-12','21','0','5882','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0076','SIM-E0076','2025-12','18','0','2994','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0077','SIM-E0077','2025-12','22','3','5089','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0078','SIM-E0078','2025-12','19','0','3316','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0079','SIM-E0079','2025-12','16','1','5094','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0080','SIM-E0080','2025-12','18','0','3630','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0081','SIM-E0081','2025-12','19','0','2776','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0082','SIM-E0082','2025-12','18','2','3829','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0083','SIM-E0083','2025-12','20','2','5002','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0084','SIM-E0084','2025-12','16','0','5123','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0085','SIM-E0085','2025-12','20','0','4592','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0086','SIM-E0086','2025-12','24','0','2623','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0087','SIM-E0087','2025-12','23','0','4013','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0088','SIM-E0088','2025-12','18','0','2923','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0089','SIM-E0089','2025-12','18','1','4022','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0090','SIM-E0090','2025-12','23','0','3467','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0091','SIM-E0091','2025-12','24','0','4188','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0092','SIM-E0092','2025-12','19','0','3762','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0093','SIM-E0093','2025-12','21','0','5468','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0094','SIM-E0094','2025-12','17','0','5743','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0095','SIM-E0095','2025-12','16','3','3780','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0096','SIM-E0096','2025-12','22','0','3410','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0097','SIM-E0097','2025-12','21','0','5595','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0098','SIM-E0098','2025-12','23','0','2972','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0099','SIM-E0099','2025-12','16','0','5520','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0100','SIM-E0100','2025-12','20','0','3984','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0101','SIM-E0101','2025-12','22','1','4444','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0102','SIM-E0102','2025-12','24','3','3209','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0103','SIM-E0103','2025-12','16','0','3958','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0104','SIM-E0104','2025-12','24','0','3487','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0105','SIM-E0105','2025-12','23','0','5000','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0106','SIM-E0106','2025-12','18','1','4583','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0107','SIM-E0107','2025-12','18','0','3458','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0108','SIM-E0108','2025-12','20','0','3143','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0109','SIM-E0109','2025-12','17','0','4546','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0110','SIM-E0110','2025-12','20','0','5628','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0111','SIM-E0111','2025-12','21','0','4751','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0112','SIM-E0112','2025-12','16','0','3265','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0113','SIM-E0113','2025-12','16','0','4225','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0114','SIM-E0114','2025-12','20','0','5700','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0115','SIM-E0115','2025-12','17','0','3164','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0116','SIM-E0116','2025-12','23','1','5130','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0117','SIM-E0117','2025-12','18','3','3945','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0118','SIM-E0118','2025-12','21','2','2433','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0119','SIM-E0119','2025-12','16','0','5472','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0120','SIM-E0120','2025-12','21','0','4714','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0121','SIM-E0121','2025-12','18','0','4622','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0122','SIM-E0122','2025-12','17','0','2706','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0123','SIM-E0123','2025-12','16','0','3631','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0124','SIM-E0124','2025-12','19','0','3213','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0125','SIM-E0125','2025-12','21','0','4075','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0126','SIM-E0126','2025-12','18','0','5873','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0127','SIM-E0127','2025-12','18','0','5586','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0128','SIM-E0128','2025-12','21','0','5685','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0129','SIM-E0129','2025-12','21','0','4450','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0130','SIM-E0130','2025-12','17','0','4433','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0131','SIM-E0131','2025-12','16','0','5485','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0132','SIM-E0132','2025-12','21','0','2814','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0133','SIM-E0133','2025-12','18','2','2874','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0134','SIM-E0134','2025-12','20','0','2604','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0135','SIM-E0135','2025-12','24','0','4090','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0136','SIM-E0136','2025-12','19','0','3727','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0137','SIM-E0137','2025-12','16','3','2708','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0138','SIM-E0138','2025-12','16','3','3867','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0139','SIM-E0139','2025-12','19','0','5985','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0140','SIM-E0140','2025-12','17','0','3918','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0141','SIM-E0141','2025-12','23','0','2447','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0142','SIM-E0142','2025-12','19','2','2501','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0143','SIM-E0143','2025-12','18','0','4464','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0144','SIM-E0144','2025-12','24','0','2421','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0145','SIM-E0145','2025-12','18','0','4583','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0146','SIM-E0146','2025-12','20','0','4169','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0147','SIM-E0147','2025-12','17','0','4585','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0148','SIM-E0148','2025-12','20','1','4367','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0149','SIM-E0149','2025-12','22','0','5822','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0150','SIM-E0150','2025-12','17','0','5097','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0151','SIM-E0151','2025-12','21','0','5073','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0152','SIM-E0152','2025-12','17','0','4905','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0153','SIM-E0153','2025-12','23','0','4603','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0154','SIM-E0154','2025-12','19','0','3685','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0155','SIM-E0155','2025-12','22','0','4735','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0156','SIM-E0156','2025-12','18','0','3303','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0157','SIM-E0157','2025-12','24','0','3250','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0158','SIM-E0158','2025-12','23','0','5078','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0159','SIM-E0159','2025-12','19','0','5023','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0160','SIM-E0160','2025-12','24','0','3245','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0161','SIM-E0161','2025-12','22','0','4118','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0162','SIM-E0162','2025-12','20','0','3205','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0163','SIM-E0163','2025-12','20','0','4392','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0164','SIM-E0164','2025-12','19','0','3262','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0165','SIM-E0165','2025-12','17','0','2430','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0166','SIM-E0166','2025-12','18','0','3959','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0167','SIM-E0167','2025-12','24','0','4433','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0168','SIM-E0168','2025-12','22','0','4612','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0169','SIM-E0169','2025-12','22','1','3286','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0170','SIM-E0170','2025-12','18','0','3920','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0171','SIM-E0171','2025-12','17','0','3174','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0172','SIM-E0172','2025-12','19','0','5520','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0173','SIM-E0173','2025-12','19','0','3618','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0174','SIM-E0174','2025-12','22','0','3436','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0175','SIM-E0175','2025-12','18','0','4229','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0176','SIM-E0176','2025-12','20','0','3901','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0177','SIM-E0177','2025-12','23','0','2853','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0178','SIM-E0178','2025-12','22','0','3097','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0179','SIM-E0179','2025-12','21','0','5300','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0180','SIM-E0180','2025-12','19','0','2522','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0181','SIM-E0181','2025-12','21','0','4587','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0182','SIM-E0182','2025-12','23','0','3647','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0183','SIM-E0183','2025-12','22','2','2478','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0184','SIM-E0184','2025-12','19','0','3556','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0185','SIM-E0185','2025-12','21','0','3967','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0186','SIM-E0186','2025-12','24','0','4663','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0187','SIM-E0187','2025-12','21','0','5608','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0188','SIM-E0188','2025-12','23','0','5583','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0189','SIM-E0189','2025-12','21','1','5500','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0190','SIM-E0190','2025-12','20','0','4083','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0191','SIM-E0191','2025-12','19','0','5467','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0192','SIM-E0192','2025-12','23','0','3005','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0193','SIM-E0193','2025-12','19','1','4909','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0194','SIM-E0194','2025-12','19','0','4904','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0195','SIM-E0195','2025-12','17','1','3593','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0196','SIM-E0196','2025-12','22','0','5438','12');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0197','SIM-E0197','2025-12','16','0','5387','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0198','SIM-E0198','2025-12','20','0','3938','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0199','SIM-E0199','2025-12','24','1','3361','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0200','SIM-E0200','2025-12','20','0','2910','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0201','SIM-E0201','2025-12','22','0','5221','10');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0202','SIM-E0202','2025-12','22','0','3743','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0203','SIM-E0203','2025-12','16','0','4156','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0204','SIM-E0204','2025-12','21','0','3554','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0205','SIM-E0205','2025-12','18','0','3733','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0206','SIM-E0206','2025-12','17','0','5142','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0207','SIM-E0207','2025-12','23','0','5751','16');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0208','SIM-E0208','2025-12','22','0','3468','19');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0209','SIM-E0209','2025-12','24','0','3779','23');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0210','SIM-E0210','2025-12','16','0','5966','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0211','SIM-E0211','2025-12','23','0','4656','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0212','SIM-E0212','2025-12','23','0','3246','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0213','SIM-E0213','2025-12','19','0','3648','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0214','SIM-E0214','2025-12','17','0','4753','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0215','SIM-E0215','2025-12','20','2','5610','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0216','SIM-E0216','2025-12','23','0','4009','9');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0217','SIM-E0217','2025-12','19','0','4603','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0218','SIM-E0218','2025-12','19','0','3739','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0219','SIM-E0219','2025-12','19','0','3141','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0220','SIM-E0220','2025-12','21','0','2907','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0221','SIM-E0221','2025-12','22','0','5699','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0222','SIM-E0222','2025-12','18','0','2805','17');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0223','SIM-E0223','2025-12','17','0','4697','13');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0224','SIM-E0224','2025-12','20','0','3483','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0225','SIM-E0225','2025-12','23','2','3753','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0226','SIM-E0226','2025-12','17','0','4465','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0227','SIM-E0227','2025-12','16','3','4441','11');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0228','SIM-E0228','2025-12','23','2','2439','14');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0229','SIM-E0229','2025-12','16','0','4495','25');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0230','SIM-E0230','2025-12','21','0','3976','18');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0231','SIM-E0231','2025-12','17','0','3774','21');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0232','SIM-E0232','2025-12','20','0','3455','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0233','SIM-E0233','2025-12','23','0','5986','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0234','SIM-E0234','2025-12','18','0','5163','20');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0235','SIM-E0235','2025-12','19','0','5057','22');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0236','SIM-E0236','2025-12','16','0','4188','24');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0237','SIM-E0237','2025-12','22','0','5973','8');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0238','SIM-E0238','2025-12','24','0','5825','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0239','SIM-E0239','2025-12','22','0','4928','15');

INSERT INTO `attendance` (`attendance_id`,`employee_id`,`period_id`,`duty_days`,`absence_days`,`flight_minutes`,`flight_count`) VALUES ('AT-12-0240','SIM-E0240','2025-12','16','0','3186','20');
