# Online Clothing Store Database System

Database Systems 2745 final project — a 3-tier web application built with HTML, CSS, JavaScript, Node.js, Express, and MySQL.

## Deploy Online

See [DEPLOY.md](DEPLOY.md) to host the whole site (frontend + Node API + MySQL) on Railway.

## How to Run Locally

1. Install dependencies:

```bash
npm install
```

2. Import the database:

```bash
mysql -u root -p < sql/database.sql
```

If your MySQL root user has no password:

```bash
mysql -u root < sql/database.sql
```

3. Start the backend server:

```bash
node server.js
```

4. Open the frontend pages in your browser:

- `frontend/index.html` — landing page / project overview
- `frontend/products.html` — browse and filter products
- `frontend/register.html` — customer registration
- `frontend/login.html` — customer login
- `frontend/order.html` — place an order
- `frontend/orders.html` — view order history for a customer
- `frontend/admin.html` — admin dashboard (add/update/delete products, update order status)

## API Endpoints

| Endpoint | Method | Description |
|---|---|---|
| `/categories` | GET | List all categories |
| `/products` | GET | List products (filter by `categoryId`, `keyword`, `minPrice`, `maxPrice`) |
| `/products/:id` | GET | Product detail |
| `/users` | POST | Register a customer |
| `/users/login` | POST | Customer login |
| `/orders` | POST | Place an order (writes OrderTable, Order_Item, Payment, Shipment; decrements stock) |
| `/orders/customer/:id` | GET | Order history for a customer |
| `/admin/products` | POST | Add product |
| `/admin/products/:id` | PUT | Update product stock |
| `/admin/products/:id` | DELETE | Delete product |
| `/admin/orders` | GET | List all orders |
| `/admin/orders/:id` | PUT | Update order status |

## Mapping to Stage-4 Functional Requirements

| Function | Page | API |
|---|---|---|
| 1. Register & Login | register.html, login.html | POST /users, POST /users/login |
| 2. View Product List | products.html (with filters) | GET /products |
| 3. View Product Details | products.html (View button) | GET /products/:id |
| 4. Place Order | order.html | POST /orders |
| 5. View Order History | orders.html | GET /orders/customer/:id |
| 6. Admin Manage Products | admin.html | POST/PUT/DELETE /admin/products |
| 7. Admin View Orders | admin.html | GET /admin/orders, PUT /admin/orders/:id |

## Notes

- Database name: `clothing_store`
- Connection settings: `db.js` (update `password` if your MySQL root user is not blank)
- Order creation is wrapped in a transaction and uses `SELECT ... FOR UPDATE` to prevent overselling
- Parameterized queries are used throughout to prevent SQL injection
