-- 模拟合成数据；请在独立空数据库执行一次。SQL使用MySQL通用DDL与INSERT。
-- 不包含CREATE DATABASE、DROP语句、密码或真实企业数据。
CREATE TABLE IF NOT EXISTS `publications` (
  `publication_id` VARCHAR(300) NOT NULL,
  `period_id` VARCHAR(300) NOT NULL,
  `scope_type` VARCHAR(300) NOT NULL,
  `scope_id` VARCHAR(300) NOT NULL,
  `result_version` INTEGER NOT NULL,
  `status` VARCHAR(300) NOT NULL,
  `start_at` VARCHAR(300) NOT NULL,
  `end_at` VARCHAR(300) NOT NULL,
  `approved_by` VARCHAR(300) NOT NULL,
  PRIMARY KEY (`publication_id`)
);

INSERT INTO `publications` (`publication_id`,`period_id`,`scope_type`,`scope_id`,`result_version`,`status`,`start_at`,`end_at`,`approved_by`) VALUES ('PUB-01','2025-01','ALL','CO-SIM','1','FINALIZED','2025-01-30T09:00:00+08:00','2025-02-01T09:00:00+08:00','U-REVIEW');

INSERT INTO `publications` (`publication_id`,`period_id`,`scope_type`,`scope_id`,`result_version`,`status`,`start_at`,`end_at`,`approved_by`) VALUES ('PUB-02','2025-02','ALL','CO-SIM','1','FINALIZED','2025-03-02T09:00:00+08:00','2025-03-04T09:00:00+08:00','U-REVIEW');

INSERT INTO `publications` (`publication_id`,`period_id`,`scope_type`,`scope_id`,`result_version`,`status`,`start_at`,`end_at`,`approved_by`) VALUES ('PUB-03','2025-03','ALL','CO-SIM','1','FINALIZED','2025-03-30T09:00:00+08:00','2025-04-01T09:00:00+08:00','U-REVIEW');

INSERT INTO `publications` (`publication_id`,`period_id`,`scope_type`,`scope_id`,`result_version`,`status`,`start_at`,`end_at`,`approved_by`) VALUES ('PUB-04','2025-04','ALL','CO-SIM','1','FINALIZED','2025-04-30T09:00:00+08:00','2025-05-02T09:00:00+08:00','U-REVIEW');

INSERT INTO `publications` (`publication_id`,`period_id`,`scope_type`,`scope_id`,`result_version`,`status`,`start_at`,`end_at`,`approved_by`) VALUES ('PUB-05','2025-05','ALL','CO-SIM','1','FINALIZED','2025-05-30T09:00:00+08:00','2025-06-01T09:00:00+08:00','U-REVIEW');

INSERT INTO `publications` (`publication_id`,`period_id`,`scope_type`,`scope_id`,`result_version`,`status`,`start_at`,`end_at`,`approved_by`) VALUES ('PUB-06','2025-06','ALL','CO-SIM','1','FINALIZED','2025-06-30T09:00:00+08:00','2025-07-02T09:00:00+08:00','U-REVIEW');

INSERT INTO `publications` (`publication_id`,`period_id`,`scope_type`,`scope_id`,`result_version`,`status`,`start_at`,`end_at`,`approved_by`) VALUES ('PUB-07','2025-07','ALL','CO-SIM','1','FINALIZED','2025-07-30T09:00:00+08:00','2025-08-01T09:00:00+08:00','U-REVIEW');

INSERT INTO `publications` (`publication_id`,`period_id`,`scope_type`,`scope_id`,`result_version`,`status`,`start_at`,`end_at`,`approved_by`) VALUES ('PUB-08','2025-08','ALL','CO-SIM','1','FINALIZED','2025-08-30T09:00:00+08:00','2025-09-01T09:00:00+08:00','U-REVIEW');

INSERT INTO `publications` (`publication_id`,`period_id`,`scope_type`,`scope_id`,`result_version`,`status`,`start_at`,`end_at`,`approved_by`) VALUES ('PUB-09','2025-09','ALL','CO-SIM','1','FINALIZED','2025-09-30T09:00:00+08:00','2025-10-02T09:00:00+08:00','U-REVIEW');

INSERT INTO `publications` (`publication_id`,`period_id`,`scope_type`,`scope_id`,`result_version`,`status`,`start_at`,`end_at`,`approved_by`) VALUES ('PUB-10','2025-10','ALL','CO-SIM','1','FINALIZED','2025-10-30T09:00:00+08:00','2025-11-01T09:00:00+08:00','U-REVIEW');

INSERT INTO `publications` (`publication_id`,`period_id`,`scope_type`,`scope_id`,`result_version`,`status`,`start_at`,`end_at`,`approved_by`) VALUES ('PUB-11','2025-11','ALL','CO-SIM','1','FINALIZED','2025-11-30T09:00:00+08:00','2025-12-02T09:00:00+08:00','U-REVIEW');

