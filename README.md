# Cafeteria Order System (CSC584 Group Project)

Shared **Apache NetBeans 25 Maven Jakarta EE 11 Web Application** (`GlassFish 8`, `JDK 17+`, `MySQL 8 / XAMPP`, `mysql-connector-j` included in `pom.xml`).

Repository: `https://github.com/thzei/Cafeteria-Order-System.git`

---

## Team Branches, Folders & Merge Phases

7 teams (3–4 members per team). Each team shares **one persistent branch**.

| Team Lead | Branch | Java Package | JSP Folder | Extends / Needs | Merge Phase |
| :--- | :--- | :--- | :--- | :--- | :--- |
| Edler \* | `edler` | `com.cafeteria.auth` | `webapp/auth/` | None (Foundation) | Phase 1 |
| Haikal | `haikal` | `com.cafeteria.vendor` | `webapp/vendor/` | Catalog: None; Inv: Order | Phase 1 (Catalog) & Phase 3 (Inventory) |
| Awliya | `awliya` | `com.cafeteria.order` | `webapp/order/` | User, Vendor, MenuItem | Phase 1 (Tables) & Phase 2 (Cart/Order) |
| Hasya | `hasya` | `com.cafeteria.payment` | `webapp/payment/` | Order, User | Phase 2 |
| Afif \* | `afif` | `com.cafeteria.analytics` | `webapp/analytics/` | Order, MenuItem, User | Phase 3 |
| Mirzan | `mirzan` | `com.cafeteria.venue` | `webapp/venue/` | MenuItem, DiningTable | Phase 3 |
| Azfar | `azfar` | `com.cafeteria.engagement` | `webapp/engagement/` | Order, User | Phase 3 |

Shared folders: `com.cafeteria.model` (shared entities) and `com.cafeteria.util` (shared utilities).

---

## First-Time Setup in NetBeans 25 (Every Student — Do Once)

1. **Accept the GitHub Collaborator invite** (check your email or visit the repo page).
2. **Create a GitHub Personal Access Token (Classic):**
   - Go to https://github.com/settings/tokens → **Generate new token (classic)**.
   - Check **`repo`** → **Generate token** → copy the `ghp_...` token.
   - Use this token as your **Password** in NetBeans (not your GitHub account password).
3. **Clone the repo in NetBeans 25:**
   - **Team → Git → Clone...**
   - **Repository URL:** `https://github.com/thzei/Cafeteria-Order-System.git`
   - **User:** your GitHub username · **Password:** your `ghp_...` token · check **Save Password** → **Next**.
   - Select your **team branch** (`edler`, `haikal`, `awliya`, `hasya`, `afif`, `mirzan`, or `azfar`) and **`develop`** → set **Checkout Branch** to your **team branch** → **Finish** → **Open Project**.
4. **Verify you are on your team's branch** (lowercase name from the table above):
   - Confirm NetBeans shows **`[<team-branch>]`** next to `CafeteriaOrderSystem`. If not, click **Git → Branch/Tag → Switch to Branch...** → pick `<team-branch>`.
   - **Never code directly on `main` or `develop`.**
5. Press **Run (`F6`)** to confirm GlassFish 8 deploys `/CafeteriaOrderSystem/`.

---

## How We Work (2-Tier Rules)

### Team Members (3–4 per team)
- **Code only inside your team's Java package & JSP folder.** Split files by layer (Model/DAO, Servlets, JSPs) so teammates don't edit the same file.
- **Use `@WebServlet("/module/action")` annotations** — do **not** edit `WEB-INF/web.xml`.
- **Daily sync:** Always click **Git → Remote → Pull...** before coding/pushing; to upload your work, click **Git → Commit...** then **Git → Remote → Push...** (select only your team branch).
- Never commit `target/` or personal DB passwords.

### Team Leaders (7 Leads)
- When your phase milestone compiles and runs cleanly, push and open a Pull Request on GitHub:
  **`base: develop` ← `compare: <team-branch>`** (do **not** delete the branch after merging).
- After another team merges into `develop`, sync your team branch in NetBeans:
  1. Commit local changes first.
  2. **Git → Remote → Fetch...** → check `develop` → **Finish**.
  3. **Git → Branch/Tag → Merge Revision...** → **Select → Branches → Remote → `origin/develop`** → **Merge**.
  4. Resolve any conflicts (if a file turns red: right-click → **Git → Resolve Conflicts...** → **Commit**).
  5. **Push** your team branch so your teammates simply click **Pull**.

### Main Repo Lead (Repo Owner)
- Reviews and merges the 7 team PRs into `develop` in order (**Phase 1 → Phase 2 → Phase 3**).
- Merges **`develop` → `main`** after Phase 4 end-to-end QA.

