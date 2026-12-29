#!/usr/bin/env bash
(
set -eu

for name in IDENTITY_DB_PASSWORD PERSONNEL_DB_PASSWORD PERSONNEL_MIGRATION_PASSWORD \
    EVENT_DB_PASSWORD PERFORMANCE_DB_PASSWORD PERFORMANCE_MIGRATION_PASSWORD WORKFLOW_DB_PASSWORD; do
  case "${!name}" in
    ''|*[!0123456789abcdefABCDEF]*) echo "Invalid database secret in $name" >&2; exit 1 ;;
  esac
done

MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysql --protocol=socket --user=root <<SQL
CREATE DATABASE identity_db CHARACTER SET utf8mb4;
CREATE DATABASE personnel_db CHARACTER SET utf8mb4;
CREATE DATABASE event_db CHARACTER SET utf8mb4;
CREATE DATABASE performance_db CHARACTER SET utf8mb4;
CREATE DATABASE workflow_db CHARACTER SET utf8mb4;

CREATE USER 'identity_app'@'%' IDENTIFIED BY '$IDENTITY_DB_PASSWORD';
CREATE USER 'personnel_app'@'%' IDENTIFIED BY '$PERSONNEL_DB_PASSWORD';
CREATE USER 'personnel_migration'@'%' IDENTIFIED BY '$PERSONNEL_MIGRATION_PASSWORD';
CREATE USER 'event_app'@'%' IDENTIFIED BY '$EVENT_DB_PASSWORD';
CREATE USER 'performance_app'@'%' IDENTIFIED BY '$PERFORMANCE_DB_PASSWORD';
CREATE USER 'performance_migration'@'%' IDENTIFIED BY '$PERFORMANCE_MIGRATION_PASSWORD';
CREATE USER 'workflow_app'@'%' IDENTIFIED BY '$WORKFLOW_DB_PASSWORD';

GRANT ALL ON identity_db.* TO 'identity_app'@'%';
GRANT SELECT, INSERT, UPDATE, DELETE ON personnel_db.* TO 'personnel_app'@'%';
GRANT ALL ON personnel_db.* TO 'personnel_migration'@'%';
GRANT ALL ON event_db.* TO 'event_app'@'%';
GRANT SELECT, INSERT, UPDATE, DELETE ON performance_db.* TO 'performance_app'@'%';
GRANT ALL ON performance_db.* TO 'performance_migration'@'%';
GRANT ALL ON workflow_db.* TO 'workflow_app'@'%';
SQL
)
