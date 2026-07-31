# Molla Travels & Umrah — Management App

## Step 1 — Database (Supabase SQL Editor), run in this order

1. `1_COMPLETE_schema.sql` — creates every table/column the app needs.
   Safe to run even if you've run older SQL files before.
2. `2_fix_signup_bug.sql` — REQUIRED. Fixes a bug where only the
   first account could sign up successfully.
3. `3_optional_clean_test_data.sql` — OPTIONAL. Wipes all test data
   so the app looks brand new. Your login accounts are not affected.

## Step 2 — Deploy (GitHub + Vercel/Netlify)

1. Create a repository on https://github.com and upload every file
   in this folder in one go (drag the whole extracted folder in).
2. On https://vercel.com or https://netlify.com, "Import/Deploy from
   Git" and pick that repository.
3. Framework: Vite. Build command: `npm run build`. Output directory:
   `dist` (usually auto-detected).
4. Deploy.

## Run locally (optional)

```
npm install
npm run dev
```

## What's fixed in this version

- Sign Up no longer fails with "Something went wrong"
- Notification bell no longer crashes the app to a blank white screen
- Invoice/Report printing no longer produces multiple duplicate pages
  — prints correctly as A4, one page unless content genuinely needs more
- Every account's data (customers, branches, employees, finance) is
  now completely private and isolated from other accounts
