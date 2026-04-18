# Banking API

A simplified REST API banking system built with **Ruby on Rails 8.1 + PostgreSQL**.

---

## Features

| Endpoint | Method | Description |
|---|---|---|
| `/login` | POST | Authenticate with email + PIN |
| `/accounts/balance` | GET | Get current account balance |
| `/accounts/deposit` | POST | Deposit funds into account |

---

## Prerequisites

- Ruby 3.4+
- Rails 8.1+
- PostgreSQL running locally

---

## Setup & Run

```bash
# 1. Clone / enter the project
cd banking_api

# 2. Install gems
bundle install

# 3. Configure database credentials (edit if needed)
#    File: config/database.yml
#    Default: host=localhost, port=5432, username=postgres, password=User@123

# 4. Create database, run migrations, and seed users
rails db:create db:migrate db:seed

# 5. Start the server
rails server
# API available at http://localhost:3000
```

### Running on Older Ruby/Rails Versions & Setup on a New PC

If you want to run this project on a computer that has older software versions (e.g., Ruby 3.2.5 and Rails 7.2.1), or if you are setting up the database for the first time, follow these steps:

#### 1. Setup PostgreSQL (if not installed)
1. Download a PostgreSQL installer (v15 or v16) for Windows.
2. During installation, when asked for the superuser (`postgres`) password, enter exactly: **`User@123`**
   *(If you want to use a different password, you must also update the password in `config/database.yml`).*
3. Leave the port as default (5432).

#### 2. Update Rails Configurations
Because this project was generated with Rails 8.1, you will get "Unknown version 8.1" errors if you try to run it on Rails 7.2. Make these quick changes:

1. **Gemfile**: Open `Gemfile` and change `gem "rails", "~> 8.1.3"` to match your system version (e.g., `gem "rails", "~> 7.2.1"`). Delete the `Gemfile.lock` file so Bundler can rebuild it.
2. **Application Config**: Open `config/application.rb` and change `config.load_defaults 8.1` to `config.load_defaults 7.2`.
3. **Migrations**: 
   - Open the file in `db/migrate/` (e.g., `..._create_users.rb`) and change `ActiveRecord::Migration[8.1]` to `ActiveRecord::Migration[7.2]`.
   - If a `db/schema.rb` file is present in your folder, simply **delete it** so it can cleanly regenerate.

#### 3. Install and Run
Run the standard setup commands:
```bash
bundle install
rails db:create db:migrate db:seed
rails server
```
---

## Seeded Users

| Name  | Email               | PIN  | Starting Balance |
|-------|---------------------|------|-----------------|
| Alice | alice@example.com   | 1234 | $1000.00        |
| Bob   | bob@example.com     | 5678 | $500.00         |

---

## Authentication

Protected endpoints (`/accounts/balance`, `/accounts/deposit`) require an
`Authorization` header with the format:

```
Authorization: Bearer <email>:<pin>
```

Example:
```
Authorization: Bearer alice@example.com:1234
```

This is a simple, stateless credential-per-request scheme appropriate for
this scope (no JWT / sessions needed).

---

## How to Test the APIs

### 1. Login

```bash
curl -X POST http://localhost:3000/login \
  -H "Content-Type: application/json" \
  -d '{"email": "alice@example.com", "pin": "1234"}'
```

**Success (200):**
```json
{
  "message": "Login successful",
  "user": { "id": 1, "name": "Alice", "email": "alice@example.com", "balance": 1000.0 }
}
```

**Failure (401) — wrong credentials:**
```json
{ "error": "Invalid email or PIN" }
```

---

### 2. Get Balance

```bash
curl -X GET http://localhost:3000/accounts/balance \
  -H "Authorization: Bearer alice@example.com:1234"
```

**Success (200):**
```json
{ "user": "Alice", "email": "alice@example.com", "balance": 1000.0 }
```

---

### 3. Deposit

```bash
curl -X POST http://localhost:3000/accounts/deposit \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer alice@example.com:1234" \
  -d '{"amount": 250.00}'
```

**Success (200):**
```json
{ "message": "Deposit successful", "deposited": 250.0, "new_balance": 1250.0 }
```

**Failure (422) — non-positive amount:**
```json
{ "error": "Deposit amount must be a positive number" }
```

---

### Testing with Postman

If you prefer testing with Postman instead of `curl`, here is how you can configure each request:

#### 1. Login (POST)
- **URL**: `http://localhost:3000/login`
- **Headers**:
  - `Content-Type`: `application/json`
- **Body** (raw -> JSON):
  ```json
  {
    "email": "alice@example.com",
    "pin": "1234"
  }
  ```

#### 2. Get Balance (GET)
- **URL**: `http://localhost:3000/accounts/balance`
- **Headers**:
  - `Authorization`: `Bearer alice@example.com:1234`
- **Body**: none

#### 3. Deposit (POST)
- **URL**: `http://localhost:3000/accounts/deposit`
- **Headers**:
  - `Authorization`: `Bearer alice@example.com:1234`
  - `Content-Type`: `application/json`
- **Body** (raw -> JSON):
  ```json
  {
    "amount": 250.00
  }
  ```

---

## Error Handling

| Scenario | HTTP Status | Error Message |
|---|---|---|
| Invalid email or PIN | 401 | `"Invalid email or PIN"` |
| Missing Authorization header | 401 | `"Authorization header missing or malformed..."` |
| Depositing zero or negative | 422 | `"Deposit amount must be a positive number"` |
| DB / unexpected error | 500 | `"An unexpected error occurred: ..."` |

---

## Assumptions

1. **No session tokens** — credentials are sent with every protected request via the `Authorization` header. This keeps it simple and stateless without requiring token storage.
2. **PINs are stored hashed** using `bcrypt` via Rails `has_secure_password`.
3. **Balance is never negative** — enforced at the model level.
4. **Deposit uses a DB-level row lock** (`lock!`) to prevent race conditions.
5. **Seeds are idempotent** — running `db:seed` multiple times won't create duplicate users.
