#!/usr/bin/env bash
# day1 Compose 파일 하나를 띄워 README 실습의 전제가 되는 동작을 확인하고 내린다.
# 사용: bash ci/check-day1-compose.sh <docker-compose.yml|trino-enabled.yml|ubuntu/docker-compose.yml>
set -euo pipefail

file=${1:?compose 파일 경로(day1 기준)가 필요하다}
cd "$(dirname "$0")/../day1"
WAIT_SECONDS=${WAIT_SECONDS:-180}

compose() { docker compose -f "$file" "$@"; }

cleanup() {
  status=$?
  if [ "$status" -ne 0 ]; then
    echo "::group::compose ps / logs ($file)"
    compose ps -a || true
    compose logs --no-color --tail 200 || true
    echo "::endgroup::"
  fi
  compose down -v --remove-orphans || true
  exit "$status"
}
trap cleanup EXIT

wait_for() {  # $1=설명, 나머지=성공할 때까지 반복할 명령
  local what=$1 end=$((SECONDS + WAIT_SECONDS))
  shift
  until "$@" >/dev/null 2>&1; do
    if [ "$SECONDS" -ge "$end" ]; then
      echo "::error::$what: ${WAIT_SECONDS}초 안에 준비되지 않음"
      "$@" || true
      return 1
    fi
    sleep 3
  done
  echo "OK  $what"
}

compose config -q
echo "OK  config"
compose up -d

out=$(compose exec -T ubuntu echo hello data engineer)
[ "$out" = "hello data engineer" ] || { echo "::error::ubuntu exec 출력이 다름: $out"; exit 1; }
echo "OK  ubuntu exec"

# TCP 로 확인한다. 초기화 중의 임시 서버는 소켓에만 응답한다.
mysql_query() { compose exec -T mysql mysql -h127.0.0.1 -uscott -ptiger default -N -e "$1"; }
wait_for "mysql 접속(scott)" mysql_query "SELECT 1"

charset=$(mysql_query "SELECT @@character_set_server" 2>/dev/null | tr -d '\r')
case "$charset" in
  utf8|utf8mb3) echo "OK  mysql charset=$charset" ;;
  *) echo "::error::my.cnf 가 적용되지 않음: character_set_server=$charset"; exit 1 ;;
esac

if compose config --services | grep -qx trino-coordinator; then
  trino_query() { compose exec -T trino-coordinator trino --execute "$1"; }
  wait_for "trino 기동" trino_query "SELECT 1"
  wait_for "trino 에서 mysql 카탈로그 조회" trino_query "SHOW SCHEMAS FROM mysql"
fi
