# BORROWBACK: ITEM LENDING AMONG TRUSTED GROUPS

**Module:** SE303.3 – Mobile Application Development  
**Group Number:** Group 135  
**Supervisor:** Mr. Diluka Wijesinghe  
**Submission Date:** 30 November 2026  

**Group Members:**
| Name | Index Number | GitHub Username |
|---|---|---|
| J.M.H Sennath | 36604 | `[Add GitHub Username]` |
| A.P.C.S Adikari | 36651 | `[Add GitHub Username]` |
| T.G.M Methsara | 36993 | `[Add GitHub Username]` |
| N.L.C Pramuditha | 37297 | `[Add GitHub Username]` |
| H.W.T.R Welandagoda | 36702 | `[Add GitHub Username]` |
| D.C.S Yatawara | 37414 | `[Add GitHub Username]` |
| W.A.H.M.P Wickramaarachchi | 37147 | `[Add GitHub Username]` |

---

## Table of Contents
1. Chapter 01: Introduction  
   1.1 Existing Systems and Problem Definition  
   1.2 Project Aims and Objectives  
   1.3 Scope of the Project  
2. Chapter 02: Requirements Analysis  
   2.1 Requirement Gathering Techniques  
   2.2 Functional and Non-Functional Requirements  
   2.3 Features of the Application  
3. Chapter 03: System Design and User Interface  
   3.1 Use Case Diagram  
   3.2 High-Level Architecture Diagram  
   3.3 Entity-Relationship (ER) Diagram  
   3.4 User Interface of the Developed System  
4. Chapter 04: Implementation and Future Work  
   4.1 Development Methodology  
   4.2 Technologies and Tools Used  
   4.3 Issues Faced and Solutions  
   4.4 Future Implementation  
5. Chapter 05: Contributions and Source Code  
   5.1 Individual Contributions  
   5.2 GitHub Commit History and Repository Link  
   5.3 Project Source Code Link (NSBM OneDrive)  
6. Reference List  

---

## Chapter 01: Introduction

University students frequently share personal belongings such as textbooks, scientific calculators, chargers, and laboratory equipment with peers and roommates. In the absence of a structured tracking mechanism, these informal exchanges rely on verbal agreements or scattered chat messages, which often leads to forgotten loans, unclear return dates, and unnecessary friction between friends. The **BorrowBack** mobile application was developed to address this challenge by providing a shared, transparent record of item lending within trusted student groups.

### 1.1 Existing Systems and Problem Definition

Existing solutions generally fall into two categories: generic note-taking or reminder applications, and public peer-to-peer rental marketplaces. Generic note applications store data only on a single device, meaning the borrower has no shared visibility into the agreed return date or item condition. Conversely, public rental platforms focus on commercial transactions, payments, and discovery among strangers, introducing unnecessary complexity for casual student lending. Consequently, there was a clear need for a lightweight mobile system that records an item's photo and condition, confirms physical handover via QR code scanning, supports mutual due-date extensions, and requires dual confirmation before closing a loan.

### 1.2 Project Aims and Objectives

The primary aim of this project was to design and implement a cross-platform Android mobile application that formalizes informal item lending among trusted peers without introducing commercial overhead. The specific objectives achieved were:
* To centralize lending and borrowing records in a real-time cloud database accessible to both participants.
* To make physical handovers and agreed return dates explicit through QR code verification.
* To support due-date reminders and structured extension requests approved by the item owner.
* To enforce mutual return confirmation so that loans close only after the owner verifies receipt, while preserving a complete audit history.

### 1.3 Scope of the Project

The scope of BorrowBack covers personal item lending between authenticated users within trusted groups. Core capabilities include user registration and authentication, item recording with camera/gallery photos and condition notes, QR-based handover linking, a categorized dashboard (Lent, Borrowed, Overdue, Returned), local due-date notifications, extension request workflows, and mutual return confirmation. Commercial payments, public item catalogues for strangers, and in-app messaging were explicitly excluded from this release to maintain focus on the core lending workflow.

---

## Chapter 02: Requirements Analysis

