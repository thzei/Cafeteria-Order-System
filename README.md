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
