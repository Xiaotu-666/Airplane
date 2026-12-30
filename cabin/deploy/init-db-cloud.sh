#!/bin/sh
# Executed once by the MySQL image on an empty data volume.
# Each logical service has its own database and credentials; no cross-database grants are issued.
set -eu
for value in "$IDENTITY_DB_PASSWORD" "$PERSONNEL_DB_PASSWORD" "$PERSONNEL_MIGRATION_PASSWORD" \
    "$EVENT_DB_PASSWORD" "$PERFORMANCE_DB_PASSWORD" "$PERFORMANCE_MIGRATION_PASSWORD" "$WORKFLOW_DB_PASSWORD"; do
  case "$value" in
    ''|*[!A-Za-z0-9_-]*)
      echo "Database credentials may contain only letters, digits, underscore and hyphen." >&2
      exit 1
      ;;
  esac
done

MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysql --protocol=socket -uroot <<SQL
CREATE DATABASE identity_db CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_as_cs;
CREATE DATABASE personnel_db CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_as_cs;
CREATE DATABASE event_db CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_as_cs;
CREATE DATABASE performance_db CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_as_cs;
CREATE DATABASE workflow_db CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_as_cs;

CREATE USER 'identity_app'@'%' IDENTIFIED BY '$IDENTITY_DB_PASSWORD';
GRANT ALL PRIVILEGES ON identity_db.* TO 'identity_app'@'%';

CREATE USER 'personnel_app'@'%' IDENTIFIED BY '$PERSONNEL_DB_PASSWORD';
CREATE USER 'personnel_migration'@'%' IDENTIFIED BY '$PERSONNEL_MIGRATION_PASSWORD';
GRANT SELECT, INSERT, UPDATE, DELETE ON personnel_db.* TO 'personnel_app'@'%';
GRANT ALL PRIVILEGES ON personnel_db.* TO 'personnel_migration'@'%';

CREATE USER 'event_app'@'%' IDENTIFIED BY '$EVENT_DB_PASSWORD';
GRANT ALL PRIVILEGES ON event_db.* TO 'event_app'@'%';

CREATE USER 'performance_app'@'%' IDENTIFIED BY '$PERFORMANCE_DB_PASSWORD';
CREATE USER 'performance_migration'@'%' IDENTIFIED BY '$PERFORMANCE_MIGRATION_PASSWORD';
GRANT SELECT, INSERT, UPDATE, DELETE ON performance_db.* TO 'performance_app'@'%';
GRANT ALL PRIVILEGES ON performance_db.* TO 'performance_migration'@'%';

CREATE USER 'workflow_app'@'%' IDENTIFIED BY '$WORKFLOW_DB_PASSWORD';
GRANT ALL PRIVILEGES ON workflow_db.* TO 'workflow_app'@'%';
FLUSH PRIVILEGES;
SQL
