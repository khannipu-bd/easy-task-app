# TaskEase 🚀

[![Flutter CI](https://github.com/khannipu-bd/easy-task-app/actions/workflows/ci.yml/badge.svg)](https://github.com/khannipu-bd/easy-task-app/actions/workflows/ci.yml)

**TaskEase** is a clean, modern, and feature-first Task Management application developed using Flutter. It helps users manage their daily tasks efficiently with interactive categorization, a dynamic dark/light mode UI, localized task searching, and offline persistent storage.

Equipped with **Local Scheduled Notifications**, TaskEase ensures you never miss a deadline again!

---

## ✨ Key Features

*   🧠 **Clean Architecture (Feature-First):** Developed using standard clean architecture guidelines for maximum code scalability and maintainability.
*   ⚡ **Riverpod State Management:** Utilizing Flutter Riverpod for reactive, fast, and secure state handling.
*   ⏰ **Scheduled Notifications:** Automated task reminders using `flutter_local_notifications` that ring even when offline.
*   🔄 **Dual Mode Support:** Dynamic Light and Dark themes controlled seamlessly by the user.
*   🗄️ **Persistent Local Storage:** All tasks are securely cached offline using JSON Serialization and SharedPreferences.
*   🔍 **Advanced Filtering:** Instant task filtering via categories (Work, Personal, Shopping) and a live local search bar.
*   🗺️ **Bottom Navigation Sync:** Seamless switching between *Pending Tasks* and *Completed Task Histories* in a singular clean viewport.

---

## 📁 Project Architecture & File Structure

The project strictly follows a clean decoupled structure:

```text
lib/
│
├── data/
│   ├── datasources/        # Local Database & Notification Core Services
│   └── models/             # Data Models & JSON Converters
│
├── providers/              # Riverpod State Notifiers & Theme Engine
│
├── presentation/
│   ├── screens/            # UI Screen Layouts (Splash, Core Dashboard)
│   └── widgets/            # Scalable Reusable UI Snippets (Custom Task Tile)
│
└── main.dart               # App Gate Entry & Service Initializer