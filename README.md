# BorrowBox 📦

**A community-based item lending and borrowing mobile app built with Flutter and Firebase.**

> *Borrow locally. Share generously.*

BorrowBox helps people in the same community (a housing society, a campus or a neighbourhood) lend and borrow everyday items instead of buying them. Things like a power drill, a camping tent, a projector or an exam book are used only a few times a year. BorrowBox gives these items a shared, searchable catalogue and a clear, step-by-step borrowing process.

Developed as the project for **CS4330 – Mobile Application Development**, School of Computer Science and Engineering, RV University, Bengaluru (Academic Year 2026–2027).

---

## 📖 Table of Contents

- [Why BorrowBox?](#-why-borrowbox)
- [Features](#-features)
- [How Borrowing Works](#-how-borrowing-works)
- [Screenshots](#-screenshots)
- [Tech Stack](#-tech-stack)
- [System Architecture](#-system-architecture)
- [Data Model](#-data-model)
- [Security](#-security)
- [Project Structure](#-project-structure)
- [Getting Started](#-getting-started)
- [Admin Setup](#-admin-setup)
- [Testing](#-testing)
- [Current Limitations](#-current-limitations)
- [Future Enhancements](#-future-enhancements)
- [Author](#-author)

---

## 🤔 Why BorrowBox?

People already lend things informally through chat groups, but this gets messy as the group grows:

- It is hard to know who owns what.
- It is hard to know if an item is free on the dates you need.
- Requests get buried in long chats, so there is no clear record.
- Nobody can easily prove an item was handed over or returned.

BorrowBox turns informal lending into a **clear, trackable process**: every request records the item, the owner, the borrower, the dates and the current status, and both people must confirm the handover and the return.

---

## ✨ Features

**For community members**
- Register, sign in, reset a forgotten password and edit your profile (email and password accounts).
- List items you are willing to lend, and edit or delete them later.
- Browse, search and filter other members' items (by category, condition, place, availability and sort order).
- Send a borrow request with a start date, a return date and an optional message.
- Track all your requests in the **Borrowings** screen (*My requests* and *Incoming* tabs).
- Live updates: when something changes, the screen updates without refreshing.

**For owners**
- Approve or reject incoming requests.
- Overlapping bookings for the same item are blocked automatically.
- Item deletion is blocked while a Pending, Approved or Active request exists.

**For administrators**
- A separate admin sign-in and moderation dashboard with four tabs: **Listings, Users, Requests, Audit log**.
- Remove listings, suspend or restore accounts.
- Every moderation action is saved in an audit log.

---

## 🔄 How Borrowing Works

1. A member registers and signs in.
2. The owner creates a listing for an item.
3. Another member finds it in **Explore** and sends a request with dates.
4. The owner **approves** or **rejects** the request.
5. Both people confirm the **handover**, and the request becomes **Active**.
6. Both people confirm the **return**, the request becomes **Returned**, and the item is available again.

```
Pending ──owner approves──▶ Approved ──both confirm handover──▶ Active ──both confirm return──▶ Returned
   │
   └──owner rejects──▶ Rejected (final)
```

A request can never skip a step (for example, it cannot jump from Pending straight to Active).

---

## 📱 Screenshots

> Add your screenshots to a `screenshots/` folder and update the file names below.

| Login | Register | Home |
|:---:|:---:|:---:|
| ![Login](screenshots/login.png) | ![Register](screenshots/register.png) | ![Home](screenshots/home.png) |

| Explore | Item Details | Borrow Request |
|:---:|:---:|:---:|
| ![Explore](screenshots/explore.png) | ![Item details](screenshots/item_detail.png) | ![Borrow request](screenshots/borrow_request.png) |

| My Requests | Incoming | Confirm Handover |
|:---:|:---:|:---:|
| ![My requests](screenshots/my_requests.png) | ![Incoming](screenshots/incoming.png) | ![Handover](screenshots/handover.png) |

| My Listings | Create Item | Profile |
|:---:|:---:|:---:|
| ![Listings](screenshots/listings.png) | ![Create item](screenshots/create_item.png) | ![Profile](screenshots/profile.png) |

---

## 🛠 Tech Stack

| Technology | What it is used for |
|---|---|
| **Flutter & Dart** | Building the mobile app UI and logic from one code base (Dart SDK `>=3.3.0 <4.0.0`) |
| **Material 3** | Google's design system for themes, buttons, cards and navigation |
| **Firebase Authentication** | Email and password accounts, and sign-in tokens that carry the admin marker |
| **Cloud Firestore** | Cloud database with live data streams, transactions and batched writes |
| **Firestore Security Rules** | Server-side permission checks for every read and write |
| **Node.js + `firebase-admin`** | A small trusted script that grants or revokes the admin role |
| **Flutter Test & Flutter Lints** | Widget testing and code analysis |

- **Package name:** `borrowbox`
- **Android application ID:** `com.borrowbox.borrowbox`
- **Version:** `1.0.0+1`
- No third-party state-management package is used. The app relies on Flutter's built-in `StatefulWidget`, `setState`, `StreamBuilder` and singleton services.

---

## 🏗 System Architecture

BorrowBox is a **client–server** system. The client is the Flutter app. The server side is **Firebase**, a managed cloud platform from Google, so the project needs no server program of its own.

The app is organised in three layers:

1. **Presentation layer:** the screens and shared UI components.
2. **Service layer:** three Dart classes that hold the rules and talk to Firebase:
   - `AuthService`: register, sign in/out, password reset, profile creation.
   - `BorrowBoxService`: item queries and writes, borrow requests, owner decisions, handover and return.
   - `AdminService`: admin checks, suspend/restore users, remove listings, audit entries.
3. **Backend layer:** Firebase Authentication and Cloud Firestore, guarded by security rules.

Screens never write important data directly. They call a service method, which re-checks the conditions, and then Firestore's security rules check the request a **third time** on the server (this is called *defence in depth*).

**Important actions use transactions.** A transaction is a group of database reads and writes that either **all succeed or all fail**, so related records never get out of step.

---

## 🗄 Data Model

Cloud Firestore stores data in **collections** of **documents** (similar to JSON objects). BorrowBox uses four collections:

| Collection | What it stores |
|---|---|
| `users/{uid}` | Name, email, community, optional phone number, trust values, suspension flag |
| `items/{itemId}` | Item name, category, condition, description, community, availability, owner, booking revision |
| `borrow_requests/{requestId}` | Item, owner, borrower, dates, message, status, and four confirmation flags |
| `admin_audit_logs/{entryId}` | Who (admin) did what (`suspend_user`, `restore_user`, `remove_listing`) to whom, and when |

Item conditions: **New, Like New, Good, Fair**. There are seven fixed item categories.

The four confirmation flags on a request are `ownerHandoverConfirmed`, `borrowerHandoverConfirmed`, `ownerReturnConfirmed` and `borrowerReturnConfirmed`. All are `false` when a request is created.

---

## 🔐 Security

- **Default-deny rules:** `firestore.rules` refuses everything that is not explicitly allowed.
- **Protected fields:** users cannot edit their own `uid`, `email` or trust values.
- **Request rules:** you cannot borrow your own item, the return date must be after the start date, and only the owner can approve or reject.
- **Admin access:** admins are identified by a **custom claim** (`admin: true`), which is a small piece of trusted information stored inside the user's sign-in token. It can only be set from a trusted computer with the Firebase Admin SDK, **never from the mobile app**.
- **Suspended users** are blocked both in the app and by the security rules.
- **Cloud Storage** rules deny all access, because there is no upload feature yet.

---

## 📂 Project Structure

```
BorrowBox/
├── lib/
│   ├── main.dart                 # Startup and Firebase initialisation
│   ├── app.dart                  # MaterialApp and Material 3 theme
│   ├── firebase_options.dart     # Firebase options (Android)
│   ├── ui/borrowbox_ui.dart      # Colours, shared widgets, animations
│   ├── services/
│   │   ├── auth_service.dart
│   │   ├── borrowbox_service.dart
│   │   └── admin_service.dart
│   └── screens/
│       ├── auth/  home/  items/  requests/  profile/  admin/
├── test/widget_test.dart         # Setup-fallback widget test
├── firestore.rules               # Firestore authorization rules
├── firestore.indexes.json        # Composite indexes
├── storage.rules                 # Cloud Storage rules (deny all)
├── firebase.json                 # Firebase CLI configuration
├── admin-tools/manage-admin.mjs  # Script to grant/revoke the admin role
├── android/  ios/                # Native project folders
└── pubspec.yaml                  # Dependencies and metadata
```

---

## 🚀 Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (with Dart `>=3.3.0 <4.0.0`)
- An Android emulator or a physical Android device
- A [Firebase project](https://console.firebase.google.com/) (the free Spark plan is enough)
- [Node.js](https://nodejs.org/) (only needed for the admin script)
- [Firebase CLI](https://firebase.google.com/docs/cli) and [FlutterFire CLI](https://firebase.flutter.dev/docs/cli/)

### Setup steps

1. **Clone the repository**
   ```bash
   git clone <your-repository-url>
   cd BorrowBox
   ```

2. **Install the packages**
   ```bash
   flutter pub get
   ```

3. **Connect your own Firebase project**
   - In the Firebase console, enable **Authentication → Email/Password**.
   - Create a **Cloud Firestore** database.
   - Generate the Firebase settings for the app:
     ```bash
     flutterfire configure
     ```
     This updates `lib/firebase_options.dart` for your project.

4. **Deploy the security rules and indexes**
   > Double-check that the correct Firebase project is selected before running this.
   ```bash
   firebase deploy --only firestore:rules,firestore:indexes,storage
   ```

5. **Run the app**
   ```bash
   flutter run
   ```

> 💡 If Firebase is not set up yet, the app does not crash. It opens a **setup guidance screen** that tells you what is missing.

---

## 👑 Admin Setup

Admin access is not available from inside the app. To make an account an admin:

1. Download a **service account key** from your Firebase project settings (keep it private, never commit it to GitHub).
2. Install the script's dependency inside `admin-tools/` (`npm install firebase-admin`).
3. Run the script from a trusted computer with your project ID and the user's email or ID (see the comments at the top of `admin-tools/manage-admin.mjs` for the exact options).

The script keeps the user's other claims, **refuses to remove the last admin**, and revokes refresh tokens, so the person must **sign in again** for the change to take effect.

After that, open the **admin login** from the Profile screen and sign in.

---

## 🧪 Testing

```bash
flutter analyze
flutter test
```

- The repository contains one widget test. It builds the app with Firebase turned off and checks that the setup-guidance screen appears. This test passes.
- `flutter analyze` reports no errors, only information-level advisories (for example, brace style and one deprecated dropdown value).
- These checks do not prove behaviour against real accounts or deployed rules.

**Suggested manual check before release:** with two accounts, complete one full cycle (request → approval → both handovers → both returns), then try forbidden actions such as a non-owner approving, self-borrowing, editing trust fields, a suspended user acting, and a non-admin moderating. The [Firebase Emulator Suite](https://firebase.google.com/docs/emulator-suite) (a local test copy of Firebase) is a safe way to do this.

---

## ⚠️ Current Limitations

**Not implemented in this version:**

- In-app chat
- Ratings and reviews
- Photo upload (items show category artwork instead)
- iOS, web and desktop Firebase configuration (only **Android** is configured)
- Request cancellation and automatic overdue handling
- Any separate server or Cloud Functions code

**Known observations:**

- The overlap check during approval should be stress-tested under many simultaneous approvals.
- Removing a listing with a very large number of pending requests may hit Firestore's batch size limit.
- Lists load without pagination, which may be slow with large collections.

BorrowBox does not verify real-world identity, guarantee an item's condition, arrange pickup or provide insurance. These are matters for the community.

---

## 🔮 Future Enhancements

- **Photo upload** with Cloud Storage rules that check file type, size and ownership
- **In-app chat** with unread indicators and abuse controls
- **Ratings and reviews** (one per completed request, totals calculated on the server)
- **Cancellation and overdue handling**
- **Reminders and notifications** for requests, approvals and return dates
- **Availability calendar** showing booked dates before a request is sent
- **Cloud Functions** to update trust values and run scheduled checks
- **Stronger booking safety** so two simultaneous approvals can never both succeed
- **Pagination**, **emulator tests**, **iOS support** and an **accessibility review**

---

## 👤 Author

**Aneesh Adithya SR** (USN: 1RVU23CSE054)
B.Tech Computer Science and Engineering, RV University, Bengaluru

Under the guidance of **Prof. Rakesh Kumar**, School of Computer Science and Engineering, RV University.

---

## 🙏 References

- [Flutter documentation](https://docs.flutter.dev)
- [Dart language guides](https://dart.dev/guides)
- [Firebase Authentication](https://firebase.google.com/docs/auth)
- [Cloud Firestore](https://firebase.google.com/docs/firestore)
- [Firestore Security Rules](https://firebase.google.com/docs/firestore/security/get-started)
- [Firestore transactions and batched writes](https://firebase.google.com/docs/firestore/manage-data/transactions)
- [Custom claims in Firebase Authentication](https://firebase.google.com/docs/auth/admin/custom-claims)
- [Material Design 3](https://m3.material.io)

---

⭐ If you find this project useful, consider giving the repository a star!
