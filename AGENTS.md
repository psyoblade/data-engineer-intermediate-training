# AGENTS.md

이 파일은 이 저장소에서 작업할 때 AI 코딩 에이전트(Claude Code, Codex 등)가 참고해야 할 가이드이다.

## 개요
데이터 엔지니어링 중급 실습 과정이다. 수강생이 `dayN/README.md` 를 위에서 아래로 따라 하며 Docker Compose 환경에서 실습한다.

## 구조
| 폴더 | 주제 |
|---|---|
| `day1/` | Docker Compose 기본 |
| `day2/` | 아파치 스쿱 테이블 수집 |
| `day3/` | 아파치 스파크 데이터 변환 (노트북) |
| `day4/` | 아파치 하이브 적재, 트리노 조인 |
| `day5/` | 지표 생성 프로젝트 (노트북) |

## 명령어
해당 day 폴더에서 실행한다. 기본 환경은 `docker compose up -d`, 종료는 `docker compose down` 이다.

day1 검사(CI 와 같은 것, 리눅스·WSL):

    bash ci/check-day1-compose.sh docker-compose.yml

## 규칙과 함정
- 실습의 기준은 README 의 순서다. yml 파일이 있다고 모두 띄우지 말 것. 이유: README 가 쓰지 않는 파일이 있고, 파일 생성·붙여 넣기·데이터 복사 같은 선행 작업 뒤에만 뜨는 구성이 있다.
- 실습 단계를 바꾸면 같은 day 의 README 와 Compose·노트북을 함께 고친다.
- README 의 문체, 번호 체계, 범례(:green_book: 기본, :blue_book: 중급, :closed_book: 고급)를 따른다.
- Trino 이미지는 `trinodb/trino:484` 로 고정한다. 버전을 올릴 때는 없어진 설정 때문에 기동이 실패할 수 있으니 day1·day4 의 `config.properties` 를 함께 확인한다(484 는 `discovery-server.enabled` 를 거부한다).
- Windows 에서 `core.autocrlf=true` 로 받으면 셸 스크립트와 설정 파일이 CRLF 가 되어 컨테이너에서 실패할 수 있다.
- `day5/Dockerfile` 은 심볼릭 링크다. `core.symlinks=false` 인 Windows 에서는 빌드에 쓸 수 없다.
- `day1/.env` 의 계정은 실습용 값이다. 실제 비밀번호나 토큰은 커밋하지 않는다.

## 변경과 검증
- `master` 에 직접 커밋하지 말고 브랜치와 PR 을 쓴다.
- CI 는 `day1/docker-compose.yml` 만 검사한다. 다른 day 를 바꾸면 직접 띄워 확인하고, 확인하지 못한 것은 PR 에 "미검증"으로 적는다.
