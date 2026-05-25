# 🛒 Mini Commerce

> **재사용 가능한 미니 커머스 풀스택 데모 앱** — FastAPI 백엔드 + React 프론트엔드. `docker compose up` 한 줄로 동작하는 독립 실행형 데모입니다.

---

## 🎯 무엇인가요

회원가입부터 장바구니·주문까지 동작하는 **최소 기능의 풀스택 커머스 데모**입니다. 그대로 띄워 시연하거나, 새 프로젝트의 출발점(보일러플레이트)으로 가져다 쓰기 좋게 만들었습니다.

- **인증**: JWT 로그인/회원가입 + 역할 기반 접근 제어(RBAC: 일반/관리자)
- **상품**: 목록(페이지네이션) · 상세 · 관리자 등록/수정
- **주문 흐름**: 장바구니(담기/수량변경/삭제) → 모의 결제 체크아웃 → 주문 내역
- **백엔드**: FastAPI + SQLAlchemy 2 async + MySQL 8 + Redis 7
- **프론트**: React 18 + Vite + Tailwind (SPA, nginx 정적 서빙)
- **운영 편의 기능**: 헬스체크 · Prometheus 메트릭 · 구조화 로그 · 버전 엔드포인트

---

## 🏗️ 아키텍처

```mermaid
flowchart LR
    subgraph Local["Local (docker compose)"]
        Browser["🌐 Browser"]
        Frontend["🖥️ Frontend :3000\n(React + Vite → nginx)"]
        subgraph Backend["Backend :8000"]
            FastAPI["FastAPI\n(Gunicorn + Uvicorn)"]
        end
        MySQL[("🗄️ MySQL 8\n:3306")]
        Redis[("⚡ Redis 7\n:6379")]
    end

    Browser --> Frontend
    Browser -->|"REST + JWT"| FastAPI
    FastAPI --> MySQL
    FastAPI --> Redis
```

> 자세한 다이어그램 → [docs/architecture.md](docs/architecture.md)

---

## 🛠️ 기술 스택

| 계층 | 기술 |
|------|------|
| **Framework** | FastAPI 0.115, Python 3.12 |
| **Server** | Gunicorn + Uvicorn worker |
| **ORM** | SQLAlchemy 2 async + Alembic |
| **DB** | MySQL 8 (asyncmy 드라이버) |
| **Cache/Session** | Redis 7 |
| **Auth** | JWT (python-jose) + bcrypt (passlib) |
| **Validation** | Pydantic v2 |
| **Logging** | structlog (JSON) |
| **Metrics** | prometheus-fastapi-instrumentator |
| **Rate Limit** | 커스텀 Redis 리미터 (로그인 5회/분) |
| **Testing** | pytest + pytest-asyncio + testcontainers |
| **Lint/Format** | ruff, mypy |
| **Config** | Pydantic Settings (.env) |
| **Frontend** | React 18 + Vite + TypeScript |
| **Frontend 스타일** | Tailwind CSS |
| **Frontend 라우팅/상태** | React Router v6, zustand |
| **Frontend HTTP** | axios (JWT 인터셉터 + 401 자동 refresh) |
| **Frontend 테스트** | Vitest + @testing-library/react |
| **Frontend 서빙** | nginx (정적 빌드, SPA 라우팅) |

---

## 🚀 Quick Start

**요구사항:** Docker + Docker Compose

```bash
# 1. 저장소 복제
git clone <repo-url> mini-commerce
cd mini-commerce

# 2. 환경 변수 설정 (선택사항 — .env.example이 기본값으로 동작)
cp .env.example .env
# .env 파일에서 JWT_SECRET_KEY 등 변경 (프로덕션 배포 시 필수)

# 3. 실행 (MySQL + Redis + Backend + Frontend + 시드 데이터 자동 적용)
docker compose up --build

# 4. 브라우저로 접속
open http://localhost:3000      # 프론트엔드 (쇼핑 화면)
open http://localhost:8000/docs # 백엔드 Swagger UI
```

> **첫 실행 시 약 2~3분 소요됩니다** (Docker 이미지 빌드 + DB 마이그레이션 + 시드 데이터 + 프론트 빌드).

### 접속 URL

| 서비스 | URL | 설명 |
|--------|-----|------|
| **Frontend** | http://localhost:3000 | 쇼핑 화면 (React SPA) |
| **Backend API** | http://localhost:8000 | REST API (`/api/v1` 프리픽스) |
| **Swagger UI** | http://localhost:8000/docs | 인터랙티브 API 문서 |

### 🛍️ 시연 흐름 (브라우저)

1. http://localhost:3000 접속 → 상품 목록 확인
2. **회원가입** (또는 시드 계정 `alice` / `Alice1234!` 로 **로그인**)
3. 상품 상세 → **장바구니에 담기** → 수량 변경
4. **체크아웃** → 주문 생성 → 성공/실패 결과 확인
5. **주문 내역**에서 방금 만든 주문 확인
6. 관리자(`admin` / `Admin1234!`)로 로그인하면 상단 **Admin** 메뉴에서 상품 등록/수정 가능