### 2.1 Requirement Gathering Techniques

Requirements were gathered using two lightweight empirical techniques prior to development:
1. **Short Student Interviews:** Informal structured interviews were conducted with university roommates and classmates to understand how items are currently lent, why returns are delayed, and what causes disputes (most commonly forgotten return dates and disagreement over pre-existing item damage).
2. **Questionnaire:** A brief online questionnaire was distributed to undergraduate peers to prioritize features. Respondents ranked due-date reminders, photo-based condition records, and simple handover confirmation as the highest-value features, while confirming that in-app payments were unnecessary for friend-to-friend lending.

### 2.2 Functional and Non-Functional Requirements

#### 2.2.1 Functional Requirements
* **FR1:** The system shall allow users to register and sign in using email and password authentication.
* **FR2:** An owner shall be able to create an item record with a photo, name, description, condition notes, and an agreed return date.
* **FR3:** The system shall generate a unique QR code for each pending loan, which a signed-in borrower can scan to confirm the handover.
* **FR4:** Both participants shall be able to view active, overdue, and returned loans on a categorized dashboard.
* **FR5:** A borrower shall be able to request a return-date extension with a reason, and the owner shall be able to approve or decline the request.
* **FR6:** A loan shall transition to `returned` only after the borrower marks the item as handed back and the owner confirms receipt.
* **FR7:** The application shall schedule local due-date reminders for upcoming and overdue loans.

#### 2.2.2 Non-Functional Requirements
* **NFR1 (Security):** Cloud Firestore security rules shall restrict loan read/write operations strictly to the loan's owner and borrower, while validating field types and state transitions.
* **NFR2 (Usability & Responsiveness):** The user interface shall follow Material 3 guidelines and adapt cleanly to different screen sizes and device orientations without layout overflow.
* **NFR3 (Reliability):** Input validation shall be enforced in domain models and forms to prevent invalid data states or application crashes during operation.
* **NFR4 (Maintainability):** The codebase shall separate UI, ViewModel, Repository, and Domain layers using object-oriented abstractions.

### 2.3 Features of the Application

1. **Accounts and Dashboard:** Authenticated home view displaying summary counts and tabbed lists for Lent, Borrowed, Overdue, and Returned items.
2. **Item Records:** Form supporting camera capture or gallery selection for item photos, condition notes, and due-date selection.
3. **QR Handover:** Real-time QR code generation (`qr_flutter`) and camera scanning (`mobile_scanner`) with a manual loan-code fallback.
4. **Due-Date Reminders:** Dedicated reminders view and automated local notifications scheduled 24 hours prior to the due date.
5. **Extension Workflow:** Structured request/approval dialog allowing borrowers to propose a new date and owners to accept or decline atomically.
6. **Mutual Return Confirmation & History:** Two-step closure (`return_pending` followed by owner confirmation to `returned`) with a permanent history view.
7. **AI Lending Assistant Chatbot:** Context-aware chatbot (`AiChatView`, `AiAssistantService`) powered by the Gemini API (`gemini-2.5-flash`) with an offline fallback that summarizes overdue loans, suggests item condition checklists, and drafts polite return reminders.

---

## Chapter 03: System Design and User Interface

### 3.1 Use Case Diagram

```mermaid
flowchart LR
    Owner(["Owner"])
    Borrower(["Borrower"])

    UC1["Register / Sign In"]
    UC2["Create Item & Pending Loan"]
    UC3["Display Handover QR"]
    UC4["Scan QR & Confirm Handover"]
    UC5["View Dashboard & Reminders"]
    UC6["Request Extension"]
    UC7["Approve / Decline Extension"]
    UC8["Mark Item Handed Back"]
    UC9["Confirm Item Receipt"]

    Owner --> UC1
    Owner --> UC2
    Owner --> UC3
    Owner --> UC5
    Owner --> UC7
    Owner --> UC9

    Borrower --> UC1
    Borrower --> UC4
    Borrower --> UC5
    Borrower --> UC6
    Borrower --> UC8
```

