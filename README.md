# PocketTrack

A modern, offline-first personal finance management Android application built with Flutter, designed for tracking personal income, daily expenses, pocket money, investments, savings, borrowed/lent money, wallets, recurring expenses, and financial analytics in INR (₹).

## Technology Stack

| Component | Technology |
|---|---|
| Mobile Application | Flutter (Dart) |
| Local Database | SQLite via Drift |
| Initial Cloud Backend | Firebase (Auth, Cloud Firestore, Storage) *(abstracted for future self-hosted migration)* |
| Receipt OCR | Google ML Kit |
| Charts & Analytics | FL Chart |
| Exports | `pdf`, `csv`, `excel` |
| Notifications | `flutter_local_notifications` |
| Security | `local_auth`, `flutter_secure_storage` |

## Features Planned

1. **Dashboard**: Monthly income, expenses, investments, remaining cash, recent transactions, and quick actions.
2. **Income**: Pocket money, scholarships, internships, and other income sources.
3. **Expenses**: Categorized daily expense tracking with add, edit, delete, and view support.
4. **Investments**: Simple 4-field investment tracking (name, type, amount, date).
5. **Wallets & Payment Methods**: Cash, Bank, UPI, cards, and internal transfers without double-counting.
6. **Recurring Expenses**: Daily, weekly, monthly, and yearly schedules with reminders.
7. **Savings**: Goal-based savings tracking with target amounts and dates.
8. **Borrowed & Lent Money**: Liability and receivable tracking with partial repayment history.
9. **Bill Scanner**: Camera/gallery receipt OCR with manual review and attachment.
10. **Analytics**: Monthly overview, category donut chart, daily expense chart, and trends.
11. **Reports & Export**: PDF, CSV, Excel, JSON backup, local and cloud restore.
12. **Settings & Security**: Light/Dark theme, PIN & biometric lock, Google Sign-In, cloud sync.

## Development Status

- **Completed**:
  - Phase 1 — Environment setup, `pockettrack` Flutter project initialization, feature-based folder structure, `PocketTrack` application identity, Light/Dark Material 3 themes, main navigation shell, and empty module destination screens.
  - Phase 2 — Dashboard UI (monthly available balance, income/expense/investment summaries, quick actions, monthly spending overview, and recent sample transactions).
  - Phase 3 — Local Database Foundation (Drift SQLite setup, `Categories`, `Accounts`, and `Transactions` tables storing integer paise, versioned migration strategy, CRUD repository interfaces/implementations, and database tests).
  - Phase 4 — Income Management (Drift v2 `sender` column migration, default income sources & accounts seeder, account balance computation, add/view/edit/delete income, source & date filtering, monthly total, and CRUD/UI tests).
  - Phase 5 — Expense Management (9 default expense categories, add/view/edit/delete expenses with Drift persistence, category & date filtering, monthly expense total, account balance updates, and CRUD/UI tests).
  - Phase 6 — Wallet Management (add/view/edit/archive Cash, Bank, UPI, and Other accounts, opening & computed balances, combined available balance, inter-account transfers without double-counting, account-wise history, and tests).
  - Phase 7 — Investment Management (4-field investment tracking: name, type, amount invested, date; Mutual Funds, Stocks, Gold, Silver, Fixed Deposits, Other; account balance deduction without counting as expenses; type & date filtering; and tests).
  - Phase 8 — Savings Management (Drift v3 `SavingsGoals` & `SavingsContributions` migration, goal CRUD, contribution tracking & history, saved/remaining/progress % calculations, completed goals section, and tests).
- **Next**: Phase 9 (awaiting approval).

## Setup Instructions

1. Ensure **Flutter SDK**, **Dart SDK**, **Java JDK 17+**, and **Android SDK** are installed and verified via `flutter doctor`.
2. Clone this repository:
   ```bash
   git clone https://github.com/barathbbk06/PocketTrack.git
   cd PocketTrack
   ```
3. Once Phase 1 is initialized, install dependencies and run:
   ```bash
   flutter pub get
   flutter run
   ```
