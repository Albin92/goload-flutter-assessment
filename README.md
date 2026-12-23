# GoLoad - Flutter machine test

A Flutter delivery application implementing the supplied GoLoad design and the OTP authentication flow.

## Setup

Requirements: Flutter SDK with Dart 3.13.5 or compatible, Android SDK, and an emulator or Android device. Internet is required to use the provided OTP API.

1. Clone or extract the project.
2. Run flutter pub get.
3. Run flutter run and choose the target device.
4. Run flutter analyze and flutter test to check the project.

## Features

- Splash, language selection (English/Arabic), three onboarding pages, mobile login, OTP verification and Home.
- Auth state managed with Provider; views, controller, model and API service are separated.
- OTP requests and verification use the assessment server. Supported phone format is Saudi E.164 (+966) according to the provided Postman collection.
- Access token is saved with flutter_secure_storage; app restart checks the stored token. Logout is available in Profile.
- Language preference and installation ID use shared_preferences.
- Errors are shown in a dismissible dialog, with loading states and disabled inputs/buttons during API requests.
- Delivery services, orders and referral controls are a UI demonstration; no separate booking or payment API is connected.

## Packages

- provider: state management
- http: API requests
- flutter_secure_storage: login token persistence
- shared_preferences: local settings and device ID
- cupertino_icons: icon library
- flutter_test and flutter_lints: tests and code quality

## Project structure

lib/controllers: authentication state and workflow
lib/models: OTP challenge response
lib/services: HTTP authentication API
lib/constants: server base URL
lib/views: screen widgets
lib/widgets: reusable UI helpers
assets: supplied GoLoad artwork
test: model, asset, Home layout and simulated error dialog tests

The provided API is required for end-to-end authentication. The included tests use local/simulated data and do not send OTPs. Build output and local environment files are not included.
