# shop-scanner-api

Rails 8 backend for the Shop Scanner demo store (fictional supermarket, not a real business).
Front end: https://github.com/strivinglearner/shop-scanner-app

- Public JSON API, read-only: `GET /api/products?q=&cat=`, `GET /api/products/:id`, `GET /api/barcodes/:code`
- `/admin/products`: dashboard to create, edit and delete products and barcodes. HTTP Basic auth, password from the `ADMIN_PASSWORD` env var (min 8 chars). Nothing is editable without it.
- Postgres in production (`DATABASE_URL`), SQLite in development. `db/seeds.rb` seeds an empty database.

Env vars: `DATABASE_URL`, `SECRET_KEY_BASE`, `ADMIN_PASSWORD`, optional `ADMIN_USER` (default `admin`), `CORS_ORIGINS` (comma-separated).
