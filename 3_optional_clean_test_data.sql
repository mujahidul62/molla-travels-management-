-- =========================================================
-- MOLLA TRAVELS & UMRAH — CLEAR ALL TEST DATA
-- Run this to wipe every customer, branch, employee, QR code,
-- transaction, VAT record, and settings row so the app starts
-- completely fresh — as if it had never been used.
--
-- This does NOT delete your login accounts (auth.users) or
-- the table structure itself — only the data inside them.
-- =========================================================

delete from customers;
delete from transactions;
delete from vat_payments;
delete from qr_codes;
delete from employees;
delete from branches;
delete from company_info;
delete from reminder_settings;

-- =========================================================
-- DONE. All tables are now empty. Your login accounts still
-- exist — log in and the app will look brand new, with no
-- leftover test data. Settings (branches, employees, VAT,
-- reminder template) will re-create themselves automatically
-- the next time you sign up, or you can add them fresh under
-- Settings after logging in.
-- =========================================================
