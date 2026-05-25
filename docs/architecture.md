# Architecture

## System Overview

```mermaid
flowchart TB
    subgraph Client["Client Layer"]
        Browser["Browser"]
        Frontend["Frontend SPA\nReact + Vite → nginx\n:3000"]
    end

    subgraph Backend["Backend :8000"]
        FastAPI["FastAPI App\n:8000\nGunicorn + Uvicorn Workers"]
        subgraph Middleware["Middleware Stack"]
            CORS["CORS Middleware"]
            RequestID["RequestID Middleware"]
            SecHeaders["Security Headers"]
        end
        subgraph Routers["API Routers"]
            Auth["/api/v1/auth"]
            Products["/api/v1/products"]
            Cart["/api/v1/cart"]
            Orders["/api/v1/orders"]
            Admin["/api/v1/admin"]
        end
        subgraph Services["Service Layer"]
            AuthSvc["auth_service"]
            ProductSvc["product_service"]
            CartSvc["cart_service"]
            OrderSvc["order_service"]
            PayMock["payment_mock"]
        end
        subgraph Ops["Operations"]
            Health["/healthz/live\n/healthz/ready"]
            Metrics["/metrics\n(Prometheus)"]
            Version["/version"]
        end
    end

    subgraph Storage["Storage Layer"]
        MySQL[("MySQL 8\n:3306")]
        Redis[("Redis 7\n:6379")]
    end

    Browser -->|"static assets"| Frontend
    Browser -->|"REST + JWT (CORS)"| FastAPI
    FastAPI --> Middleware
    Middleware --> Routers
    Routers --> Services
    Services --> MySQL
    CartSvc --> Redis
    OrderSvc --> Redis
```

## Request Flow

```mermaid
sequenceDiagram
    participant C as Client
    participant F as FastAPI
    participant MW as Middleware
    participant S as Service
    participant DB as MySQL
    participant R as Redis

    C->>F: POST /api/v1/orders
    F->>MW: RequestIDMiddleware assigns request_id
    MW->>F: Bearer token validated (JWT)
    F->>S: order_service.create_order_from_cart(user_id)
    S->>R: GET cart:{user_id}
    R-->>S: {product_id: qty, ...}
    S->>DB: SELECT products WHERE id IN (...)
    DB-->>S: product records
    S->>DB: INSERT orders + order_items
    S->>S: payment_mock.process_payment()
    S->>DB: UPDATE order.status = PAID/FAILED
    S->>R: DEL cart:{user_id}
    S-->>F: OrderResponse
    F-->>C: 201 Created + JSON
```

## Data Model

```mermaid
erDiagram
    users {
        int id PK
        varchar email UK
        varchar username UK
        varchar hashed_password
        varchar full_name
        enum role "admin|user"
        bool is_active
        datetime created_at
        datetime updated_at
    }

    products {
        int id PK
        varchar name
        text description
        decimal price
        int stock
        varchar category
        varchar image_url
        bool is_active
        datetime created_at
        datetime updated_at
    }

    orders {
        int id PK
        int user_id FK
        enum status "pending|paid|failed|cancelled"
        decimal total_amount
        varchar payment_ref
        text note
        datetime created_at
        datetime updated_at
    }

    order_items {
        int id PK
        int order_id FK
        int product_id FK
        int quantity
        decimal unit_price
    }

    users ||--o{ orders : "places"
    orders ||--|{ order_items : "contains"
    products ||--o{ order_items : "included in"
```

## Redis Data Structure

Cart data is stored as a Redis Hash:

```
KEY:   cart:{user_id}              (e.g., cart:42)
TYPE:  Hash
FIELD: {product_id}  VALUE: {quantity}
TTL:   7 days (configurable via REDIS_CART_TTL_SECONDS)

Example:
  cart:42 → { "1": "3", "7": "1" }
```

## Security Model

- **Authentication**: Stateless JWT (Access Token 30m + Refresh Token 7d)
- **Authorization**: Role-based (`user` / `admin`) checked in FastAPI dependencies
- **Rate Limiting**: `/auth/login` limited to 5 req/min per IP (custom Redis limiter in `app/rate_limit.py`)
- **Transport**: Security headers middleware (HSTS, X-Frame-Options, etc.)
- **Secrets**: All secrets via environment variables; never committed
