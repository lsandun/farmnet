# FarmNet - Direct Farm-to-Consumer Marketplace 🚜📱

## App interface preview

![FarmNet buyer, farmer and transporter interface preview](docs/images/farmnet-app-ui-preview.svg)

> **Preview note:** This illustration is based on the Flutter buyer marketplace, farmer dashboard and transporter jobs screens. Product names, prices, locations and counts are fictional placeholders, not live backend data or screenshots from a running device.


**FarmNet** is a comprehensive full-stack digital platform connecting Farmers, Buyers, and Transporters in a seamless agricultural ecosystem. It empowers farmers to list their produce, enables buyers to purchase fresh goods directly, and facilitates transporters to manage logistics efficiently.

---

## 🚀 Tech Stack

### Backend
- **Framework:** [Laravel 11](https://laravel.com) (PHP)
- **Database:** MySQL
- **Authentication:** Laravel Sanctum (Token-based)
- **Storage:** Local Storage (Public Disk)

### Frontend
- **Framework:** [Flutter](https://flutter.dev) (Dart)
- **State Management:** Riverpod
- **Networking:** Dio
- **Routing:** GoRouter

---

## ✨ Key Features

### 👨‍🌾 For Farmers
- **Manage Listings:** Create, edit, and delete produce listings with images and prices.
- **Enhanced Order Management:**
    -   **Visual Dashboard:** View incoming orders in a clean, visual list with product images and status tags.
    -   **Detail View:** Click to see full order details, including buyer contact info, and manage order status (e.g., "Mark as Ready").
- **My Reviews Dashboard:**
    -   **Performance Overview:** View your **Overall Star Score** and total review count at a glance.
    -   **Interactive Reviews:** Expandable review cards showing product details, buyer photos, and comments.
    -   **Reply System:** Directly reply to buyer reviews from the app.

### 🛒 For Buyers
- **Marketplace:** Browse fresh produce by category, district, or price.
- **Advanced Search:** Filter listings by location, price range, and quantity.
- **Ordering:** Place direct orders with quantity selection and delivery address.
- **Detailed Reviews:** Rate farmers, write comments, **upload photos**, and see the specific **product ordered** in reviews.
- **Social Features:** Like helpful reviews and see farmer replies.

### 🚚 For Transporters
- **Job Board:** View available transport jobs based on location.
- **Vehicle Management:** Register and manage transport vehicles.
- **Route Optimization:** Plan transport routes.
- **QR Handover:** Secure handover process using QR code scanning at pickup and delivery.

---

## 🗄️ Database Schema (ER Diagram)

The following diagram illustrates the core relationships within the FarmNet database.

```mermaid
erDiagram
    USERS ||--o| FARMER_PROFILES : "1:1"
    USERS ||--o| BUYER_PROFILES : "1:1"
    USERS ||--o| TRANSPORTER_PROFILES : "1:1"
    
    USERS {
        bigint id PK
        string name
        string email
        string role "farmer, buyer, transporter"
        string profile_image
    }

    CATEGORIES ||--o{ LISTINGS : "contains"
    
    USERS ||--o{ LISTINGS : "posts (as farmer)"
    LISTINGS {
        bigint id PK
        bigint farmer_id FK
        string title
        decimal price_per_unit
        decimal quantity
        string pickup_district
    }

    USERS ||--o{ ORDERS : "places (as buyer)"
    LISTINGS ||--o{ ORDERS : "ordered in"
    ORDERS {
        bigint id PK
        bigint buyer_id FK
        bigint listing_id FK
        decimal quantity
        decimal total_price
        string status "pending, accepted, delivered"
    }

    ORDERS ||--o| REVIEWS : "generates"
    REVIEWS {
        bigint id PK
        bigint order_id FK
        bigint reviewer_id FK
        bigint reviewee_id FK
        int rating
        text comment
        text reply_comment
    }

    REVIEWS ||--o{ REVIEW_IMAGES : "has"
    REVIEWS ||--o{ REVIEW_LIKES : "liked by users"
```

---

## 🛠️ Installation & Setup Guide

### prerequisites
- **PHP** >= 8.2
- **Composer**
- **Flutter SDK**
- **MySQL** (via XAMPP or standalone)

### 1. Backend Setup (Laravel)

1.  **Clone the repository:**
    ```bash
    git clone https://github.com/yourusername/farmnet.git
    cd farmnet
    ```

2.  **Install PHP Dependencies:**
    ```powershell
    composer install
    ```

3.  **Environment Configuration:**
    -   Copy `.env.example` to `.env`.
    -   Update database credentials in `.env`:
        ```env
        DB_CONNECTION=mysql
        DB_HOST=127.0.0.1
        DB_PORT=3306
        DB_DATABASE=farmnet
        DB_USERNAME=root
        DB_PASSWORD=
        ```

4.  **Generate App Key:**
    ```powershell
    php artisan key:generate
    ```

5.  **Run Migrations:**
    ```powershell
    php artisan migrate
    ```

6.  **Link Storage:**
    ```powershell
    php artisan storage:link
    ```

7.  **Start Server:**
    ```powershell
    php artisan serve
    ```
    *Server will start at `http://127.0.0.1:8000`*

### 2. Frontend Setup (Flutter)

1.  **Navigate to App Directory:**
    ```bash
    cd farmnet_app
    ```

2.  **Install Dependencies:**
    ```bash
    flutter pub get
    ```

3.  **Run the App:**
    -   **Windows:**
        ```bash
        flutter run -d windows
        ```
    -   **Android/iOS:** Connect device and run `flutter run`.

---

## 🧪 Testing

### Login Credentials (Demo)
You can register new users via the app or use seeded data locally:
- **Farmer:** `farmer@example.com` / `password`
- **Buyer:** `buyer@example.com` / `password`

### Review Features
1.  **Upload Images:** Select up to 3 images when reviewing an order.
2.  **Like Review:** Tap the thumb icon on a review in the Farmer Profile.
3.  **Reply:** Login as a Farmer to reply to reviews on your profile.

---

## 📜 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
