-- 模拟合成数据；请在独立空数据库执行一次。SQL使用MySQL通用DDL与INSERT。
-- 不包含CREATE DATABASE、DROP语句、密码或真实企业数据。
CREATE TABLE IF NOT EXISTS `users` (
  `user_id` VARCHAR(300) NOT NULL,
  `username` VARCHAR(300) NOT NULL,
  `employee_id` VARCHAR(300) NULL,
  `role_code` VARCHAR(300) NOT NULL,
  `scope_type` VARCHAR(300) NOT NULL,
  `scope_id` VARCHAR(300) NOT NULL,
  PRIMARY KEY (`user_id`)
);

CREATE UNIQUE INDEX ux_username ON users(username);

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0001','sim_emp_0001','SIM-E0001','EMPLOYEE','SELF','SIM-E0001');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0002','sim_emp_0002','SIM-E0002','EMPLOYEE','SELF','SIM-E0002');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0003','sim_emp_0003','SIM-E0003','EMPLOYEE','SELF','SIM-E0003');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0004','sim_emp_0004','SIM-E0004','EMPLOYEE','SELF','SIM-E0004');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0005','sim_emp_0005','SIM-E0005','EMPLOYEE','SELF','SIM-E0005');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0006','sim_emp_0006','SIM-E0006','EMPLOYEE','SELF','SIM-E0006');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0007','sim_emp_0007','SIM-E0007','EMPLOYEE','SELF','SIM-E0007');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0008','sim_emp_0008','SIM-E0008','EMPLOYEE','SELF','SIM-E0008');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0009','sim_emp_0009','SIM-E0009','EMPLOYEE','SELF','SIM-E0009');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0010','sim_emp_0010','SIM-E0010','EMPLOYEE','SELF','SIM-E0010');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0011','sim_emp_0011','SIM-E0011','EMPLOYEE','SELF','SIM-E0011');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0012','sim_emp_0012','SIM-E0012','EMPLOYEE','SELF','SIM-E0012');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0013','sim_emp_0013','SIM-E0013','EMPLOYEE','SELF','SIM-E0013');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0014','sim_emp_0014','SIM-E0014','EMPLOYEE','SELF','SIM-E0014');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0015','sim_emp_0015','SIM-E0015','EMPLOYEE','SELF','SIM-E0015');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0016','sim_emp_0016','SIM-E0016','EMPLOYEE','SELF','SIM-E0016');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0017','sim_emp_0017','SIM-E0017','EMPLOYEE','SELF','SIM-E0017');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0018','sim_emp_0018','SIM-E0018','EMPLOYEE','SELF','SIM-E0018');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0019','sim_emp_0019','SIM-E0019','EMPLOYEE','SELF','SIM-E0019');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0020','sim_emp_0020','SIM-E0020','EMPLOYEE','SELF','SIM-E0020');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0021','sim_emp_0021','SIM-E0021','EMPLOYEE','SELF','SIM-E0021');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0022','sim_emp_0022','SIM-E0022','EMPLOYEE','SELF','SIM-E0022');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0023','sim_emp_0023','SIM-E0023','EMPLOYEE','SELF','SIM-E0023');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0024','sim_emp_0024','SIM-E0024','EMPLOYEE','SELF','SIM-E0024');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0025','sim_emp_0025','SIM-E0025','EMPLOYEE','SELF','SIM-E0025');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0026','sim_emp_0026','SIM-E0026','EMPLOYEE','SELF','SIM-E0026');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0027','sim_emp_0027','SIM-E0027','EMPLOYEE','SELF','SIM-E0027');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0028','sim_emp_0028','SIM-E0028','EMPLOYEE','SELF','SIM-E0028');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0029','sim_emp_0029','SIM-E0029','EMPLOYEE','SELF','SIM-E0029');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0030','sim_emp_0030','SIM-E0030','EMPLOYEE','SELF','SIM-E0030');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0031','sim_emp_0031','SIM-E0031','EMPLOYEE','SELF','SIM-E0031');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0032','sim_emp_0032','SIM-E0032','EMPLOYEE','SELF','SIM-E0032');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0033','sim_emp_0033','SIM-E0033','EMPLOYEE','SELF','SIM-E0033');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0034','sim_emp_0034','SIM-E0034','EMPLOYEE','SELF','SIM-E0034');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0035','sim_emp_0035','SIM-E0035','EMPLOYEE','SELF','SIM-E0035');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0036','sim_emp_0036','SIM-E0036','EMPLOYEE','SELF','SIM-E0036');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0037','sim_emp_0037','SIM-E0037','EMPLOYEE','SELF','SIM-E0037');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0038','sim_emp_0038','SIM-E0038','EMPLOYEE','SELF','SIM-E0038');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0039','sim_emp_0039','SIM-E0039','EMPLOYEE','SELF','SIM-E0039');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0040','sim_emp_0040','SIM-E0040','EMPLOYEE','SELF','SIM-E0040');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0041','sim_emp_0041','SIM-E0041','EMPLOYEE','SELF','SIM-E0041');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0042','sim_emp_0042','SIM-E0042','EMPLOYEE','SELF','SIM-E0042');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0043','sim_emp_0043','SIM-E0043','EMPLOYEE','SELF','SIM-E0043');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0044','sim_emp_0044','SIM-E0044','EMPLOYEE','SELF','SIM-E0044');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0045','sim_emp_0045','SIM-E0045','EMPLOYEE','SELF','SIM-E0045');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0046','sim_emp_0046','SIM-E0046','EMPLOYEE','SELF','SIM-E0046');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0047','sim_emp_0047','SIM-E0047','EMPLOYEE','SELF','SIM-E0047');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0048','sim_emp_0048','SIM-E0048','EMPLOYEE','SELF','SIM-E0048');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0049','sim_emp_0049','SIM-E0049','EMPLOYEE','SELF','SIM-E0049');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0050','sim_emp_0050','SIM-E0050','EMPLOYEE','SELF','SIM-E0050');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0051','sim_emp_0051','SIM-E0051','EMPLOYEE','SELF','SIM-E0051');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0052','sim_emp_0052','SIM-E0052','EMPLOYEE','SELF','SIM-E0052');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0053','sim_emp_0053','SIM-E0053','EMPLOYEE','SELF','SIM-E0053');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0054','sim_emp_0054','SIM-E0054','EMPLOYEE','SELF','SIM-E0054');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0055','sim_emp_0055','SIM-E0055','EMPLOYEE','SELF','SIM-E0055');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0056','sim_emp_0056','SIM-E0056','EMPLOYEE','SELF','SIM-E0056');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0057','sim_emp_0057','SIM-E0057','EMPLOYEE','SELF','SIM-E0057');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0058','sim_emp_0058','SIM-E0058','EMPLOYEE','SELF','SIM-E0058');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0059','sim_emp_0059','SIM-E0059','EMPLOYEE','SELF','SIM-E0059');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0060','sim_emp_0060','SIM-E0060','EMPLOYEE','SELF','SIM-E0060');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0061','sim_emp_0061','SIM-E0061','EMPLOYEE','SELF','SIM-E0061');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0062','sim_emp_0062','SIM-E0062','EMPLOYEE','SELF','SIM-E0062');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0063','sim_emp_0063','SIM-E0063','EMPLOYEE','SELF','SIM-E0063');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0064','sim_emp_0064','SIM-E0064','EMPLOYEE','SELF','SIM-E0064');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0065','sim_emp_0065','SIM-E0065','EMPLOYEE','SELF','SIM-E0065');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0066','sim_emp_0066','SIM-E0066','EMPLOYEE','SELF','SIM-E0066');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0067','sim_emp_0067','SIM-E0067','EMPLOYEE','SELF','SIM-E0067');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0068','sim_emp_0068','SIM-E0068','EMPLOYEE','SELF','SIM-E0068');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0069','sim_emp_0069','SIM-E0069','EMPLOYEE','SELF','SIM-E0069');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0070','sim_emp_0070','SIM-E0070','EMPLOYEE','SELF','SIM-E0070');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0071','sim_emp_0071','SIM-E0071','EMPLOYEE','SELF','SIM-E0071');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0072','sim_emp_0072','SIM-E0072','EMPLOYEE','SELF','SIM-E0072');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0073','sim_emp_0073','SIM-E0073','EMPLOYEE','SELF','SIM-E0073');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0074','sim_emp_0074','SIM-E0074','EMPLOYEE','SELF','SIM-E0074');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0075','sim_emp_0075','SIM-E0075','EMPLOYEE','SELF','SIM-E0075');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0076','sim_emp_0076','SIM-E0076','EMPLOYEE','SELF','SIM-E0076');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0077','sim_emp_0077','SIM-E0077','EMPLOYEE','SELF','SIM-E0077');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0078','sim_emp_0078','SIM-E0078','EMPLOYEE','SELF','SIM-E0078');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0079','sim_emp_0079','SIM-E0079','EMPLOYEE','SELF','SIM-E0079');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0080','sim_emp_0080','SIM-E0080','EMPLOYEE','SELF','SIM-E0080');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0081','sim_emp_0081','SIM-E0081','EMPLOYEE','SELF','SIM-E0081');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0082','sim_emp_0082','SIM-E0082','EMPLOYEE','SELF','SIM-E0082');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0083','sim_emp_0083','SIM-E0083','EMPLOYEE','SELF','SIM-E0083');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0084','sim_emp_0084','SIM-E0084','EMPLOYEE','SELF','SIM-E0084');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0085','sim_emp_0085','SIM-E0085','EMPLOYEE','SELF','SIM-E0085');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0086','sim_emp_0086','SIM-E0086','EMPLOYEE','SELF','SIM-E0086');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0087','sim_emp_0087','SIM-E0087','EMPLOYEE','SELF','SIM-E0087');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0088','sim_emp_0088','SIM-E0088','EMPLOYEE','SELF','SIM-E0088');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0089','sim_emp_0089','SIM-E0089','EMPLOYEE','SELF','SIM-E0089');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0090','sim_emp_0090','SIM-E0090','EMPLOYEE','SELF','SIM-E0090');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0091','sim_emp_0091','SIM-E0091','EMPLOYEE','SELF','SIM-E0091');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0092','sim_emp_0092','SIM-E0092','EMPLOYEE','SELF','SIM-E0092');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0093','sim_emp_0093','SIM-E0093','EMPLOYEE','SELF','SIM-E0093');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0094','sim_emp_0094','SIM-E0094','EMPLOYEE','SELF','SIM-E0094');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0095','sim_emp_0095','SIM-E0095','EMPLOYEE','SELF','SIM-E0095');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0096','sim_emp_0096','SIM-E0096','EMPLOYEE','SELF','SIM-E0096');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0097','sim_emp_0097','SIM-E0097','EMPLOYEE','SELF','SIM-E0097');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0098','sim_emp_0098','SIM-E0098','EMPLOYEE','SELF','SIM-E0098');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0099','sim_emp_0099','SIM-E0099','EMPLOYEE','SELF','SIM-E0099');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0100','sim_emp_0100','SIM-E0100','EMPLOYEE','SELF','SIM-E0100');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0101','sim_emp_0101','SIM-E0101','EMPLOYEE','SELF','SIM-E0101');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0102','sim_emp_0102','SIM-E0102','EMPLOYEE','SELF','SIM-E0102');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0103','sim_emp_0103','SIM-E0103','EMPLOYEE','SELF','SIM-E0103');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0104','sim_emp_0104','SIM-E0104','EMPLOYEE','SELF','SIM-E0104');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0105','sim_emp_0105','SIM-E0105','EMPLOYEE','SELF','SIM-E0105');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0106','sim_emp_0106','SIM-E0106','EMPLOYEE','SELF','SIM-E0106');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0107','sim_emp_0107','SIM-E0107','EMPLOYEE','SELF','SIM-E0107');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0108','sim_emp_0108','SIM-E0108','EMPLOYEE','SELF','SIM-E0108');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0109','sim_emp_0109','SIM-E0109','EMPLOYEE','SELF','SIM-E0109');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0110','sim_emp_0110','SIM-E0110','EMPLOYEE','SELF','SIM-E0110');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0111','sim_emp_0111','SIM-E0111','EMPLOYEE','SELF','SIM-E0111');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0112','sim_emp_0112','SIM-E0112','EMPLOYEE','SELF','SIM-E0112');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0113','sim_emp_0113','SIM-E0113','EMPLOYEE','SELF','SIM-E0113');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0114','sim_emp_0114','SIM-E0114','EMPLOYEE','SELF','SIM-E0114');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0115','sim_emp_0115','SIM-E0115','EMPLOYEE','SELF','SIM-E0115');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0116','sim_emp_0116','SIM-E0116','EMPLOYEE','SELF','SIM-E0116');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0117','sim_emp_0117','SIM-E0117','EMPLOYEE','SELF','SIM-E0117');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0118','sim_emp_0118','SIM-E0118','EMPLOYEE','SELF','SIM-E0118');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0119','sim_emp_0119','SIM-E0119','EMPLOYEE','SELF','SIM-E0119');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0120','sim_emp_0120','SIM-E0120','EMPLOYEE','SELF','SIM-E0120');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0121','sim_emp_0121','SIM-E0121','EMPLOYEE','SELF','SIM-E0121');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0122','sim_emp_0122','SIM-E0122','EMPLOYEE','SELF','SIM-E0122');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0123','sim_emp_0123','SIM-E0123','EMPLOYEE','SELF','SIM-E0123');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0124','sim_emp_0124','SIM-E0124','EMPLOYEE','SELF','SIM-E0124');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0125','sim_emp_0125','SIM-E0125','EMPLOYEE','SELF','SIM-E0125');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0126','sim_emp_0126','SIM-E0126','EMPLOYEE','SELF','SIM-E0126');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0127','sim_emp_0127','SIM-E0127','EMPLOYEE','SELF','SIM-E0127');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0128','sim_emp_0128','SIM-E0128','EMPLOYEE','SELF','SIM-E0128');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0129','sim_emp_0129','SIM-E0129','EMPLOYEE','SELF','SIM-E0129');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0130','sim_emp_0130','SIM-E0130','EMPLOYEE','SELF','SIM-E0130');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0131','sim_emp_0131','SIM-E0131','EMPLOYEE','SELF','SIM-E0131');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0132','sim_emp_0132','SIM-E0132','EMPLOYEE','SELF','SIM-E0132');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0133','sim_emp_0133','SIM-E0133','EMPLOYEE','SELF','SIM-E0133');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0134','sim_emp_0134','SIM-E0134','EMPLOYEE','SELF','SIM-E0134');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0135','sim_emp_0135','SIM-E0135','EMPLOYEE','SELF','SIM-E0135');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0136','sim_emp_0136','SIM-E0136','EMPLOYEE','SELF','SIM-E0136');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0137','sim_emp_0137','SIM-E0137','EMPLOYEE','SELF','SIM-E0137');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0138','sim_emp_0138','SIM-E0138','EMPLOYEE','SELF','SIM-E0138');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0139','sim_emp_0139','SIM-E0139','EMPLOYEE','SELF','SIM-E0139');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0140','sim_emp_0140','SIM-E0140','EMPLOYEE','SELF','SIM-E0140');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0141','sim_emp_0141','SIM-E0141','EMPLOYEE','SELF','SIM-E0141');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0142','sim_emp_0142','SIM-E0142','EMPLOYEE','SELF','SIM-E0142');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0143','sim_emp_0143','SIM-E0143','EMPLOYEE','SELF','SIM-E0143');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0144','sim_emp_0144','SIM-E0144','EMPLOYEE','SELF','SIM-E0144');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0145','sim_emp_0145','SIM-E0145','EMPLOYEE','SELF','SIM-E0145');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0146','sim_emp_0146','SIM-E0146','EMPLOYEE','SELF','SIM-E0146');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0147','sim_emp_0147','SIM-E0147','EMPLOYEE','SELF','SIM-E0147');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0148','sim_emp_0148','SIM-E0148','EMPLOYEE','SELF','SIM-E0148');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0149','sim_emp_0149','SIM-E0149','EMPLOYEE','SELF','SIM-E0149');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0150','sim_emp_0150','SIM-E0150','EMPLOYEE','SELF','SIM-E0150');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0151','sim_emp_0151','SIM-E0151','EMPLOYEE','SELF','SIM-E0151');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0152','sim_emp_0152','SIM-E0152','EMPLOYEE','SELF','SIM-E0152');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0153','sim_emp_0153','SIM-E0153','EMPLOYEE','SELF','SIM-E0153');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0154','sim_emp_0154','SIM-E0154','EMPLOYEE','SELF','SIM-E0154');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0155','sim_emp_0155','SIM-E0155','EMPLOYEE','SELF','SIM-E0155');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0156','sim_emp_0156','SIM-E0156','EMPLOYEE','SELF','SIM-E0156');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0157','sim_emp_0157','SIM-E0157','EMPLOYEE','SELF','SIM-E0157');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0158','sim_emp_0158','SIM-E0158','EMPLOYEE','SELF','SIM-E0158');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0159','sim_emp_0159','SIM-E0159','EMPLOYEE','SELF','SIM-E0159');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0160','sim_emp_0160','SIM-E0160','EMPLOYEE','SELF','SIM-E0160');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0161','sim_emp_0161','SIM-E0161','EMPLOYEE','SELF','SIM-E0161');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0162','sim_emp_0162','SIM-E0162','EMPLOYEE','SELF','SIM-E0162');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0163','sim_emp_0163','SIM-E0163','EMPLOYEE','SELF','SIM-E0163');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0164','sim_emp_0164','SIM-E0164','EMPLOYEE','SELF','SIM-E0164');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0165','sim_emp_0165','SIM-E0165','EMPLOYEE','SELF','SIM-E0165');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0166','sim_emp_0166','SIM-E0166','EMPLOYEE','SELF','SIM-E0166');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0167','sim_emp_0167','SIM-E0167','EMPLOYEE','SELF','SIM-E0167');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0168','sim_emp_0168','SIM-E0168','EMPLOYEE','SELF','SIM-E0168');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0169','sim_emp_0169','SIM-E0169','EMPLOYEE','SELF','SIM-E0169');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0170','sim_emp_0170','SIM-E0170','EMPLOYEE','SELF','SIM-E0170');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0171','sim_emp_0171','SIM-E0171','EMPLOYEE','SELF','SIM-E0171');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0172','sim_emp_0172','SIM-E0172','EMPLOYEE','SELF','SIM-E0172');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0173','sim_emp_0173','SIM-E0173','EMPLOYEE','SELF','SIM-E0173');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0174','sim_emp_0174','SIM-E0174','EMPLOYEE','SELF','SIM-E0174');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0175','sim_emp_0175','SIM-E0175','EMPLOYEE','SELF','SIM-E0175');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0176','sim_emp_0176','SIM-E0176','EMPLOYEE','SELF','SIM-E0176');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0177','sim_emp_0177','SIM-E0177','EMPLOYEE','SELF','SIM-E0177');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0178','sim_emp_0178','SIM-E0178','EMPLOYEE','SELF','SIM-E0178');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0179','sim_emp_0179','SIM-E0179','EMPLOYEE','SELF','SIM-E0179');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0180','sim_emp_0180','SIM-E0180','EMPLOYEE','SELF','SIM-E0180');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0181','sim_emp_0181','SIM-E0181','EMPLOYEE','SELF','SIM-E0181');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0182','sim_emp_0182','SIM-E0182','EMPLOYEE','SELF','SIM-E0182');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0183','sim_emp_0183','SIM-E0183','EMPLOYEE','SELF','SIM-E0183');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0184','sim_emp_0184','SIM-E0184','EMPLOYEE','SELF','SIM-E0184');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0185','sim_emp_0185','SIM-E0185','EMPLOYEE','SELF','SIM-E0185');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0186','sim_emp_0186','SIM-E0186','EMPLOYEE','SELF','SIM-E0186');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0187','sim_emp_0187','SIM-E0187','EMPLOYEE','SELF','SIM-E0187');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0188','sim_emp_0188','SIM-E0188','EMPLOYEE','SELF','SIM-E0188');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0189','sim_emp_0189','SIM-E0189','EMPLOYEE','SELF','SIM-E0189');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0190','sim_emp_0190','SIM-E0190','EMPLOYEE','SELF','SIM-E0190');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0191','sim_emp_0191','SIM-E0191','EMPLOYEE','SELF','SIM-E0191');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0192','sim_emp_0192','SIM-E0192','EMPLOYEE','SELF','SIM-E0192');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0193','sim_emp_0193','SIM-E0193','EMPLOYEE','SELF','SIM-E0193');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0194','sim_emp_0194','SIM-E0194','EMPLOYEE','SELF','SIM-E0194');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0195','sim_emp_0195','SIM-E0195','EMPLOYEE','SELF','SIM-E0195');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0196','sim_emp_0196','SIM-E0196','EMPLOYEE','SELF','SIM-E0196');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0197','sim_emp_0197','SIM-E0197','EMPLOYEE','SELF','SIM-E0197');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0198','sim_emp_0198','SIM-E0198','EMPLOYEE','SELF','SIM-E0198');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0199','sim_emp_0199','SIM-E0199','EMPLOYEE','SELF','SIM-E0199');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0200','sim_emp_0200','SIM-E0200','EMPLOYEE','SELF','SIM-E0200');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0201','sim_emp_0201','SIM-E0201','EMPLOYEE','SELF','SIM-E0201');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0202','sim_emp_0202','SIM-E0202','EMPLOYEE','SELF','SIM-E0202');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0203','sim_emp_0203','SIM-E0203','EMPLOYEE','SELF','SIM-E0203');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0204','sim_emp_0204','SIM-E0204','EMPLOYEE','SELF','SIM-E0204');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0205','sim_emp_0205','SIM-E0205','EMPLOYEE','SELF','SIM-E0205');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0206','sim_emp_0206','SIM-E0206','EMPLOYEE','SELF','SIM-E0206');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0207','sim_emp_0207','SIM-E0207','EMPLOYEE','SELF','SIM-E0207');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0208','sim_emp_0208','SIM-E0208','EMPLOYEE','SELF','SIM-E0208');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0209','sim_emp_0209','SIM-E0209','EMPLOYEE','SELF','SIM-E0209');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0210','sim_emp_0210','SIM-E0210','EMPLOYEE','SELF','SIM-E0210');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0211','sim_emp_0211','SIM-E0211','EMPLOYEE','SELF','SIM-E0211');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0212','sim_emp_0212','SIM-E0212','EMPLOYEE','SELF','SIM-E0212');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0213','sim_emp_0213','SIM-E0213','EMPLOYEE','SELF','SIM-E0213');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0214','sim_emp_0214','SIM-E0214','EMPLOYEE','SELF','SIM-E0214');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0215','sim_emp_0215','SIM-E0215','EMPLOYEE','SELF','SIM-E0215');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0216','sim_emp_0216','SIM-E0216','EMPLOYEE','SELF','SIM-E0216');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0217','sim_emp_0217','SIM-E0217','EMPLOYEE','SELF','SIM-E0217');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0218','sim_emp_0218','SIM-E0218','EMPLOYEE','SELF','SIM-E0218');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0219','sim_emp_0219','SIM-E0219','EMPLOYEE','SELF','SIM-E0219');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0220','sim_emp_0220','SIM-E0220','EMPLOYEE','SELF','SIM-E0220');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0221','sim_emp_0221','SIM-E0221','EMPLOYEE','SELF','SIM-E0221');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0222','sim_emp_0222','SIM-E0222','EMPLOYEE','SELF','SIM-E0222');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0223','sim_emp_0223','SIM-E0223','EMPLOYEE','SELF','SIM-E0223');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0224','sim_emp_0224','SIM-E0224','EMPLOYEE','SELF','SIM-E0224');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0225','sim_emp_0225','SIM-E0225','EMPLOYEE','SELF','SIM-E0225');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0226','sim_emp_0226','SIM-E0226','EMPLOYEE','SELF','SIM-E0226');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0227','sim_emp_0227','SIM-E0227','EMPLOYEE','SELF','SIM-E0227');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0228','sim_emp_0228','SIM-E0228','EMPLOYEE','SELF','SIM-E0228');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0229','sim_emp_0229','SIM-E0229','EMPLOYEE','SELF','SIM-E0229');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0230','sim_emp_0230','SIM-E0230','EMPLOYEE','SELF','SIM-E0230');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0231','sim_emp_0231','SIM-E0231','EMPLOYEE','SELF','SIM-E0231');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0232','sim_emp_0232','SIM-E0232','EMPLOYEE','SELF','SIM-E0232');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0233','sim_emp_0233','SIM-E0233','EMPLOYEE','SELF','SIM-E0233');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0234','sim_emp_0234','SIM-E0234','EMPLOYEE','SELF','SIM-E0234');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0235','sim_emp_0235','SIM-E0235','EMPLOYEE','SELF','SIM-E0235');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0236','sim_emp_0236','SIM-E0236','EMPLOYEE','SELF','SIM-E0236');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0237','sim_emp_0237','SIM-E0237','EMPLOYEE','SELF','SIM-E0237');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0238','sim_emp_0238','SIM-E0238','EMPLOYEE','SELF','SIM-E0238');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0239','sim_emp_0239','SIM-E0239','EMPLOYEE','SELF','SIM-E0239');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-E0240','sim_emp_0240','SIM-E0240','EMPLOYEE','SELF','SIM-E0240');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-ADMIN','sim_system_admin',NULL,'SYSTEM_ADMIN','ALL','CO-SIM');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-REVIEW','sim_dept_reviewer',NULL,'DEPT_REVIEWER','ALL','CO-SIM');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-AUDIT','sim_auditor',NULL,'AUDITOR','ALL','CO-SIM');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-TEAM_ASSISTANT-01-01','sim_team_assistant_01_01',NULL,'TEAM_ASSISTANT','TEAM','TEAM-01-01');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-TEAM_LEADER-01-01','sim_team_leader_01_01',NULL,'TEAM_LEADER','TEAM','TEAM-01-01');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-TEAM_ASSISTANT-01-02','sim_team_assistant_01_02',NULL,'TEAM_ASSISTANT','TEAM','TEAM-01-02');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-TEAM_LEADER-01-02','sim_team_leader_01_02',NULL,'TEAM_LEADER','TEAM','TEAM-01-02');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-TEAM_ASSISTANT-01-03','sim_team_assistant_01_03',NULL,'TEAM_ASSISTANT','TEAM','TEAM-01-03');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-TEAM_LEADER-01-03','sim_team_leader_01_03',NULL,'TEAM_LEADER','TEAM','TEAM-01-03');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-TEAM_ASSISTANT-02-01','sim_team_assistant_02_01',NULL,'TEAM_ASSISTANT','TEAM','TEAM-02-01');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-TEAM_LEADER-02-01','sim_team_leader_02_01',NULL,'TEAM_LEADER','TEAM','TEAM-02-01');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-TEAM_ASSISTANT-02-02','sim_team_assistant_02_02',NULL,'TEAM_ASSISTANT','TEAM','TEAM-02-02');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-TEAM_LEADER-02-02','sim_team_leader_02_02',NULL,'TEAM_LEADER','TEAM','TEAM-02-02');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-TEAM_ASSISTANT-02-03','sim_team_assistant_02_03',NULL,'TEAM_ASSISTANT','TEAM','TEAM-02-03');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-TEAM_LEADER-02-03','sim_team_leader_02_03',NULL,'TEAM_LEADER','TEAM','TEAM-02-03');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-TEAM_ASSISTANT-03-01','sim_team_assistant_03_01',NULL,'TEAM_ASSISTANT','TEAM','TEAM-03-01');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-TEAM_LEADER-03-01','sim_team_leader_03_01',NULL,'TEAM_LEADER','TEAM','TEAM-03-01');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-TEAM_ASSISTANT-03-02','sim_team_assistant_03_02',NULL,'TEAM_ASSISTANT','TEAM','TEAM-03-02');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-TEAM_LEADER-03-02','sim_team_leader_03_02',NULL,'TEAM_LEADER','TEAM','TEAM-03-02');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-TEAM_ASSISTANT-03-03','sim_team_assistant_03_03',NULL,'TEAM_ASSISTANT','TEAM','TEAM-03-03');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-TEAM_LEADER-03-03','sim_team_leader_03_03',NULL,'TEAM_LEADER','TEAM','TEAM-03-03');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-TEAM_ASSISTANT-04-01','sim_team_assistant_04_01',NULL,'TEAM_ASSISTANT','TEAM','TEAM-04-01');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-TEAM_LEADER-04-01','sim_team_leader_04_01',NULL,'TEAM_LEADER','TEAM','TEAM-04-01');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-TEAM_ASSISTANT-04-02','sim_team_assistant_04_02',NULL,'TEAM_ASSISTANT','TEAM','TEAM-04-02');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-TEAM_LEADER-04-02','sim_team_leader_04_02',NULL,'TEAM_LEADER','TEAM','TEAM-04-02');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-TEAM_ASSISTANT-04-03','sim_team_assistant_04_03',NULL,'TEAM_ASSISTANT','TEAM','TEAM-04-03');

INSERT INTO `users` (`user_id`,`username`,`employee_id`,`role_code`,`scope_type`,`scope_id`) VALUES ('U-TEAM_LEADER-04-03','sim_team_leader_04_03',NULL,'TEAM_LEADER','TEAM','TEAM-04-03');