INSERT INTO `publications` (`publication_id`,`period_id`,`scope_type`,`scope_id`,`result_version`,`status`,`start_at`,`end_at`,`approved_by`) VALUES ('PUB-12','2025-12','ALL','CO-SIM','1','PUBLICIZED','2025-12-30T09:00:00+08:00','2026-01-01T09:00:00+08:00','U-REVIEW');

CREATE TABLE IF NOT EXISTS `appeals` (
  `appeal_id` VARCHAR(300) NOT NULL,
  `publication_id` VARCHAR(300) NOT NULL,
  `employee_id` VARCHAR(300) NOT NULL,
  `submitted_at` VARCHAR(300) NOT NULL,
  `reason` VARCHAR(300) NOT NULL,
  `status` VARCHAR(300) NOT NULL,
  `resolution` VARCHAR(300) NULL,
  PRIMARY KEY (`appeal_id`)
);

INSERT INTO `appeals` (`appeal_id`,`publication_id`,`employee_id`,`submitted_at`,`reason`,`status`,`resolution`) VALUES ('AP-0001','PUB-01','SIM-E0001','2025-01-30T10:00:00+08:00','模拟数据：申请核对本月事件计分。','REJECTED','模拟复核：已审核事件与计分明细一致。');

INSERT INTO `appeals` (`appeal_id`,`publication_id`,`employee_id`,`submitted_at`,`reason`,`status`,`resolution`) VALUES ('AP-0002','PUB-02','SIM-E0002','2025-03-02T10:00:00+08:00','模拟数据：申请核对本月事件计分。','REJECTED','模拟复核：已审核事件与计分明细一致。');

INSERT INTO `appeals` (`appeal_id`,`publication_id`,`employee_id`,`submitted_at`,`reason`,`status`,`resolution`) VALUES ('AP-0003','PUB-03','SIM-E0003','2025-03-30T10:00:00+08:00','模拟数据：申请核对本月事件计分。','REJECTED','模拟复核：已审核事件与计分明细一致。');

INSERT INTO `appeals` (`appeal_id`,`publication_id`,`employee_id`,`submitted_at`,`reason`,`status`,`resolution`) VALUES ('AP-0004','PUB-04','SIM-E0004','2025-04-30T10:00:00+08:00','模拟数据：申请核对本月事件计分。','REJECTED','模拟复核：已审核事件与计分明细一致。');

INSERT INTO `appeals` (`appeal_id`,`publication_id`,`employee_id`,`submitted_at`,`reason`,`status`,`resolution`) VALUES ('AP-0005','PUB-05','SIM-E0005','2025-05-30T10:00:00+08:00','模拟数据：申请核对本月事件计分。','REJECTED','模拟复核：已审核事件与计分明细一致。');

INSERT INTO `appeals` (`appeal_id`,`publication_id`,`employee_id`,`submitted_at`,`reason`,`status`,`resolution`) VALUES ('AP-0006','PUB-06','SIM-E0006','2025-06-30T10:00:00+08:00','模拟数据：申请核对本月事件计分。','REJECTED','模拟复核：已审核事件与计分明细一致。');

INSERT INTO `appeals` (`appeal_id`,`publication_id`,`employee_id`,`submitted_at`,`reason`,`status`,`resolution`) VALUES ('AP-0007','PUB-07','SIM-E0007','2025-07-30T10:00:00+08:00','模拟数据：申请核对本月事件计分。','REJECTED','模拟复核：已审核事件与计分明细一致。');

INSERT INTO `appeals` (`appeal_id`,`publication_id`,`employee_id`,`submitted_at`,`reason`,`status`,`resolution`) VALUES ('AP-0008','PUB-08','SIM-E0008','2025-08-30T10:00:00+08:00','模拟数据：申请核对本月事件计分。','REJECTED','模拟复核：已审核事件与计分明细一致。');

INSERT INTO `appeals` (`appeal_id`,`publication_id`,`employee_id`,`submitted_at`,`reason`,`status`,`resolution`) VALUES ('AP-0009','PUB-09','SIM-E0009','2025-09-30T10:00:00+08:00','模拟数据：申请核对本月事件计分。','REJECTED','模拟复核：已审核事件与计分明细一致。');

INSERT INTO `appeals` (`appeal_id`,`publication_id`,`employee_id`,`submitted_at`,`reason`,`status`,`resolution`) VALUES ('AP-0010','PUB-10','SIM-E0010','2025-10-30T10:00:00+08:00','模拟数据：申请核对本月事件计分。','REJECTED','模拟复核：已审核事件与计分明细一致。');

INSERT INTO `appeals` (`appeal_id`,`publication_id`,`employee_id`,`submitted_at`,`reason`,`status`,`resolution`) VALUES ('AP-0011','PUB-11','SIM-E0011','2025-11-30T10:00:00+08:00','模拟数据：申请核对本月事件计分。','REJECTED','模拟复核：已审核事件与计分明细一致。');

INSERT INTO `appeals` (`appeal_id`,`publication_id`,`employee_id`,`submitted_at`,`reason`,`status`,`resolution`) VALUES ('AP-0012','PUB-12','SIM-E0012','2025-12-30T10:00:00+08:00','模拟数据：申请核对本月事件计分。','SUBMITTED',NULL);
