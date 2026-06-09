# SaaSify — Premium SaaS Subscription & Billing Platform

SaaSify is a production-ready, multi-tenant SaaS Subscription Management Platform designed with a high-fidelity, premium UI/UX inspired by Stripe, Vercel, and Linear. Built on **Next.js 15 (App Router)**, **TypeScript**, **Tailwind CSS**, and **Prisma ORM**, it provides comprehensive subscription lifecycle management, feature limit validations, secure API key scoping, and system-wide audit logging.

---

## Key Features

1. **Multi-Tenant Workspaces**: Dynamic organization switcher dropdown, workspace creation dialogs, and specific role memberships (Owner, Admin, Member).
2. **Dual-Mode Stripe Engine**:
   - **Stripe SDK Mode**: Connects live checkout sessions and billing portal parameters when your Stripe API keys are supplied in `.env`.
   - **Billing Simulator Mode**: Swaps automatically when Stripe variables are empty. Simulates Checkout forms (styled like Stripe Checkout), processes paid invoices, handles cycle changes, and manages cancellation periods locally in the database.
3. **Usage Tracker & Limit Enforcer**: Logs features consumption (e.g. API requests) in the database and automatically blocks actions when usage exceeds subscription seat/quota limits.
4. **Developer API Credentials**: Generates secure API keys (cryptographically random hex strings with `sk_live_` prefixes), hashes keys with bcrypt before storing them in the database, and renders the key in plain text **exactly once** upon creation.
5. **MRR & Churn Analytics**: Custom interactive Area, Bar, and Pie Charts (powered by Recharts) showing revenue expansion, workspace growth, and system usage ratios.
6. **Self-Healing Signups**: Creating an account auto-provisions a default workspace, sets an active Free subscription, and generates introductory system notifications, avoiding any empty-state bottlenecks.
7. **Production Security**: Sliding-window API rate limiting, robust multi-stage Docker deployment setups, global error boundary dialogs, and CSS variables for smooth light/dark theme transitions.

---

## Technical Stack

- **Frontend**: Next.js 15 (App Router), React 19, Tailwind CSS, Radix UI Primitives, Framer Motion, Recharts
- **Database**: PostgreSQL with Prisma ORM (Client v6)
- **Authentication**: NextAuth.js (Auth.js) with database session adapter
- **Payments**: Stripe API SDK & custom Checkout/Portal simulator
- **Notifications & Alerts**: React Hot Toast
- **Containerization**: Docker (multi-stage Standalone build node environment)

---

## Installation & Setup

### 1. Configure Environment Variables
Create a `.env` file in the root workspace (or edit the pre-provisioned one):

```env
# Database connection string (PostgreSQL instance)
DATABASE_URL="postgresql://postgres:postgrespassword@localhost:5432/saas_platform_db?schema=public"

# NextAuth Configuration
NEXTAUTH_URL="http://localhost:3000"
NEXTAUTH_SECRET="supersecret-nextauth-secret-key-1234567890-change-in-production"

# Application URL
NEXT_PUBLIC_APP_URL="http://localhost:3000"

# Google OAuth (Optional - required for real Google OAuth logins)
GOOGLE_CLIENT_ID=""
GOOGLE_CLIENT_SECRET=""

# Stripe Credentials (Optional - if blank, platform runs in simulation mode)
STRIPE_SECRET_KEY=""
STRIPE_WEBHOOK_SECRET=""
NEXT_PUBLIC_STRIPE_PUBLISHABLE_KEY=""
```

### 2. Initialize Database & Seed Data
Ensure you have a PostgreSQL server running (or configure a hosted Supabase/Neon connection string in `DATABASE_URL`), then push the database schemas and run the seeder:

```bash
# Push schemas to your database
npx prisma db push

# Populate subscription plans, mock metrics logs, and test credentials
npx prisma db seed
```

### 3. Run Development Server
Boot up the development runner:

```bash
npm run dev
```
Open [http://localhost:3000](http://localhost:3000) in your browser.

---

## Evaluating the Platform (Quick login)

To bypass the registration screens and evaluate with historical seed charts instantly, sign in using one of the pre-seeded accounts:

| Role | Username | Password |
| :--- | :--- | :--- |
| **System Administrator** | `admin@saas.com` | `password123` |
| **Workspace Manager** | `manager@saas.com` | `password123` |
| **Regular User** | `user@saas.com` | `password123` |

Log in as the **System Administrator** to access the restricted global **Admin Panel** link in the sidebar where you can execute manual workspace plan overrides.

---

## Billing Simulation Workflow

1. Navigate to the **Billing & Plans** tab.
2. Under "Available Upgrade Tiers", choose a plan (Pro or Enterprise) and cycle (Monthly or Yearly), then click **Subscribe Plan**.
3. You will be redirected to the **Simulated Checkout Screen** (mimicking Stripe Checkout). Enter mock details and click **Pay**.
4. Upon confirmation, the backend initializes subscription statuses, generates a paid invoice receipt, and returns you back.
5. In the billing tab, click **Update billing / Cycle** to open the **Simulated Customer Portal** (mimicking Stripe Billing Portal). Here, you can change cycle periods or cancel your auto-renewal terms.
6. Click **View Invoice** on any invoice history row. Press **Print / Export PDF** inside the modal overlay to save or print clean invoice sheets.

---

## Deployment with Docker

Build and package the Next.js standalone runner:

```bash
# Build production image
docker build -t saas-platform .

# Run container in background mapping port 3000
docker run -d -p 3000:3000 --env-file .env saas-platform
```
