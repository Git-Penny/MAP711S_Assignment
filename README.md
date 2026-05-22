# Valentine's Garage -- Truck Management App

A mobile application built for Valentine's Garage to manage truck check-ins, mechanic task collaboration , and owner reporting.

---

## Table of Contents 

- [About](#about)
- [Features](#features)
- [Architecture](#architecture)
- [Tech Stack](#tech-stack)
- [Getting Started](#getting-started)
- [Prerequisites](#prerequisites)
- [Project Structure](#project-structure)
- [Team](#team)

---

## About

Valentine's Garage needed a digital solution to manage truck repairs more efficiently. This app allows staff to check in vehicles, track their condition and odometer reading, collaboratively manage repair tasks, and give the owner full visibility into what each mechanic worked on.

---

## Features

- **Truck Check-In** — Capture vehicle condition and kilometers driven at drop-off
- **Mechanic Collaboration** — Real-time shared task checklists per vehicle, preventing missed or duplicated work
- **Task Notes** — Mechanics can add notes to individual tasks for each vehicle
- **Owner Dashboard** — Valentine can view reports on vehicle check-in history and per-mechanic activity
- **Role-Based Access** — Separate views for mechanics and the owner; login routes each user to the correct screen
- **Logout** — Owner can securely log out from the dashboard

---

## Architecture

This app followa a layered Model-View-ViewModel(MVVM) atchitecture:

```
UI Layer          →  Fragments / XML Layouts
Domain Layer      →  Repositories / ViewModels
Data Layer        →  Firebase Firestore / Data Models
```

---

## Tech Stack

| Component        | Technology                     |
|------------------|-------------------------------|
| Language         | Kotlin                        |
| Platform         | Android (Min SDK 26)          |
| IDE              | Android Studio                |
| Database         | Firebase Firestore            |
| Auth             | Firebase Authentication       |
| Architecture     | MVVM                          |
| Navigation       | Android Navigation Component  |

---

## Getting Started


---

### Prerequisites

- Android Studio (latest stable version)
- Android device or emulator running API 26+
- A Firebase project (see [Firebase Setup](#firebase-setup))

### Clone the Repository

```bash
git clone https://github.com/Git-Penny/MAP711S_Assignment.git
cd MAP711S_Assignment
```

Or via Android Studio:
1. Open Android Studio
2. Click **Get from VCS**
3. Paste the repo URL and click **Clone**
---

## Project Structure

```
app/src/main/
├── java/com/example/valentinesgarageapp/
│   ├── data/
│   │   └── model/
│   │       ├── Truck.kt
│   │       └── RepairTask.kt
│   ├── ui/
│   │   ├── LoginFragment.kt
│   │   ├── ReportsFragment.kt
│   │   └── ChecklistFragment.kt
│   └── MainActivity.kt
└── res/
    ├── layout/
    │   ├── activity_main.xml
    │   ├── fragment_login.xml
    │   ├── fragment_reports.xml
    │   ├── fragment_checklist.xml
    │   ├── item_mechanic_summary.xml
    │   └── item_vehicle_report.xml
    ├── navigation/
    │   └── nav_graph.xml
    └── values/
        ├── colors.xml
        ├── strings.xml
        └── themes.xml
```

---

## Team

| Member       | Student No.  |
|--------|------|
| Kamwi Mwilima |  223070068  |
| Rejoice Kaulumah |  224061135  |
| Penny Kahidulika |  224082175  |
| Selma Nghinamanu |  224067818  |

