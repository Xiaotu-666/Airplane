#!/bin/sh
# Member A only: identity_db and workflow_db. Personnel/event/performance databases
# are owned and initialized by their own service owners.
set -eu
for value in "$IDENTITY_DB_PASSWORD" "$WORKFLOW_DB_PASSWORD"; do
  case "$value" in
    ''|*[!A-Za-z0-9_-]*)
      echo "Database credentials may contain only letters, digits, underscore and hyphen." >&2
      exit 1
      ;;
  esac
done

MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysql --protocol=socket -uroot <<SQL
CREATE DATABASE identity_db CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_as_cs;
CREATE DATABASE workflow_db CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_as_cs;

CREATE USER 'identity_app'@'%' IDENTIFIED BY '$IDENTITY_DB_PASSWORD';
GRANT ALL PRIVILEGES ON identity_db.* TO 'identity_app'@'%';

CREATE USER 'workflow_app'@'%' IDENTIFIED BY '$WORKFLOW_DB_PASSWORD';
GRANT ALL PRIVILEGES ON workflow_db.* TO 'workflow_app'@'%';
FLUSH PRIVILEGES;
SQL
