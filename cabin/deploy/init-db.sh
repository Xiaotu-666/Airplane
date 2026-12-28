#!/bin/sh
# Official mysql entrypoint may source this file. Keep credentials out of command arguments.
(
set -eu
for value in "$PERSONNEL_DB_PASSWORD" "$PERSONNEL_MIGRATION_PASSWORD" "$PERFORMANCE_DB_PASSWORD" "$PERFORMANCE_MIGRATION_PASSWORD"; do
  case "$value" in ''|*[!A-Za-z0-9_-]*) echo "Invalid generated credential" >&2; exit 1;; esac
done
MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysql --protocol=socket -uroot <<SQL
CREATE DATABASE personnel_db CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_as_cs;
CREATE DATABASE performance_db CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_as_cs;
CREATE USER 'personnel_app'@'%' IDENTIFIED BY '$PERSONNEL_DB_PASSWORD';
CREATE USER 'personnel_migration'@'%' IDENTIFIED BY '$PERSONNEL_MIGRATION_PASSWORD';
CREATE USER 'performance_app'@'%' IDENTIFIED BY '$PERFORMANCE_DB_PASSWORD';
CREATE USER 'performance_migration'@'%' IDENTIFIED BY '$PERFORMANCE_MIGRATION_PASSWORD';
GRANT SELECT, INSERT, UPDATE, DELETE ON personnel_db.* TO 'personnel_app'@'%';
GRANT ALL ON personnel_db.* TO 'personnel_migration'@'%';
GRANT SELECT, INSERT, UPDATE, DELETE ON performance_db.* TO 'performance_app'@'%';
GRANT ALL ON performance_db.* TO 'performance_migration'@'%';
SQL
)
