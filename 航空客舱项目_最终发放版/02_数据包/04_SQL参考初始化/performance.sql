-- 模拟合成数据；请在独立空数据库执行一次。SQL使用MySQL通用DDL与INSERT。
-- 不包含CREATE DATABASE、DROP语句、密码或真实企业数据。
-- 仅导入periods；核对结果不可预装成系统计算结果。

CREATE TABLE IF NOT EXISTS `periods` (
  `period_id` VARCHAR(300) NOT NULL,
  `start_on` DATE NOT NULL,
  `end_on` DATE NOT NULL,
  `rule_set_version` VARCHAR(300) NOT NULL,
  PRIMARY KEY (`period_id`)
);

INSERT INTO `periods` (`period_id`,`start_on`,`end_on`,`rule_set_version`) VALUES ('2025-01','2024-12-26','2025-01-25','CABIN-1.1');

INSERT INTO `periods` (`period_id`,`start_on`,`end_on`,`rule_set_version`) VALUES ('2025-02','2025-01-26','2025-02-25','CABIN-1.1');

INSERT INTO `periods` (`period_id`,`start_on`,`end_on`,`rule_set_version`) VALUES ('2025-03','2025-02-26','2025-03-25','CABIN-1.1');

INSERT INTO `periods` (`period_id`,`start_on`,`end_on`,`rule_set_version`) VALUES ('2025-04','2025-03-26','2025-04-25','CABIN-1.1');

INSERT INTO `periods` (`period_id`,`start_on`,`end_on`,`rule_set_version`) VALUES ('2025-05','2025-04-26','2025-05-25','CABIN-1.1');

INSERT INTO `periods` (`period_id`,`start_on`,`end_on`,`rule_set_version`) VALUES ('2025-06','2025-05-26','2025-06-25','CABIN-1.1');

INSERT INTO `periods` (`period_id`,`start_on`,`end_on`,`rule_set_version`) VALUES ('2025-07','2025-06-26','2025-07-25','CABIN-1.1');

INSERT INTO `periods` (`period_id`,`start_on`,`end_on`,`rule_set_version`) VALUES ('2025-08','2025-07-26','2025-08-25','CABIN-1.1');

INSERT INTO `periods` (`period_id`,`start_on`,`end_on`,`rule_set_version`) VALUES ('2025-09','2025-08-26','2025-09-25','CABIN-1.1');

INSERT INTO `periods` (`period_id`,`start_on`,`end_on`,`rule_set_version`) VALUES ('2025-10','2025-09-26','2025-10-25','CABIN-1.1');

INSERT INTO `periods` (`period_id`,`start_on`,`end_on`,`rule_set_version`) VALUES ('2025-11','2025-10-26','2025-11-25','CABIN-1.1');

INSERT INTO `periods` (`period_id`,`start_on`,`end_on`,`rule_set_version`) VALUES ('2025-12','2025-11-26','2025-12-25','CABIN-1.1');
