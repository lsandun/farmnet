# FarmNet - Direct Farm-to-Consumer Marketplace 🚜📱

**FarmNet** is a full-stack digital platform connecting Farmers, Buyers, and Transporters. Farmers can publish produce listings, buyers can discover and order fresh goods, and transporters can find delivery work and manage assigned deliveries.

---

## 📱 Application UI Preview

The repository contains separate role-based Flutter experiences. The previews below are separated by user role so visitors can quickly understand the workflows.

### Buyer – Marketplace

![FarmNet buyer marketplace UI preview](docs/images/buyer-marketplace-ui.svg)

Buyers can browse produce listings, search by product name, and apply district, price, quantity, and sorting filters.

### Farmer – Dashboard

![FarmNet farmer dashboard UI preview](docs/images/farmer-dashboard-ui.svg)

The dashboard provides an overview of active listings, pending orders, completed orders, and incoming buyer requests.

### Farmer – My Stock

![FarmNet farmer stock management UI preview](docs/images/farmer-my-stock-ui.svg)

Farmers can review their produce listings, quantities, prices, availability status, and add new listings.

### Transporter – Find Jobs

![FarmNet transporter find jobs UI preview](docs/images/transporter-find-jobs-ui.svg)

Transporters can browse available delivery jobs and filter them by pickup or delivery district.

### Transporter – My Deliveries

![FarmNet transporter deliveries UI preview](docs/images/transporter-my-deliveries-ui.svg)

A separate delivery view lists assigned work and its pickup, delivery, and status information.

> **Preview note:** These are conceptual UI illustrations created from the repository's Flutter source code. They are not screenshots captured from a running device. Sample product names, prices, locations, counts, and statuses are illustrative placeholders.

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
    - **Visual Dashboard:** View incoming orders in a clean, visual list with product images and status tags.
    - **Detail View:** Open full order details, including buyer contact information, and manage order status.
- **My Reviews Dashboard:**
    - **Performance Overview:** View overall star score and total review count.
    - **Interactive Reviews:** Expandable review cards showing product details, buyer photos, and comments.
    - **Reply System:** Reply directly to buyer reviews.

### 🛒 For Buyers
- **Marketplace:** Browse fresh produce by category, district, or price.
- **Advanced Search:** Filter listings by location, price range, and quantity.
- **Ordering:** Place direct orders with quantity selection and delivery address.
- **Detailed Reviews:** Rate farmers, write comments, upload photos, and see the product ordered in reviews.
- **Social Features:** Like helpful reviews and view farmer replies.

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

### Prerequisites
- **PHP** >= 8.2
- **Composer**
- **Flutter SDK**
- **MySQL** (via XAMPP or standalone)

### 1. Backend Setup (Laravel)

1. Clone the repository:
   ```bash
   git clone https://github.com/lsandun/farmnet.git
   cd farmnet
   ```

2. Install PHP dependencies:
   ```bash
   composer install
   ```

3. Configure environment:
   - Copy `.env.example` to `.env`.
   - Update database credentials in `.env`.

   ```env
   DB_CONNECTION=mysql
   DB_HOST=127.0.0.1
   DB_PORT=3306
   DB_DATABASE=farmnet
   DB_USERNAME=root
   DB_PASSWORD=
   ```

4. Generate the application key:
   ```bash
   php artisan key:generate
   ```

5. Run migrations:
   ```bash
   php artisan migrate
   ```

6. Link storage:
   ```bash
   php artisan storage:link
   ```

7. Start the backend:
   ```bash
   php artisan serve
   ```

   Server: `http://127.0.0.1:8000`

### 2. Frontend Setup (Flutter)

1. Navigate to the Flutter app directory:
   ```bash
   cd farmnet_app
   ```

2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Run the application:
   ```bash
   flutter run
   ```

---

## 🧪 Testing

### Demo Accounts
You can register new users or use seeded data in your local environment:
- **Farmer:** `farmer@example.com` / `password`
- **Buyer:** `buyer@example.com` / `password`

### Review Features
1. Select up to 3 images when reviewing an order.
2. Like a review from a farmer profile.
3. Log in as a farmer to reply to reviews on the profile.

---

## 📜 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
