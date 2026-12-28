# Cafeteria Order System (CSC584 Group Project)

Starter **Apache NetBeans 25 Maven Jakarta EE 11 Web Application** container (`gfv800ee11` / GlassFish 8, Java 17 target, `mysql-connector-j` included in `pom.xml`).

## Prerequisites
- **JDK 17+**
- **Apache NetBeans 25** (bundled Maven downloads dependencies automatically)
- **Eclipse GlassFish 8.0**

## Setup for Every Teammate
1. **Clone & create your branch from `develop`:**
   ```bash
   git clone <YOUR_GITHUB_REPO_URL>
   cd "Cafeteria Order System"
   git checkout develop
   git checkout -b <your-branch-name>
   git push -u origin <your-branch-name>
   ```
2. **Open in NetBeans 25:** **File → Open Project** → select this folder.
3. **Run (`F6`)** to verify GlassFish 8 deploys `/CafeteriaOrderSystem/`.

## Team Module Ownership & Merge Order

| Member | Branch | Java Package | JSP Folder | Merge Phase |
| :--- | :--- | :--- | :--- | :--- |
| Edler Miroslav Edward * | `edler` | `com.cafeteria.auth` | `webapp/auth/` | Phase 1 |
| Awang Haikal bin Hasmadi | `haikal` | `com.cafeteria.vendor` | `webapp/vendor/` | Phase 1 (Catalog) + Phase 3 (Inventory) |
| Awliya Quwaidir bin Alias | `awliya` | `com.cafeteria.order` | `webapp/order/` | Phase 1 (Tables) + Phase 2 (Cart/Order) |
| Hasya Damia Husna binti Mazrul | `hasya` | `com.cafeteria.payment` | `webapp/payment/` | Phase 2 |
| Afif Firdaus bin Tamizi * | `afif` | `com.cafeteria.analytics` | `webapp/analytics/` | Phase 3 |
| Mirzan bin Bolhasan | `mirzan` | `com.cafeteria.venue` | `webapp/venue/` | Phase 3 |
| Muhamad Azfar Aniq bin Saffery | `azfar` | `com.cafeteria.engagement` | `webapp/engagement/` | Phase 3 |

Shared packages: `com.cafeteria.model` (shared entities) and `com.cafeteria.util` (shared helpers).

## Team GitHub Rules
- **1 persistent branch per member** branched off `develop`. Do **not** delete your branch after merging a PR.
- **Use `@WebServlet("/module/action")` annotations** instead of editing `WEB-INF/web.xml` to avoid merge conflicts.
- **Stay inside your own Java package and JSP folder.**
- **Syncing before Phase 2/3 PRs:** run `git fetch origin` then `git merge origin/develop`.
