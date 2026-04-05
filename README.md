# 💸 Personal Finance Companion

<p align="center">
  <i>A Flutter mobile app helping you understand your daily money habits.</i>
</p>

---

## 📖 Overview

**Personal Finance Companion** is a lightweight tracker that focuses on fast data entry, visual clarity, and actionable insights. It doesn't pretend to be a massive banking product; instead, it is a personal tool built for everyday reflection on your spending and saving habits.

### Core Areas:
- 📊 **Dashboard:** Balance, income, expenses, savings progress, and a weekly spend trend.
- 💳 **Transactions:** Add, edit, delete, search, and filtering flows for all money movements.
- 🎯 **Goals:** Manage a monthly savings target and track a "no-spend" streak challenge.
- 💡 **Insights:** Category analysis, weekly comparison, monthly trend, and behavior summaries.

---

## ✨ Key Features

### 1. Home Dashboard
* **At a glance:** Current balance, total income, total expenses, and monthly savings.
* **Visuals:** Animated progress ring for the monthly savings goal and a weekly expense trend chart.
* **Quick Access:** Category spending breakdown and recent transaction previews.

### 2. Transaction Tracking
* **Manage:** Add income or expense entries and easily edit them later.
* **Organize:** Swipe to delete (with confirmation) and use robust search (category, notes, transaction type).
* **Focus:** Filter specifically by income, expense, or category.

### 3. Goals & Challenges
* set a **Monthly savings target** to keep your budget on track.
* Compete with yourself using the **No-spend streak challenge**.
* Monitor goals via clear progress indicators and status messaging.

### 4. Meaningful Insights 
* Quickly identify your **Highest spending category** this month.
* Compare spending trends with a **This week vs last week** toggle.
* View your **Monthly net trend** and overall spending by category.
* Analyze behavior: Check the most frequent transaction types and your average expense.

### 5. Mobile UX Details
* Clean bottom navigation with focused tab destinations.
* Large touch targets and form controls for ease of use.
* Beautiful empty states for transaction and insight views.
* Graceful loading states while local data is restored.
* Snackbars to notify you of save or recovery issues.
* Responsive layouts utilizing `LayoutBuilder`, `Wrap`, and scroll-safe sheets.

---

## 🏗️ Architecture

* **State Management:** Uses `provider` with a single `FinanceStore` (`ChangeNotifier`) to keep the app approachable and easy to extend.
* **Data Handling:** Implements `shared_preferences` for reliable local persistence. On the first launch, the app seeds meaningful demo data so charts and insights are visible immediately.

**Folder Structure:**
```text
lib/
 ├── main.dart
 ├── app.dart
 ├── data/       # Repositories & seed data
 ├── models/     # Data classes (Snapshot, Entries, Goals)
 ├── screens/    # UI Views (Dashboard, Insights, etc.)
 ├── services/   # Business logic & Insight engine
 ├── state/      # Provider store
 ├── theme/      # App color palette & typography
 ├── utils/      # Formatters & helpers
 └── widgets/    # Reusable UI components
test/
```

---

## 📌 Assumptions & Defaults

- **Currency:** Set to USD for the demo experience.
- **Persistence:** Local-only storage.
- **Starter Data:** Intentionally included for immediate feature evaluation. It can be easily overwritten with personal data.
- **Layouts:** Targeted strictly as a mobile-first Flutter app, with responsive behaviors to handle larger phones and tablets cleanly.

---

## 🚀 Getting Started

1. Ensure you have the [Flutter SDK](https://docs.flutter.dev/get-started/install) installed.
2. From the project root folder, run the following commands:

```bash
flutter pub get
flutter run
```

> **Note on Windows Native Builds:** If running on Windows (`flutter run -d windows`), please be sure you have **Developer Mode** enabled in your Windows settings to support symlink creation during the build. Alternatively, you can run the app smoothly in a desktop browser using `flutter run -d chrome`.