<!-- 화면 캡처 placeholder — 실제 스크린샷은 추후 추가
![상품 목록](docs/screenshots/products.png)
![장바구니](docs/screenshots/cart.png)
![체크아웃](docs/screenshots/checkout.png)
-->

---

## 📁 디렉토리 구조

```
mini-commerce/
├── README.md               # 이 파일
├── .gitignore
├── .env.example            # 환경변수 템플릿 (복사해서 .env로 사용)
├── docker-compose.yml      # MySQL + Redis + Backend + Frontend
├── docs/
│   ├── architecture.md     # Mermaid 다이어그램 + 데이터 모델
│   ├── api.md              # API 레퍼런스
│   └── configuration.md    # 환경변수 전체 목록
├── backend/
│   ├── Dockerfile          # Multi-stage build
│   ├── pyproject.toml      # Poetry + ruff + mypy + pytest 설정
│   ├── alembic.ini
│   ├── alembic/
│   │   └── versions/       # 마이그레이션 파일
│   ├── app/
│   │   ├── main.py         # FastAPI 앱 생성 + lifespan
│   │   ├── config.py       # Pydantic Settings
│   │   ├── logging_config.py
│   │   ├── db.py           # SQLAlchemy 엔진 + 세션
│   │   ├── redis_client.py
│   │   ├── security.py     # JWT + bcrypt
│   │   ├── exceptions.py
│   │   ├── middleware.py   # RequestID + SecurityHeaders
│   │   ├── deps.py         # FastAPI 의존성
│   │   ├── models/         # SQLAlchemy ORM 모델
│   │   ├── schemas/        # Pydantic 스키마
│   │   ├── api/            # 라우터 (auth/products/cart/orders/admin)
│   │   └── services/       # 비즈니스 로직
│   └── tests/
│       ├── conftest.py
│       ├── unit/           # 단위 테스트 (외부 의존 없음)
│       └── integration/    # 통합 테스트 (mocked)
├── frontend/
│   ├── Dockerfile          # Multi-stage (node 빌드 → nginx 서빙, non-root)
│   ├── nginx.conf          # SPA 라우팅 (try_files → index.html)
│   ├── package.json        # Vite + React + 스크립트
│   ├── vite.config.ts      # 빌드 + git commit/build time 주입
│   ├── index.html
│   ├── src/
│   │   ├── main.tsx, App.tsx, router.tsx
│   │   ├── api/            # client(axios+인터셉터), auth/products/cart/orders
│   │   ├── store/          # authStore (zustand + localStorage)
│   │   ├── pages/          # Login/Signup/ProductList/Detail/Cart/Checkout/Orders/Admin
│   │   ├── components/     # Layout/Navbar/ProductCard/ProtectedRoute/AdminRoute/ErrorBoundary
│   │   └── types/          # API 응답 타입
│   └── tests/              # Vitest 컴포넌트 테스트
└── scripts/
    ├── seed.py             # 시드 데이터 스크립트
    └── init.sql            # MySQL 초기화 훅
```

---

## 📡 API 표

> 전체 API는 **http://localhost:8000/docs** (Swagger UI) 또는 [docs/api.md](docs/api.md) 참조.

| 메서드 | 경로 | 인증 | 설명 |
|--------|------|------|------|
| `POST` | `/api/v1/auth/register` | — | 회원가입 |
| `POST` | `/api/v1/auth/login` | — | 로그인 (5회/분 제한) |
| `POST` | `/api/v1/auth/refresh` | — | 토큰 갱신 |
| `GET` | `/api/v1/auth/me` | ✓ | 내 프로필 |
| `GET` | `/api/v1/products` | — | 상품 목록 (페이지네이션) |
| `GET` | `/api/v1/products/{id}` | — | 상품 상세 |
| `POST` | `/api/v1/products` | Admin | 상품 등록 |
| `PATCH` | `/api/v1/products/{id}` | Admin | 상품 수정 |
| `GET` | `/api/v1/cart` | ✓ | 장바구니 조회 |
| `POST` | `/api/v1/cart/items` | ✓ | 장바구니 추가 |
| `PUT` | `/api/v1/cart/items/{product_id}` | ✓ | 수량 변경 |
| `DELETE` | `/api/v1/cart/items/{product_id}` | ✓ | 아이템 삭제 |
| `POST` | `/api/v1/orders` | ✓ | 주문 생성 (장바구니→주문) |
| `GET` | `/api/v1/orders` | ✓ | 주문 내역 |
| `GET` | `/api/v1/admin/stats` | Admin | 관리자 통계 |

---

## ⚙️ 핵심 환경변수

