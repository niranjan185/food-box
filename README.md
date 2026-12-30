# Food Box

A food ordering application with customer, restaurant, delivery and administrator dashboards. PHP endpoints handle menu lookup, carts, orders and reviews. MySQL stores the application data.

## Local setup

1. Install PHP with MySQLi and use an isolated MySQL development instance.
2. Review [database.sql](database/database.sql) before importing it. It creates the `foodbox` database and includes schema changes and seed data. [foodbox.sql](database/foodbox.sql) overlaps with that schema. Avoid applying both scripts blindly.
3. Configure [the database connection](backend/db_connect.php) locally with a dedicated development account. Keep credentials out of commits.
4. Run `php -S 127.0.0.1:8000` at the repository root and open [the welcome page](http://127.0.0.1:8000/frontend/welcome/welcome_page.html).

## Trace an order

Start with the [frontend](frontend) and follow the customer requests into [the customer API](backend/api/customer). Inspect the menu, cart and order handlers alongside the corresponding SQL tables. The [admin API](backend/api/admin) provides counts, order reports and status updates.

Keep the development server local because the repository root also contains database scripts.
