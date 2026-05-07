# ✈️ Smart Travel Planner

A **premium, production-ready Flutter mobile app** for travel itinerary planning and expense splitting with offline-first support.

## 📱 Features

### 1. Trip Management
- Create, edit & delete trips
- Trip name, destination, dates, currency, description
- Beautiful gradient trip cards with status indicators (Upcoming/Ongoing/Completed)
- Cascade delete (removes related expenses & itinerary items)

### 2. Itinerary Planning
- Day-by-day activity planning with timeline UI
- Expandable day sections with animated transitions
- Activity categories (Sightseeing, Food, Transport, Accommodation, Activity, Shopping)
- Mark activities as complete/incomplete
- Location and time support

### 3. Expense Tracking
- Add, edit, delete shared expenses
- 6 categories: Food, Transport, Accommodation, Activity, Shopping, Other
- Paid-by selection and split-among participant picker
- Real-time split amount calculation
- Swipe-to-delete expense tiles

### 4. Expense Splitting (Greedy Algorithm)
- Equal split among selected participants
- Simplified "who owes whom" settlements
- Net balance per participant (paid - owed)
- Minimizes number of transactions required

### 5. Dashboard
- Total trip expenses, number of trips/travelers, pending settlements
- Custom pie chart (no external chart library)
- Category-wise progress bar analytics
- Active/upcoming trips quick access

### 6. Search & Filter
- Search trips by name or destination
- Search expenses globally across all trips
- Filter by expense category
- Real-time results

### 7. Offline-First
- Full Hive local database (no internet required)
- Mock Firebase sync service with connectivity detection
- Auto-sync simulation when going back online
- Sync status badge in home screen

## 🏗️ Architecture

```
lib/
├── core/                     # (reserved for future shared core utilities)
├── models/                   # Hive models with manually-written adapters
│   ├── trip_model.dart
│   ├── trip_model.g.dart
│   ├── participant_model.dart
│   ├── participant_model.g.dart
│   ├── expense_model.dart
│   ├── expense_model.g.dart
│   ├── itinerary_item_model.dart
│   ├── itinerary_item_model.g.dart
│   └── settlement_model.dart
├── services/
│   ├── storage_service.dart   # Hive CRUD operations
│   ├── expense_splitter_service.dart  # Splitting algorithm
│   ├── sync_service.dart      # Mock Firebase sync
│   └── mock_data_service.dart # Demo data seeder
├── providers/
│   └── app_providers.dart     # All Riverpod providers
├── screens/
│   ├── onboarding/            # Animated onboarding (3 pages)
│   ├── home/                  # Main trips list screen
│   ├── trip/                  # Create, Detail, Participant screens
│   ├── itinerary/             # Timeline-based planner
│   ├── expense/               # List + Summary screens
│   ├── dashboard/             # Analytics screen
│   ├── search/                # Global search & filter
│   └── settings/              # Settings + sync control
├── widgets/
│   ├── common/                # GlassCard, GradientCard, EmptyState, Avatar
│   ├── trip/                  # TripCard widget
│   └── expense/               # ExpenseTile widget
├── utils/
│   └── app_constants.dart     # Category metadata, colors, currencies
├── theme/
│   └── app_theme.dart         # Light/Dark Material 3 themes
└── main.dart                  # App entry + Hive init + onboarding check
```

## 🎨 Design System

- **Color palette**: Blue (#6C63FF) + Purple (#8B5CF6) gradients
- **Typography**: Google Fonts Outfit
- **UI style**: Material 3 + Glassmorphism cards
- **Animations**: flutter_animate for fade/slide/scale transitions
- **Dark/Light mode**: Full support with automatic theming

## 🛠️ Tech Stack

| Library | Version | Purpose |
|---------|---------|---------|
| flutter_riverpod | 2.6.1 | State management |
| hive + hive_flutter | 2.2.3 | Local offline database |
| google_fonts | 6.3.3 | Typography (Outfit) |
| flutter_animate | 4.5.2 | Smooth animations |
| shared_preferences | 2.5.5 | Onboarding state |
| connectivity_plus | 6.1.5 | Network detection |
| uuid | 4.5.3 | ID generation |
| intl | 0.19.0 | Date formatting |
| shimmer | 3.0.0 | Loading skeletons |
| cached_network_image | 3.4.1 | Image caching |

## 🚀 Setup

### Prerequisites
- Flutter SDK ≥ 3.5.0
- Dart SDK ≥ 3.5.0

### Steps

```bash
# 1. Clone and navigate
cd smart_travel_planner

# 2. Get dependencies (offline if already cached)
flutter pub get

# 3. Run on your device/emulator
flutter run

# (For Windows desktop)
flutter run -d windows
```

> **Note**: The Hive type adapters (`.g.dart` files) are **manually pre-written** — no need to run `build_runner`. The app works out of the box.

### First Launch
On first launch the app will:
1. Show the animated onboarding (3 pages)
2. Initialize Hive local storage
3. Seed **2 demo trips** with participants, expenses, and itinerary items:
   - "Goa Beach Getaway 🏖️" — 4 participants, 5 expenses, itinerary
   - "Mumbai City Tour 🌆" — 2 participants, 2 expenses

## 📸 Key Screens

| Screen | Features |
|--------|---------|
| Onboarding | 3-page animated gradient slides |
| Home | SliverAppBar, animated trip cards, FAB, bottom nav |
| Create Trip | Form with date picker, currency selector, validation |
| Trip Detail | Tabbed (Itinerary / Expenses / Participants) |
| Itinerary | Timeline UI with expandable days |
| Expense List | Filter chips, swipe-to-delete, summary header |
| Expense Summary | Custom pie chart, balance cards, settlement list |
| Dashboard | Stat cards, category bar chart, upcoming trips |
| Search | Real-time search + category filters |
| Settings | Dark mode toggle, sync controls |

## 🧮 Expense Splitting Algorithm

Uses a **greedy debt simplification** approach:

1. Calculate net balance per participant (`paid - owed`)
2. Separate into creditors (positive) and debtors (negative)
3. Match largest creditor with largest debtor
4. Settle the minimum of both amounts
5. Repeat until all balances are zero

**Result**: Minimum number of transactions to settle all debts.

**Example**:
- Alice paid ₹8000 (total ₹17000, 4 people → each owes ₹4250)
- Bob paid ₹1200 → owes ₹3050
- Carol paid ₹2400 → owes ₹1850
- Dave paid ₹5000 → gets back ₹750

## 📂 Git Commit Structure

```
feat: project initialization with Flutter + Riverpod + Hive
feat: premium UI with gradient themes and glassmorphism cards
feat: core logic - expense splitting and settlement algorithms
feat: offline storage with Hive and mock Firebase sync
```

## ⚠️ Notes

- **Disk space**: Building requires ~200MB free disk space for compilation artifacts
- **Android SDK**: Not required for Windows/Chrome testing
- **Firebase**: Sync is mocked (no real Firebase config needed)
- **Offline-first**: All data persists locally via Hive even without internet
