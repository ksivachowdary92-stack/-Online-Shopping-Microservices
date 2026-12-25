# Online Shopping Microservices Application

A complete, independently deployable **Java 21 + Spring Boot 3.3.5 + Spring Cloud 2023.0.3 + PostgreSQL** microservices project implementing:

1. **Discovery Server (`discovery-server`)** – Netflix Eureka Server on port `8761`
2. **API Gateway (`api-gateway`)** – Spring Cloud Gateway on port `8080`
3. **Product Service (`product-service`)** – CRUD & stock management on port `8081` (`productdb`)
4. **User Service (`user-service`)** – Registration & profile management on port `8082` (`userdb`)
5. **Order Service (`order-service`)** – Order placement using OpenFeign on port `8083` (`orderdb`)
6. **Payment Service (`payment-service`)** – Simulated payment processing on port `8084` (`paymentdb`)

> **Database Note:** Configured for **PostgreSQL** (works directly with **pgAdmin 4**) instead of MySQL.

---

## Microservices Architecture Diagram

```mermaid
flowchart TB
    Client["Postman / Frontend Client"] --> Gateway["API Gateway (Port 8080)"]
    Gateway --> Eureka["Eureka Discovery Server (Port 8761)"]

    Gateway -->|/api/products/**| Product["Product Service (Port 8081)"]
    Gateway -->|/api/users/**| User["User Service (Port 8082)"]
    Gateway -->|/api/orders/**| Order["Order Service (Port 8083)"]
    Gateway -->|/api/payments/**| Payment["Payment Service (Port 8084)"]

    Order -. OpenFeign .-> User
    Order -. OpenFeign .-> Product
    Order -. OpenFeign .-> Payment

    Product --> ProductDB[("PostgreSQL: productdb")]
    User --> UserDB[("PostgreSQL: userdb")]
    Order --> OrderDB[("PostgreSQL: orderdb")]
    Payment --> PaymentDB[("PostgreSQL: paymentdb")]

    Product -. Register .-> Eureka
    User -. Register .-> Eureka
    Order -. Register .-> Eureka
    Payment -. Register .-> Eureka
```

---

## Project Structure

```text
online-shopping-microservices/
├── discovery-server/          # Eureka Server (port 8761)
├── api-gateway/               # Spring Cloud Gateway (port 8080)
├── product-service/           # Product CRUD & stock (port 8081, productdb)
├── user-service/              # User registration & CRUD (port 8082, userdb)
├── order-service/             # Order placement + OpenFeign (port 8083, orderdb)
├── payment-service/           # Simulated payments (port 8084, paymentdb)
├── database/                  # PostgreSQL schema & seed scripts for pgAdmin
├── postman/                   # Ready-to-import Postman collection
├── docker-compose.yml         # One-command containerized stack
└── README.md
```

---

## Step 1: Set Up PostgreSQL Databases in pgAdmin

1. Open **pgAdmin 4** and connect to your local PostgreSQL server (`localhost:5432`).
2. Open the **Query Tool** on the default `postgres` database.
3. Run each statement in `database/01_create_databases.sql` **one by one**:
   ```sql
   CREATE DATABASE productdb;
   CREATE DATABASE userdb;
   CREATE DATABASE orderdb;
   CREATE DATABASE paymentdb;
   ```
4. Optionally run `database/02_productdb_schema.sql` through `database/05_paymentdb_schema.sql` in their respective databases to pre-create tables and sample products. (Hibernate `ddl-auto=update` also creates tables automatically on startup.)
5. If your local PostgreSQL password is NOT `postgres`, set the environment variable before running any service:
   ```powershell
   $env:DB_PASSWORD="your_pgadmin_password"
   ```
   Or update `spring.datasource.password` inside each service's `application.properties`.

---

## Step 2: Run the Microservices Locally (Recommended Order)

Open a separate terminal for each service (inside `online-shopping-microservices/`):

1. **Eureka Discovery Server (start first!)**
   ```powershell
   cd discovery-server
   mvn spring-boot:run
   ```
   Verify dashboard: http://localhost:8761

2. **Product Service**
   ```powershell
   cd product-service
   mvn spring-boot:run
   ```

3. **User Service**
   ```powershell
   cd user-service
   mvn spring-boot:run
   ```

4. **Payment Service**
   ```powershell
   cd payment-service
   mvn spring-boot:run
   ```

5. **Order Service**
   ```powershell
   cd order-service
   mvn spring-boot:run
   ```

6. **API Gateway**
   ```powershell
   cd api-gateway
   mvn spring-boot:run
   ```

Wait ~30 seconds and refresh **http://localhost:8761** — you should see `API-GATEWAY`, `PRODUCT-SERVICE`, `USER-SERVICE`, `ORDER-SERVICE`, and `PAYMENT-SERVICE` registered under **Instances currently registered with Eureka**.

---

## Step 3: Run Everything with Docker Compose (Optional)

```powershell
cd online-shopping-microservices
docker compose up --build
```

This automatically starts PostgreSQL 16 (and creates all 4 databases), Eureka, API Gateway, and all 4 microservices.

---

## Step 4: Test with Postman

Import `postman/Online_Shopping_Microservices.postman_collection.json` into Postman.
All requests route through the **API Gateway (`http://localhost:8080`)**, and you can also hit any service directly on its own port (`8081`–`8084`).

### End-to-End Demo Flow
1. `POST http://localhost:8080/api/products` – Create a Laptop (`price: 55000`, `quantity: 10`)
2. `POST http://localhost:8080/api/users` – Register a user (`id: 1`)
3. `POST http://localhost:8080/api/orders` – Place an order for `userId: 1`, `productId: 1`, `quantity: 2`, `paymentMethod: "UPI"`
   - `order-service` calls `user-service` to verify the user
   - `order-service` calls `product-service` to fetch price & verify stock
   - `order-service` calls `payment-service` to simulate payment (`SUCCESS`)
   - `order-service` calls `product-service` to reduce stock from `10` → `8`
   - Order is saved with status `CONFIRMED` and `paymentId`
4. `GET http://localhost:8080/api/products/1` – Verify stock is now `8`
5. `GET http://localhost:8080/api/payments` – Verify generated transaction reference (`TXN-...`)
6. `PUT http://localhost:8080/api/orders/1/status` – Update order status to `SHIPPED`

