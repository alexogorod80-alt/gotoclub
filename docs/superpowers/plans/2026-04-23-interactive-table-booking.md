# Interactive Table Booking Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Implement an interactive table selection grid for bookings with support for VIP/Standard types, pricing, and real-time availability.

**Architecture:** 
1. Update Supabase schema to store table configurations in clubs.
2. Implement a grid-based UI for table selection.
3. Integrate availability checks based on existing bookings for the selected time slot.

**Tech Stack:** Flutter, Supabase, Provider.

---

### Task 1: Database and Models Update

**Files:**
- Modify: `lib/models/club.dart`
- Create: `lib/models/table_info.dart`
- Modify: `lib/providers/app_provider.dart`

- [ ] **Step 1: Update Supabase `clubs` table with `table_config`**

```bash
export SUPABASE_ACCESS_TOKEN=sbp_eb750221761f36cf45a158712032713c0f7cedf7
supabase db query --linked "
ALTER TABLE public.clubs ADD COLUMN IF NOT EXISTS table_config JSONB DEFAULT '{
  \"tables\": [
    {\"id\": 1, \"number\": \"1\", \"type\": \"standard\", \"price\": 0},
    {\"id\": 2, \"number\": \"2\", \"type\": \"standard\", \"price\": 0},
    {\"id\": 3, \"number\": \"3\", \"type\": \"standard\", \"price\": 0},
    {\"id\": 4, \"number\": \"4\", \"type\": \"standard\", \"price\": 0},
    {\"id\": 5, \"number\": \"V1\", \"type\": \"vip\", \"price\": 15000},
    {\"id\": 6, \"number\": \"V2\", \"type\": \"vip\", \"price\": 15000}
  ]
}';
"
```

- [ ] **Step 2: Create `TableInfo` model**

```dart
// lib/models/table_info.dart
class TableInfo {
  final int id;
  final String number;
  final String type; // 'standard', 'vip'
  final int price;

  TableInfo({
    required this.id,
    required this.number,
    required this.type,
    required this.price,
  });

  factory TableInfo.fromJson(Map<String, dynamic> json) => TableInfo(
        id: json['id'],
        number: json['number'],
        type: json['type'] ?? 'standard',
        price: json['price'] ?? 0,
      );
}
```

- [ ] **Step 3: Update `Club` model to include `tables`**

```dart
// lib/models/club.dart
import 'table_info.dart';
// ... update class
  final List<TableInfo> tables;
// ... update factory
  tables: (json['table_config']?['tables'] as List?)
          ?.map((e) => TableInfo.fromJson(e))
          .toList() ?? [],
```

### Task 2: Implementation of Table Selection Page

**Files:**
- Create: `lib/screens/table_selection_page.dart`

- [ ] **Step 1: Create `TableSelectionPage` widget with interactive grid**
    - Implement status indicators (Standard, VIP, Selected, Occupied).
    - Add "Confirm" button that triggers the booking.

### Task 3: Integration with Booking Flow

**Files:**
- Modify: `lib/screens/club_detail_page.dart`
- Modify: `lib/providers/app_provider.dart`

- [ ] **Step 1: Update `ClubDetailPage` to open Date/Time picker first**
- [ ] **Step 2: After time selection, navigate to `TableSelectionPage`**
- [ ] **Step 3: Update `AppProvider.createBooking` to use the selected `tableNumber` (string)**

### Task 4: Verification and Polish

- [ ] **Step 1: Verify that occupied tables are greyed out and unselectable**
- [ ] **Step 2: Ensure names are still autofilled in the final confirmation**