---

## Database Guide (MySQL 8 / XAMPP)

- **One shared database:** All 7 teams use **`cafeteria_db`** (do **not** create separate databases).
- **One shared connection class:** All teams reuse **`com.cafeteria.util.DBConnection`** (`DBConnection.getConnection()`) — do **not** create another `DBConnection.java` inside your package.
- **Local password setup (XAMPP vs MySQL 8):**
  Default password in `DBConnection.java` is `123456`. If your laptop uses a different password (e.g., empty password on XAMPP), create `src/main/resources/db.properties` (gitignored so it won't affect teammates):
  ```properties
  db.url=jdbc:mysql://localhost:3306/cafeteria_db?sslMode=DISABLED&allowPublicKeyRetrieval=true&useUnicode=true&characterEncoding=UTF-8&serverTimezone=Asia/Kuala_Lumpur
  db.user=root
  db.password=
  ```

### How Your Team Sends Your Database to GitHub
1. **Export only your team's tables** from `cafeteria_db`:
   - **phpMyAdmin (XAMPP):** Open `cafeteria_db` → **Export** → **Custom** → select only your team's tables → Format: `SQL` → check **Add `CREATE TABLE IF NOT EXISTS`** → **Export**.
   - **MySQL Workbench:** **Server → Data Export** → select `cafeteria_db` → check only your team's tables → **Export to Self-Contained File**.
2. **Save the `.sql` file inside `database/`** using your team's filename (so teams don't overwrite each other):
   - `database/auth_users.sql` (Edler) · `database/haikal_vendor.sql` · `database/awliya_order.sql` · `database/hasya_payment.sql` · `database/afif_analytics.sql` · `database/mirzan_venue.sql` · `database/azfar_engagement.sql`
3. Make sure the top of your `.sql` file includes:
   ```sql
   CREATE DATABASE IF NOT EXISTS cafeteria_db;
   USE cafeteria_db;
   ```
4. **Commit & Push** the `.sql` file in NetBeans along with your PR to `develop`.

### How Other Teams Import Updates
After pulling `develop`, import the `.sql` files in `database/` via **phpMyAdmin → Import** or **MySQL Workbench → Run SQL Script** in phase order (**Phase 1 first** such as `auth_users.sql`, then Phase 2, then Phase 3).

---

## Shared UI Templates (Customer vs. Vendor)

So all 7 teams look like one system on both **phones** and **laptops**, reuse the matching layout shell for your module:

### 1. Customer Pages — Phone-First (`edler`, `awliya`, `hasya`, `mirzan`, `azfar`)
- Include `../includes/header.jsp` and `../includes/footer.jsp` (loads `assets/css/style.css`).
- Gives you the light editorial top bar on desktop, a slim 1-row header + fixed bottom tab bar (`Home`, `Order`, `Tables`, `Pay`) on phones, warm food-service colors, `44px` tap targets, and `16px` mobile inputs automatically.
- Reusable CSS classes: `.card` / `.panel`, `.hero`, `.grid`, `.btn`, `.btn-secondary`, `.btn-danger`, `.status-dot` (`.dot-ok`, `.dot-warn`, `.dot-err`), `.notice` (`.notice-ok`, `.notice-err`), `.field`, `.input`, `.select`, and `.data-table` (add `data-table-stack` + `data-label="..."` on `<td>` for stacked phone rows).
- `includes/header.jsp` already exposes `String ctx = request.getContextPath();` — reuse `ctx` and keep your own HTML-escaping helper (`esc(...)`) inside your JSP if needed.

### 2. Vendor & Operator Pages — Laptop + Phone (`haikal`, `afif`)
- Use the dedicated dark charcoal Vendor Portal shell (`../vendor/_vendor_header.jspf` and `../vendor/_vendor_footer.jspf`, loading `vendor/vendor.css`) with a horizontally scrollable single-row nav strip on phones.
- Set `String pageTitle = "...";` and `String activeTab = "...";` before including `_vendor_header.jspf`.
- On tables, add `class="vp-table vp-table-stack"`, `scope="col"` on `<th>`, and `data-label="..."` on `<td>` (plus `vp-cell-primary` / `vp-cell-actions` for the title and button cells) so wide desktop tables automatically collapse into thumb-friendly stacked blocks on phones.

### Quick UI Checklist Before Opening a PR
- Test your pages on both **laptop width (`1280×800`)** and **phone width (`390×844`)** — no sideways page scrolling.
- Escape user/database output (`esc(...)`) before printing inside JSPs.
- Do not put `Phase 1/2/3`, branch names, or package/SQL filenames inside user-facing page text.
