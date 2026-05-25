# API Reference

> For interactive documentation, visit **http://localhost:8000/docs** (Swagger UI) or `/redoc`.
> All endpoints are prefixed with `/api/v1`.

## Authentication

All protected endpoints require a Bearer token in the `Authorization` header:
```
Authorization: Bearer <access_token>
```

---

## Auth Endpoints

| Method | Path | Auth | Description |
|--------|------|------|-------------|
| `POST` | `/auth/register` | — | Register new user |
| `POST` | `/auth/login` | — | Login (rate limited 5/min) |
| `POST` | `/auth/refresh` | — | Refresh access token |
| `POST` | `/auth/logout` | ✓ | Logout (discard token client-side) |
| `GET` | `/auth/me` | ✓ | Get current user profile |

### POST /auth/register
```json
// Request
{ "email": "user@example.com", "username": "alice", "password": "SecurePass123!" }

// Response 201
{ "id": 1, "email": "user@example.com", "username": "alice", "role": "user", ... }
```

### POST /auth/login
```json
// Request
{ "username": "alice", "password": "SecurePass123!" }

// Response 200
{ "access_token": "eyJ...", "refresh_token": "eyJ...", "token_type": "bearer" }
```

---

## Product Endpoints

| Method | Path | Auth | Description |
|--------|------|------|-------------|
| `GET` | `/products` | — | List products (paginated) |
| `GET` | `/products/{id}` | — | Get product details |
| `POST` | `/products` | Admin | Create product |
| `PATCH` | `/products/{id}` | Admin | Update product |

### GET /products
Query params: `page` (default 1), `page_size` (default 20, max 100), `category`

```json
// Response 200
{
  "items": [{ "id": 1, "name": "...", "price": "29.99", "stock": 50, ... }],
  "total": 20, "page": 1, "page_size": 20, "pages": 1
}
```

---

## Cart Endpoints

| Method | Path | Auth | Description |
|--------|------|------|-------------|
| `GET` | `/cart` | ✓ | Get current cart |
| `POST` | `/cart/items` | ✓ | Add item to cart |
| `PUT` | `/cart/items/{product_id}` | ✓ | Update item quantity |
| `DELETE` | `/cart/items/{product_id}` | ✓ | Remove item |
| `DELETE` | `/cart` | ✓ | Clear entire cart |

### POST /cart/items
```json
// Request
{ "product_id": 1, "quantity": 2 }

// Response 201
{
  "user_id": 42,
  "items": [{ "product_id": 1, "quantity": 2, "unit_price": "29.99", "subtotal": "59.98", ... }],
  "total": "59.98",
  "item_count": 2
}
```

---

## Order Endpoints

| Method | Path | Auth | Description |
|--------|------|------|-------------|
| `POST` | `/orders` | ✓ | Create order from cart |
| `GET` | `/orders` | ✓ | List order history |

### POST /orders
Converts the current cart into an order and processes mock payment.

```json
// Response 201
{
  "id": 1,
  "status": "paid",  // or "failed" if MOCK_PAYMENT_FAILURE_RATE > 0
  "total_amount": "59.98",
  "payment_ref": "MOCK-ABC123DEF456",
  "items": [{ "product_id": 1, "quantity": 2, "unit_price": "29.99" }],
  ...
}
```

---

## Admin Endpoints

| Method | Path | Auth | Description |
|--------|------|------|-------------|
| `GET` | `/admin/stats` | Admin | Platform statistics |
| `GET` | `/admin/users` | Admin | List all users |

---

## Operations Endpoints

| Method | Path | Description |
|--------|------|-------------|
| `GET` | `/healthz/live` | Liveness probe (always 200) |
| `GET` | `/healthz/ready` | Readiness probe (checks DB + Redis) |
| `GET` | `/metrics` | Prometheus metrics |
| `GET` | `/version` | Version info |
| `GET` | `/docs` | Swagger UI |
| `GET` | `/redoc` | ReDoc |

---

## Error Responses

All errors follow the standard format:
```json
{ "detail": "Human-readable error message" }
```

| Status | Meaning |
|--------|---------|
| 400 | Bad Request (validation error) |
| 401 | Unauthorized (missing/invalid token) |
| 402 | Payment Required (mock payment failed) |
| 403 | Forbidden (insufficient role) |
| 404 | Not Found |
| 409 | Conflict (duplicate email/username) |
| 422 | Unprocessable Entity (Pydantic validation) |
| 429 | Too Many Requests (rate limited) |
| 500 | Internal Server Error |

---

## Frontend Usage Map

The React frontend (`frontend/`) consumes these endpoints. All calls go through
`src/api/client.ts` (axios instance with `baseURL = ${VITE_API_BASE_URL}/api/v1`),
which auto-attaches the JWT `Authorization` header and, on a `401`, transparently
calls `/auth/refresh` once before retrying.

| Endpoint | Called from (page / component) | API module |
|----------|--------------------------------|------------|
| `POST /auth/register` | `SignupPage` (가입 후 자동 로그인) | `api/auth.ts` |
| `POST /auth/login` | `LoginPage`, `SignupPage` | `api/auth.ts` |
| `POST /auth/refresh` | axios 401 인터셉터 (`api/client.ts`) | `api/client.ts` |
| `GET /auth/me` | 로그인 직후 + 새로고침 시 (`App.tsx`) — role 기반 가드 hydrate | `api/auth.ts` |
| `POST /auth/logout` | `Navbar` 로그아웃 버튼 | `api/auth.ts` |
| `GET /products` | `ProductListPage` (페이지네이션) | `api/products.ts` |
| `GET /products/{id}` | `ProductDetailPage` | `api/products.ts` |
| `POST /products` | `AdminProductPage` (상품 등록) | `api/products.ts` |
| `PATCH /products/{id}` | `AdminProductPage` (상품 수정) | `api/products.ts` |
| `GET /cart` | `CartPage`, `CheckoutPage` | `api/cart.ts` |
| `POST /cart/items` | `ProductListPage`, `ProductDetailPage` (담기) | `api/cart.ts` |
| `PUT /cart/items/{product_id}` | `CartPage` (수량 변경) | `api/cart.ts` |
| `DELETE /cart/items/{product_id}` | `CartPage` (아이템 삭제) | `api/cart.ts` |
| `DELETE /cart` | `CartPage` (전체 비우기) | `api/cart.ts` |
| `POST /orders` | `CheckoutPage` (주문 생성) | `api/orders.ts` |
| `GET /orders` | `OrdersPage` (주문 내역) | `api/orders.ts` |

> **Auth note:** the frontend treats roles case-insensitively. The backend
> serializes `UserRole` as `"ADMIN"` / `"USER"` (uppercase); `AdminRoute`
> and the Navbar use `role.toUpperCase() === 'ADMIN'`.
