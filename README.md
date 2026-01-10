# Trade App

The Trade App is a mobile application built with Flutter that allows users to trade items with each other. It provides a platform for users to list items they want to trade, browse items from other users, and negotiate trades in a seamless and intuitive way.

## Features

- **User Authentication:** Secure sign-up and login functionality using Firebase Authentication, including email/password and Google Sign-In.
- **Create and Manage Trades:** Users can easily create new trade listings with item details, images, and descriptions. They can also manage their existing trades.
- **Browse and Discover:** A comprehensive list of trades is available for users to browse.
- **Favorites:** Users can mark trades as favorites to easily track them.
- **Real-time Notifications:** Firebase Cloud Messaging is integrated to send real-time notifications about trade updates, messages, and other important events.
- **Profile Management:** Users can view and edit their profiles, including personal information and profile pictures.
- **Contact Support:** A dedicated section for users to contact the support team for any queries or issues.
- **Item Details:** A detailed view of each trade item, including images, descriptions, and trade options.

## Technologies Used

- **Flutter:** The UI toolkit for building natively compiled applications for mobile, web, and desktop from a single codebase.
- **Firebase:**
  - **Firebase Authentication:** For managing user authentication.
  - **Cloud Firestore:** A NoSQL database for storing trade data, user profiles, and other application data.
  - **Firebase Cloud Messaging:** For sending push notifications.
- **Provider:** For state management.
- **Cloudinary:** For image storage and management.
- **Google Fonts:** For custom fonts.
- **Image Picker:** For selecting images from the device's gallery or camera.

## Getting Started

To get a local copy up and running, follow these simple steps.

### Prerequisites

- Flutter SDK: [https://flutter.dev/docs/get-started/install](https://flutter.dev/docs/get-started/install)
- A Firebase project with Authentication, Firestore, and Cloud Messaging enabled.
- A Cloudinary account for image hosting.

### Installation

1. **Clone the repo**
   ```sh
   git clone https://github.com/your_username/mobile_trade.git
   ```
2. **Install packages**
   ```sh
   flutter pub get
   ```
3. **Set up Firebase**
   - Add your `google-services.json` file to the `android/app` directory.
   - Add your `GoogleService-Info.plist` file to the `ios/Runner` directory.
4. **Set up Cloudinary**
   - Configure your Cloudinary credentials in the appropriate service file.
5. **Run the app**
   ```sh
   flutter run
   ```

## Project Structure

The project is structured as follows:

- `lib/`: Contains the main source code for the application.
  - `controllers/`: Contains the business logic for different pages.
  - `models/`: Contains the data models for the application.
  - `pages/`: Contains the UI for different pages of the application.
  - `repositories/`: Contains the repositories for fetching data from different sources.
  - `services/`: Contains the services for interacting with external APIs like Firebase and Cloudinary.
  - `widgets/`: Contains reusable widgets used throughout the application.
- `assets/`: Contains static assets like images and fonts.
- `test/`: Contains the tests for the application.

## Contributing

Contributions are what make the open-source community such an amazing place to learn, inspire, and create. Any contributions you make are **greatly appreciated**.

1. Fork the Project
2. Create your Feature Branch (`git checkout -b feature/AmazingFeature`)
3. Commit your Changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the Branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## License

Distributed under the MIT License. See `LICENSE` for more information.