# FarmNet V2 🚜

FarmNet V2 is a comprehensive digital platform designed to bridge the gap between Farmers, Buyers, and Transporters in the agricultural supply chain. This application empowers farmers to list their harvest, buyers to discover and purchase fresh produce, and transporters to find and manage delivery jobs explicitly.

## 🌟 Features

### 👨‍🌾 Farmer (The Producer)
*   **Dashboard:** View real-time stats (Total Sales, Pending/Active/Completed Orders).
*   **Manage Listings:** Create listings with photos, prices, crop harvest dates, and expiry dates.
*   **Order Management:** Accept or Reject incoming orders from buyers.
*   **Profile:** Manage personal and farm details.

### 🛒 Buyer (The Consumer)
*   **Marketplace:** Browse fresh produce with categories (Vegetables, Fruits, Grains, etc.).
*   **Search & Filter:** Advanced search by item name, filter by date, and filter by order status.
*   **Order Placement:** Place orders directly with listing quantity and delivery logs.
*   **Order History:** Track order status (Pending, Accepted, In Transit, Delivered) and **Cancel** pending orders if needed.
*   **Localization:** Fully localized interface in English, Sinhala, and Tamil.

### 🚚 Transporter (The Connector)
*   **Job Discovery:** Browse available delivery jobs posted by matching listings.
*   **Filter:** Filter jobs by district (e.g., Colombo, Gampaha, etc.) to find relevant routes.
*   **Job Management:** "Accept" jobs, "Start Trip", "Pick Up Goods", and "Mark as Delivered".
*   **Earnings:** Track completed jobs and total earnings.
*   **Vehicle Info:** Specialized display for vehicle types (Lorry, Van, Three-wheeler, etc.).

## 🌍 Localization (l10n)
FarmNet V2 supports three major languages to ensure accessibility for all users:
*   **🇺🇸 English** (Default)
*   **🇱🇰 Sinhala**
*   **🇮🇳 Tamil**

Change the language anytime from the **Profile > Settings** menu.

## 🛠 Tech Stack

*   **Framework:** [Flutter](https://flutter.dev/) (SDK 3.10+)
*   **State Management:** [Riverpod](https://riverpod.dev/) (`flutter_riverpod`)
*   **Navigation:** [GoRouter](https://pub.dev/packages/go_router)
*   **Backend & Auth:** [Supabase](https://supabase.com/) (`supabase_flutter`)
*   **Localization:** `flutter_localizations`, `intl`
*   **UI/UX:** `google_fonts`, `flutter_svg`, Custom Widgets.

## 🚀 Getting Started

### Prerequisites
*   Flutter SDK installed.
*   Supabase Project set up (URL & Anon Key).

### Installation

1.  **Clone the repository:**
    ```bash
    git clone https://github.com/your-repo/farmnet_v2.git
    cd farmnet_v2
    ```

2.  **Install Dependencies:**
    ```bash
    flutter pub get
    ```

3.  **Setup Environment:**
    *   Ensure `lib/main.dart` is configured with your Supabase `url` and `anonKey`.

4.  **Run the App:**
    ```bash
    flutter run
    ```
    *   To run with localization generation (if needed):
        ```bash
        flutter gen-l10n
        flutter run
        ```

## 📂 Project Structure

The project follows a **Feature-First** architecture for scalability:

```
lib/
├── features/
│   ├── auth/           # Login, Signup, Role Selection
│   ├── dashboard/      # Main Dashboards for Farmer, Buyer, Transporter
│   ├── marketplace/    # Product Listings, Cart, Order Logic
│   └── profile/        # User Profile, Language Settings
├── data/               # Repositories & Data Providers
├── l10n/               # ARB Files (app_en.arb, app_si.arb, app_ta.arb)
├── main.dart           # Entry Point
└── ...
```

## 🤝 Contribution
1.  Fork the Project
2.  Create your Feature Branch (`git checkout -b feature/AmazingFeature`)
3.  Commit your Changes (`git commit -m 'Add some AmazingFeature'`)
4.  Push to the Branch (`git push origin feature/AmazingFeature`)
5.  Open a Pull Request

---
*Built with ❤️ for the Agriculture Community.*
