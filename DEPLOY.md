# Deploying to Railway (recommended)

Railway hosts both your Node app and a MySQL database in one project. Total time: ~10 minutes.

## 1. Push the project to GitHub
1. Create a new empty GitHub repo (e.g. `clothing-store`).
2. From this folder:
   ```bash
   git init
   git add .
   git commit -m "Initial commit"
   git branch -M main
   git remote add origin https://github.com/<your-username>/clothing-store.git
   git push -u origin main
   ```

## 2. Create a Railway project
1. Go to https://railway.app and sign in with GitHub.
2. **New Project &rarr; Deploy from GitHub repo** &rarr; pick your repo.
3. Railway detects Node.js and starts building. (It will fail to start until the DB is connected — that's expected.)

## 3. Add a MySQL database
1. In the project canvas, click **+ New &rarr; Database &rarr; MySQL**.
2. Wait ~30 seconds for it to provision.

## 4. Wire the database to your app
1. Click your **app service** (not the MySQL one) &rarr; **Variables** tab.
2. Click **+ New Variable &rarr; Add Reference** and add these, picking the MySQL service's matching value:

   | Variable     | Reference            |
   |--------------|----------------------|
   | `DB_HOST`    | MySQL &rarr; `MYSQLHOST`    |
   | `DB_PORT`    | MySQL &rarr; `MYSQLPORT`    |
   | `DB_USER`    | MySQL &rarr; `MYSQLUSER`    |
   | `DB_PASSWORD`| MySQL &rarr; `MYSQLPASSWORD`|
   | `DB_NAME`    | MySQL &rarr; `MYSQLDATABASE`|

3. The app will redeploy automatically.

## 5. Load the schema and seed data
1. Click the **MySQL** service &rarr; **Data** tab (or **Connect &rarr; Query**).
2. Paste the entire contents of `sql/database.sql` and run it.
   - Note: Railway's managed DB doesn't let you `DROP DATABASE` — delete the first three lines (`DROP DATABASE...`, `CREATE DATABASE...`, `USE...`) before pasting. The database already exists.

## 6. Open your site
1. Back on the app service, go to **Settings &rarr; Networking &rarr; Generate Domain**.
2. You get a public URL like `https://clothing-store-production.up.railway.app`.
3. Visit it — `index.html` loads automatically.

That URL is now your shareable demo.

---

# Alternative: Render (app) + TiDB Cloud (free MySQL)

If you want a fully free option:

1. **TiDB Cloud** (https://tidbcloud.com): create a Serverless cluster &rarr; copy the host/user/password.
2. **Render** (https://render.com): New Web Service &rarr; connect GitHub repo &rarr; Build: `npm install`, Start: `node server.js`.
3. In Render, add the same `DB_HOST` / `DB_PORT` / `DB_USER` / `DB_PASSWORD` / `DB_NAME` env vars from TiDB, plus `DB_SSL=true`.
4. Use TiDB's SQL editor to run `sql/database.sql` (also remove the `DROP/CREATE/USE` lines).

---

# Local-only quick test

```bash
npm install
mysql -u root < sql/database.sql
node server.js
# open http://localhost:3000
```
