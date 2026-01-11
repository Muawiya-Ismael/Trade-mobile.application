# Trade App

A mobile application for facilitating item trades. Users can list items they want to trade, browse items from other users, and propose trades.

## Features

*   **User Authentication:** Sign up, log in, and password recovery using Firebase Authentication. Includes Google Sign-In.
*   **Create & Manage Trades:** Users can create new trade listings with item details and images. They can also view and manage their own created trades.
*   **Browse & Discover:** A central feed to discover and browse trade items listed by other users.
*   **Favorites:** Users can mark trades they are interested in as favorites for easy access.
*   **Trade Proposals:** Propose a trade by offering your own items in exchange.
*   **Notifications:** Receive real-time notifications for trade proposals and other important events using Firebase Cloud Messaging.
*   **Profile Management:** Users can manage their profile information.
*   **Support System:** A dedicated section for users to create and view support requests.

## Tech Stack

*   **Frontend:** Flutter
*   **Backend & Services:**
    *   **Firebase:**
        *   Firebase Authentication
        *   Cloud Firestore (Database)
        *   Firebase Cloud Messaging (Push Notifications)
    *   **Cloudinary:** For cloud-based image storage and management.
*   **State Management:** Provider

## Getting Started

### Prerequisites

*   Flutter SDK: [Installation Guide](https://flutter.dev/docs/get-started/install)
*   A Firebase project.
*   A Cloudinary account.

### Setup

1.  **Clone the repository:**
    ```sh
    git clone <your-repository-url>
    cd mobile_trade
    ```

2.  **Set up Firebase:**
    *   Create a new Firebase project.
    *   Add an Android and/or iOS app to your Firebase project.
    *   Download the `google-services.json` file for Android and place it in `android/app/`.
    *   Download the `GoogleService-Info.plist` file for iOS and place it in `ios/Runner/`.
    *   Enable Firebase Authentication (Email/Password and Google Sign-In).
    *   Set up Cloud Firestore.

3.  **Install dependencies:**
    ```sh
    flutter pub get
    ```

4.  **Run the app:**
    ```sh
    flutter run
    ```

## Project Structure

The `lib` directory is structured as follows:

*   `lib/`: Contains all the Dart code for the application.
    *   `controllers/`: Handles the business logic and state management for different pages.
    *   `models/`: Defines the data structures (e.g., User, Item, Trade).
    *   `pages/`: Contains the UI for each screen/page of the app.
    *   `repositories/`: Abstract interfaces for data sources.
    *   `services/`: Concrete implementation of data services (e.g., Firebase, Cloudinary).
    *   `widgets/`: Reusable UI components used across the application.
    *   `main.dart`: The entry point of the application.