> 전체 목록 → [docs/configuration.md](docs/configuration.md)

| 변수 | 기본값 | 설명 |
|------|--------|------|
| `JWT_SECRET_KEY` | `change-me-in-production` | **⚠️ 프로덕션에서 반드시 변경** |
| `DATABASE_URL` | `mysql+asyncmy://...@mysql:3306/...` | MySQL 연결 URL |
| `REDIS_URL` | `redis://redis:6379/0` | Redis 연결 URL |
| `ALLOWED_ORIGINS` | `http://localhost:3000` | CORS 허용 오리진 (콤마 구분) |
| `MOCK_PAYMENT_FAILURE_RATE` | `0.0` | 결제 실패율 (0.0~1.0) |
| `LOG_LEVEL` | `INFO` | 로그 레벨 |
| `RUN_MIGRATIONS_ON_START` | `false` | 시작 시 Alembic 마이그레이션 실행 |

---

## 🔍 운영 엔드포인트

| 엔드포인트 | 설명 |
|-----------|------|
| `GET /healthz/live` | Liveness probe — 항상 200 |
| `GET /healthz/ready` | Readiness probe — DB/Redis 연결 확인 |
| `GET /metrics` | Prometheus 메트릭 (비즈니스 메트릭 포함) |
| `GET /version` | `{version, git_commit, build_time}` |
| `GET /docs` | Swagger UI |
| `GET /redoc` | ReDoc |

---

## 🧪 테스트 실행

```bash
cd backend

# 모든 테스트 (외부 의존 없이 실행 가능)
poetry run pytest

# 커버리지 HTML 리포트
poetry run pytest --cov-report=html
open htmlcov/index.html

# 린트 검사
poetry run ruff check .

# 타입 검사
poetry run mypy app/
```

### 프론트엔드 테스트 (외부 의존 없이 실행)

```bash
cd frontend
npm install
npm run test     # Vitest 컴포넌트 테스트 (ProductCard / LoginPage / CartItemRow)
npm run build    # 타입 체크 + 프로덕션 빌드
```

---

## 👤 시드 계정

| 역할 | 사용자명 | 비밀번호 | 이메일 |
|------|----------|----------|--------|
| 관리자 | `admin` | `Admin1234!` | admin@minicommerce.local |
| 일반 사용자 | `alice` | `Alice1234!` | alice@minicommerce.local |
| 일반 사용자 | `bob` | `Bob1234!` | bob@minicommerce.local |

> 시드 상품: 총 20개 (Electronics / Clothing / Books / Home & Kitchen / Sports)

---

## 🔧 트러블슈팅

### `docker compose up` 후 backend가 계속 재시작됨

MySQL 초기화에 시간이 걸릴 수 있습니다. `depends_on: condition: service_healthy`로 대기하지만, 첫 실행 시 30~60초가 소요될 수 있습니다.

```bash
# 로그 확인
docker compose logs -f backend
docker compose logs -f mysql
```

### 포트 충돌

```bash
# 사용 중인 포트 확인
lsof -i :3306  # MySQL
lsof -i :6379  # Redis
lsof -i :8000  # Backend
lsof -i :3000  # Frontend
```

### 프론트엔드에서 CORS 에러가 발생함

브라우저 콘솔에 `blocked by CORS policy`가 보이면 백엔드의 `ALLOWED_ORIGINS`에 프론트 주소가 포함됐는지 확인하세요. 기본값(`.env.example`)에 `http://localhost:3000`이 이미 포함되어 있습니다.

```bash
# .env / .env.example
ALLOWED_ORIGINS=http://localhost:3000,http://localhost:5173
```

변경 후에는 backend를 재시작해야 적용됩니다: `docker compose up -d --build backend`.

### 프론트에서 백엔드 주소가 안 바뀜 (VITE_API_BASE_URL)

`VITE_API_BASE_URL`은 **런타임이 아니라 빌드 시점**에 번들에 인라인됩니다. 값을 바꾸면 프론트 이미지를 **다시 빌드**해야 합니다.

```bash
# compose 빌드 인자로 주입 (브라우저에서 접근 가능한 주소여야 함 — container hostname X)
VITE_API_BASE_URL=http://localhost:8000 docker compose up -d --build frontend
```

> 주의: 이 값은 브라우저가 호출하는 주소이므로 `http://backend:8000`(컨테이너 내부 hostname)이 아니라 호스트에서 접근 가능한 `http://localhost:8000`이어야 합니다.

### 데이터 초기화

```bash
docker compose down -v  # 볼륨 포함 삭제
docker compose up --build
```

### `poetry install` 실패 (로컬 개발)

Python 3.12 필요. pyenv 사용 권장:
```bash
pyenv install 3.12.0
pyenv local 3.12.0
```

---

## 📄 라이선스

MIT License — 자유롭게 사용, 수정, 배포 가능합니다.