### 3.2 High-Level Architecture Diagram

The application follows a layered **MVVM (Model-View-ViewModel)** + **Repository** architecture:

```mermaid
flowchart TB
    subgraph UI["UI Layer (Views & ViewModels)"]
        V["Flutter Views (7+ Screens)"]
        VM["ChangeNotifier ViewModels"]
        V --> VM
    end

    subgraph Domain["Domain Layer"]
        M["Pure Dart Models: AppUser, Item, Loan, ExtensionRequest"]
    end

    subgraph Data["Data Layer (Repositories & Services)"]
        R["Repositories: Auth, Item, Loan"]
        S["Services: StorageService, NotificationService"]
    end

    subgraph Backend["Firebase & Device Platform"]
        FA["Firebase Auth"]
        FS["Cloud Firestore + Security Rules"]
        CS["Cloud Storage"]
        LN["Local Notifications & Camera"]
    end

    VM --> M
    VM --> R
    VM --> S
    R --> FA
    R --> FS
    S --> CS
    S --> LN
```

### 3.3 Entity-Relationship (ER) Diagram

```mermaid
erDiagram
    APP_USER ||--o{ ITEM : owns
    APP_USER ||--o{ LOAN : "lends / borrows"
    ITEM ||--o{ LOAN : "tracked in"
    LOAN ||--o{ EXTENSION_REQUEST : "has"

    APP_USER {
        string uid PK
        string name
        string email
        string indexNumber
        timestamp createdAt
    }
    ITEM {
        string id PK
        string ownerId FK
        string name
        string description
        string conditionNotes
        string photoUrl
        timestamp createdAt
    }
    LOAN {
        string id PK
        string itemId FK
        string ownerId FK
        string borrowerId FK
        string status
        timestamp dueDate
        timestamp returnedAt
    }
    EXTENSION_REQUEST {
        string id PK
        string loanId FK
        string requesterId FK
        timestamp requestedDueDate
        string reason
        string status
    }
```

### 3.4 User Interface of the Developed System

*(Insert 4–6 key screenshots from your running app here before exporting to PDF:)*
* **Figure 3.1:** Dashboard View (Lent, Borrowed, Overdue, and Returned tabs)
* **Figure 3.2:** Add Item Record & Due Date Form
* **Figure 3.3:** QR Handover Display & Scanner Screen
* **Figure 3.4:** Loan Detail View with Extension Request & Return Confirmation

---

## Chapter 04: Implementation and Future Work

### 4.1 Development Methodology

An iterative, milestone-driven Agile approach was adopted across four phases. Phase 1 focused on requirement validation, scope definition, and data modeling. Phase 2 implemented authentication, item records, and QR handover linking. Phase 3 integrated due-date notifications, extension requests, and mutual return confirmation. Phase 4 addressed defect resolution, security rule hardening, unit/widget testing, and documentation.

### 4.2 Technologies and Tools Used

| Category | Technology / Tool | Justification |
|---|---|---|
| Mobile Framework | Flutter & Dart | Single codebase, strong type safety, expressive Material 3 widgets, and native Android performance. |
| Authentication | Firebase Authentication | Secure email/password identity management with persistent sessions and UID-based authorization. |
| Cloud Database | Cloud Firestore | Real-time synchronization across owner and borrower devices with granular participant-only security rules. |
| Media Storage | Firebase Cloud Storage | Scalable hosting for item condition photographs linked to item records. |
| Device Features | `mobile_scanner`, `qr_flutter`, `image_picker`, `flutter_local_notifications` | Enables camera-based QR scanning, item photography, and offline-capable due-date reminders. |
| AI Assistant | Gemini API (`gemini-2.5-flash`) via `http` | Powers the context-aware AI chatbot for overdue summaries, lending checklists, and reminder drafting. |
| State & Testing | `provider`, `flutter_test` | Lightweight dependency injection and automated unit/widget verification. |
| Version Control | Git & GitHub | Distributed collaboration with individual commit tracking. |

### 4.3 Issues Faced and Solutions

