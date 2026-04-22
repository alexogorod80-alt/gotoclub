# Club App Improvements Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Improve booking autofill, link orders to bookings, add history and favorites, and enhance management features for different roles.

**Architecture:** Use `AppProvider` for state management and Supabase for persistence. Update models and screens to support new features.

**Tech Stack:** Flutter, Supabase.

---

### Task 1: [Kairat] Autofill and Profile Improvements

**Files:**
- Modify: `lib/screens/club_detail_page.dart`
- Modify: `lib/providers/app_provider.dart`

- [ ] **Step 1: Implement autofill in `_showBookingDialog`**
    - Use `app.currentUserProfile`'s `firstName` and `lastName`.
- [ ] **Step 2: Update `AppProvider.createBooking` to use current user ID if available**
    - Check if the `bookings` table in Supabase has `user_id`. (Grep search first).

### Task 2: [Ais] Link Orders to Bookings

**Files:**
- Modify: `lib/models/order.dart`
- Modify: `lib/providers/app_provider.dart`
- Modify: `lib/screens/club_detail_page.dart`

- [ ] **Step 1: Add `bookingId` to `Order` model**
- [ ] **Step 2: Update `AppProvider.createOrder` to find current active booking for the user/table**
- [ ] **Step 3: Update `AppProvider.fetchOrders` to include `booking_id`**

### Task 3: [Kairat] Favorites for Menu and Clubs

**Files:**
- Modify: `lib/models/user_profile.dart`
- Modify: `lib/providers/app_provider.dart`
- Modify: `lib/screens/visitor_page.dart`
- Modify: `lib/screens/club_detail_page.dart`

- [ ] **Step 1: Add `favoriteClubs` and `favoriteMenuItems` to `UserProfile`**
- [ ] **Step 2: Add methods to toggle favorites in `AppProvider`**
- [ ] **Step 3: Update UI in `VisitorPage` and `ClubDetailPage` with heart icons**

### Task 4: [Ais] Order Status Management

**Files:**
- Modify: `lib/screens/waiter_page.dart`
- Modify: `lib/providers/app_provider.dart`

- [ ] **Step 1: Add `updateOrderStatus` method to `AppProvider`**
- [ ] **Step 2: Add status toggle in `WaiterPage._buildOrdersList`**

### Task 5: [Kairat] History of Bookings and Transactions

**Files:**
- Create: `lib/screens/history_page.dart`
- Modify: `lib/screens/profile_page.dart`

- [ ] **Step 1: Create `HistoryPage` to show list of past bookings and orders**
- [ ] **Step 2: Add navigation to `HistoryPage` from `ProfilePage`**

### Task 6: [Ais] Admin and Staff Management

**Files:**
- Modify: `lib/screens/admin_page.dart`
- Modify: `lib/screens/waiter_page.dart`

- [ ] **Step 1: Enhance `AdminPage` with club statistics and load management**
- [ ] **Step 2: Add "Resolve Call" functionality for waiters**

---
