#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
if ! docker info >/dev/null 2>&1; then
  if [ "$(id -u)" != 0 ] || ! command -v dockerd >/dev/null; then echo 'Start Docker first.' >&2;exit 1;fi
  nohup dockerd >/var/log/cabin-docker.log 2>&1 </dev/null &
  for i in $(seq 1 30); do docker info >/dev/null 2>&1 && break;sleep 1;done
  docker info >/dev/null
fi
dc() {
  if [ -f deploy/target/performance.jar ]; then
    docker compose -f compose.yaml -f compose.demo.yaml --profile performance "$@"
  else
    docker compose -f compose.yaml -f compose.demo.yaml "$@"
  fi
}
case "${1:-status}" in
  up) dc up -d --build --wait --wait-timeout 240 ;;
  stop) dc stop ;;
  restart) dc restart personnel ;;
  status) dc ps -a ;;
  health) dc exec -T personnel wget -qO- http://127.0.0.1:8082/actuator/health/readiness;echo ;;
  *) echo 'Select up, stop, restart, status or health.' >&2;exit 1 ;;
esac