1. **Date Serialization Consistency with Firestore Rules:** Domain models initially serialized `DateTime` values as ISO-8601 strings, whereas Firestore security rules enforced native `timestamp` types. This was resolved by introducing a dedicated `firestore_date_utils.dart` helper in the data layer to convert `DateTime` to `Timestamp` on write and normalize both formats on read, keeping the domain layer independent of Firebase SDKs.
2. **Preventing Unauthorized Loan Modifications:** To ensure borrowers could not alter due dates unilaterally or read other users' private loans, Firestore security rules were structured around explicit state transitions (`pending_handover` → `active` → `return_pending` → `returned`) and immutable ownership fields.

### 4.4 Future Implementation

* **Shared Trusted Group Catalogue:** Allow members of a verified study group or hostel floor to browse items marked as available to borrow.
* **Push Notifications via FCM:** Complement local notifications with Firebase Cloud Messaging so owners receive instant alerts when a borrower requests an extension or marks an item as returned.
* **Multi-Item Batch Handover:** Support scanning a single QR code to confirm multiple items lent together.

---

## Chapter 05: Contributions and Source Code

### 5.1 Individual Contributions

*(Update each member's specific implemented screens/modules and GitHub username before submission):*
* **J.M.H Sennath (36604) – GitHub: `@[username]`:** Designed the overall MVVM architecture, domain models (`AppUser`, `Item`, `Loan`, `ExtensionRequest`), and repository abstractions, and coordinated GitHub integration.
* **A.P.C.S Adikari (36651) – GitHub: `@[username]`:** Implemented Firebase Authentication (`LoginView`, `RegisterView`, `FirebaseAuthRepository`) and user profile management (`ProfileView`).
* **T.G.M Methsara (36993) – GitHub: `@[username]`:** Developed the Dashboard (`DashboardView`, `DashboardViewModel`) with responsive summary cards and categorized loan tabs.
* **N.L.C Pramuditha (37297) – GitHub: `@[username]`:** Implemented item creation (`AddItemView`, `AddItemViewModel`), camera/gallery image picking, and Firebase Cloud Storage integration.
* **H.W.T.R Welandagoda (36702) – GitHub: `@[username]`:** Built the QR handover workflow (`QrDisplayView`, `QrScanView`) using `qr_flutter` and `mobile_scanner`.
* **D.C.S Yatawara (37414) – GitHub: `@[username]`:** Implemented loan detail workflows (`LoanDetailView`, `LoanDetailViewModel`), due-date extension requests, and mutual return confirmation.
* **W.A.H.M.P Wickramaarachchi (37147) – GitHub: `@[username]`:** Implemented local due-date notifications (`NotificationService`, `RemindersView`), loan history (`HistoryView`), Firestore security rules, and unit/widget tests.

### 5.2 GitHub Commit History and Repository Link

* **GitHub Repository Link:** `[INSERT PUBLIC GITHUB REPOSITORY LINK HERE]`
* *(Insert screenshot(s) of GitHub Insights / Commit History showing individual commits from all 7 members)*

### 5.3 Project Source Code Link (NSBM OneDrive)

> **CRITICAL:** Ensure the NSBM OneDrive link has **"Anyone / All evaluators" access** enabled. Failing to include this link results in zero marks.

* **NSBM OneDrive Source Code Link:** `[INSERT NSBM ONEDRIVE SOURCE CODE LINK HERE]`

---

## Reference List

1. Google LLC, *Flutter Documentation – Architecture Recommendations*, 2026. Available at: https://docs.flutter.dev/app-architecture
2. Google LLC, *Firebase Documentation – Cloud Firestore Security Rules*, 2026. Available at: https://firebase.google.com/docs/firestore/security/get-started
3. Google LLC, *Firebase Authentication for Flutter*, 2026. Available at: https://firebase.google.com/docs/auth/flutter/start
4. Pub.dev, *mobile_scanner & qr_flutter Packages*, 2026. Available at: https://pub.dev/
5. Pub.dev, *flutter_local_notifications Package*, 2026. Available at: https://pub.dev/packages/flutter_local_notifications
