# TECHZONE

A full-stack electronics shop built as a university project: a React website, an Express REST API and an SQLite database. It covers browsing, search, accounts, cart, wishlist, simulated checkout, order history and an admin dashboard.

## Start with one click (Windows 10 or 11)

1. Install Node.js (the LTS version, 22.13 or newer) from https://nodejs.org.
2. Right-click the ZIP and choose **Extract All**.
3. Open the `TECHZONE` folder and double-click `START.bat`.

The first start installs the dependencies, so it needs the internet. It then creates the database, starts the backend and the website, and opens http://localhost:5173 in your browser. Keep the black window open while you use the site. Press Ctrl+C or close it to stop.

If Windows shows "Windows protected your PC", choose **More info > Run anyway**. It appears because the file was downloaded.

## Start from VS Code instead

Open the `TECHZONE` folder in VS Code, choose **Terminal > New Terminal**, and run:

```powershell
npm.cmd install
npm.cmd install --prefix server
npm.cmd run dev
```

Then open http://localhost:5173. `npm.cmd` is used because PowerShell may block plain `npm`.

## Demo accounts

| Role | Email | Password |
| --- | --- | --- |
| Admin | `admin@techzone.example` | `Admin-demo1` |
| Customer | `customer@techzone.example` | `Customer-demo1` |

The **Admin** and **Customer** buttons on the sign-in page fill these in. Checkout has buttons that fill in demo payment details.

## Checkout and payment

Cart, checkout, confirmation: the steps are shown at the top of each page. Every payment is simulated.

| Method | What to use | Result |
| --- | --- | --- |
| Cash on Delivery | Nothing to enter | Order placed, due on delivery |
| Mobile Money (demo) | `0550 000 001` | Approved |
| Mobile Money (demo) | `0550 000 002` | Declined, the cart is kept |
| Card Payment (simulation) | `4242 4242 4242 4242`, any future date, any 3 digits | Approved |
| Card Payment (simulation) | `4000 0000 0000 0002` | Declined, the cart is kept |

The order gets a unique number and is saved in the `orders` and `order_items` tables. The customer sees it under **Order history**, the admin under **Admin > Orders**.

## Demonstration walk-through

1. Search for a product, filter by category and add something to the cart while signed out.
2. Go to checkout and sign in as the customer. The cart comes along.
3. Choose Mobile Money. Pay with the declined number, then with the approved one. See the confirmation page and open **Order history**.
4. Sign out, then sign in as the admin. The sale is in the statistics.
5. Choose **Manage stock**, type a new number for a sold-out product and save it. Mark the order as shipped. Add a category and a product with a photo, then find it in the shop.
6. Close the START window and start it again. Everything is still there.
7. Show the API: open http://localhost:4000/api/products?q=sony in the browser.

## How it fits together

```
Browser  ->  React website (port 5173)  ->  /api  ->  Express API (port 4000)  ->  SQLite file
```

| Path | Purpose |
| --- | --- |
| `START.bat` | Checks Node.js, installs, starts everything, opens the browser |
| `scripts/start.mjs` | Starts the API and the website together and finds free ports |
| `src/` | Website: `pages/`, `components/`, `context/` (account, cart, categories), `utils/` (API client, hooks) |
| `shared/rules.js` | Validation rules and constants used by both the website and the API |
| `server/app.js` | The Express application; `routes/` has one file for each part of the API |
| `server/db/schema.sql` | Database tables |
| `server/db/sample-products.js` | 37 sample products and 8 categories |
| `server/middleware/auth.js` | Sessions and access control |
| `server/test/` | Automated API tests |
| `docs/API.md` | API documentation |
| `.env.example` | Optional settings |

## Database

SQLite is built into Node.js, so there is nothing to install. The file `server/storage/techzone.db` is created with sample data on the first start.

Tables: `users`, `sessions`, `categories`, `products`, `orders`, `order_items`, `wishlist_items`, `cart_items`, `messages`, `subscribers`.

| Command | What it does |
| --- | --- |
| `npm.cmd test` | Runs the API tests against a temporary database |
| `npm.cmd run db:reset` | Deletes all accounts and orders and loads the sample data again (stop the site first) |
| `npm.cmd run build`, then `npm.cmd start` | Builds the website and serves it together with the API on http://localhost:4000 |

## Security

- Passwords are stored as salted scrypt hashes, never as text.
- Sessions use a random token in an HttpOnly, SameSite cookie. The database stores only its hash.
- The API checks permissions, input, prices and stock itself, whatever the browser sends.
- SQL values are always bound, never joined into the query.
- Repeated wrong passwords pause sign-in for five minutes. Changing a password signs out every other device.
- The `server` folder, which holds the database, cannot be opened through the website.
- Other websites cannot show the shop inside a hidden frame.

## Demo limits

- Payment is simulated. Only the demo card and Mobile Money numbers work, and only the last four digits are saved.
- The API accepts connections from this computer only. Putting it online would also need https, `SECURE_COOKIES=true` and new admin passwords.
- There is no email sending, so there is no password reset or email confirmation.
- Prices, ratings, stock and contact details are sample data. Specifications are approximate.
- Sample photos load from Unsplash and DummyJSON, so an internet connection is needed. A placeholder appears when a photo cannot load.
- Product names and brands belong to their owners. This project is not affiliated with them.
