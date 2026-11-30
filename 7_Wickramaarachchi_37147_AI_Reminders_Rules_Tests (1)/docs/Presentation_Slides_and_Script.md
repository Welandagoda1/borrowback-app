# BorrowBack — 10-Minute Zoom Presentation Slides & Script (Group 135)

> **Rules Reminder from `Presentaion_Guidelines (2).docx`:**
> - **Total Duration:** 10 minutes (6 mins Project Demo + 4 mins Individual Contributions)
> - **Platform:** Zoom Meeting (all 7 members present, **cameras ON** throughout)
> - **Start:** Every member introduces themselves with **Name + Index Number**
> - **Submission:** Upload recording to **NSBM OneDrive** (set access to **all users / evaluators**), paste link into a `.docx` file, and upload that `.docx` to NLearn.

---

## Part 1: Project Demonstration (6 Minutes)

### Slide 1: Title & Group Introduction (0:00 – 0:45)
* **Visual:** Project title "BorrowBack – Item Lending Among Trusted Groups", Group 135, Supervisor: Mr. Diluka Wijesinghe, Member names & index numbers.
* **Script:** Each member briefly states: *"Hello, I am [Name], Index Number [XXXXX]."*

### Slide 2: Problem Statement & Justification (0:45 – 1:45)
* **Visual:** Bullet points of informal lending issues (lost textbooks/calculators, forgotten return dates, condition disputes) vs why public rental apps don't fit.
* **Script:** *"University students frequently lend personal items like calculators, textbooks, and chargers to friends. Verbal agreements and scattered messages make it hard to track who holds an item and when it is due back. BorrowBack solves this by giving trusted groups a shared, photo-backed lending record without commercial payment complexity."*

### Slide 3: System Objectives & Architecture / OOP (1:45 – 3:00)
* **Visual:** High-level architecture diagram (UI/MVVM → Domain Models → Repositories → Firebase) + 4 domain classes (`AppUser`, `Item`, `Loan`, `ExtensionRequest`).
* **Script:** *"Our Flutter app follows MVVM and Repository abstractions. We model the domain using four OOP classes—`AppUser`, `Item`, `Loan`, and `ExtensionRequest`—with encapsulated validation. Data is synchronized in real time via Firebase Auth, Cloud Firestore, and Cloud Storage, protected by participant-only Firestore Security Rules."*

### Slide 4: Live App Demonstration (3:00 – 6:00)
*(Share screen on Android Emulator or physical Android device — keep camera ON!)*
1. **Login / Dashboard:** Show `DashboardView` with Lent, Borrowed, Overdue, and Returned tabs + summary counts.
2. **Lend Item (`AddItemView`):** Add an item photo, name, condition notes, and due date → generates **Handover QR Code** (`QrDisplayView`).
3. **QR Handover (`QrScanView`):** Second account scans QR (or enters loan code) → confirms handover → loan becomes `Active`.
4. **Extensions & Reminders (`LoanDetailView`, `RemindersView`):** Borrower requests an extension; Owner approves it; show due-date reminder scheduling.
5. **Mutual Return Confirmation (`LoanDetailView`, `HistoryView`):** Borrower marks item handed back (`return_pending`) → Owner confirms receipt (`returned`) → appears in History.
6. **AI Chatbot (`AiChatView`):** Tap the AI Assistant icon on the Dashboard to show live overdue summaries, lending condition checklists, and polite reminder drafts powered by Gemini API.

---

## Part 2: Individual Contributions (4 Minutes — ~35 seconds per member)

Each of the 7 members speaks for ~35 seconds, **showing their code/screen**, **justifying the technology**, and **mentioning 1 risk & how it was managed**:

1. **J.M.H Sennath (36604):** Architecture, Domain Models (`Loan`, `Item`, `AppUser`, `ExtensionRequest`), & Repo Setup.
   * *Risk & Management:* Tight coupling between UI and Firebase → managed via Repository interfaces and pure Dart domain models.
2. **A.P.C.S Adikari (36651):** Firebase Authentication (`LoginView`, `RegisterView`) & `ProfileView`.
   * *Risk & Management:* Unauthorized access to user profiles → managed via Firebase Auth UID checks and Firestore rules.
3. **T.G.M Methsara (36993):** Dashboard (`DashboardView`, `DashboardViewModel`) & Responsive Layout.
   * *Risk & Management:* UI overflow on small screens/landscape rotation → managed using `LayoutBuilder` and responsive grids.
4. **N.L.C Pramuditha (37297):** Item Recording (`AddItemView`) & Cloud Storage photo upload (`StorageService`).
   * *Risk & Management:* Large camera images slowing uploads → managed by compressing images (`imageQuality: 75`) before upload.
5. **H.W.T.R Welandagoda (36702):** QR Handover (`QrDisplayView`, `QrScanView` with `qr_flutter` & `mobile_scanner`).
   * *Risk & Management:* Emulator camera unavailability during testing → managed by adding a manual Loan Code fallback input.
6. **D.C.S Yatawara (37414):** Loan Details, Extension Requests & Mutual Return Confirmation (`LoanDetailView`).
   * *Risk & Management:* Partial updates when approving an extension → managed using Firestore `WriteBatch` for atomic updates.
7. **W.A.H.M.P Wickramaarachchi (37147):** Due-Date Notifications (`NotificationService`, `RemindersView`), History, Security Rules & Tests.
   * *Risk & Management:* Date type mismatch between Dart `DateTime` and Firestore `Timestamp` rules → managed via `firestore_date_utils.dart` and automated unit/widget tests.
