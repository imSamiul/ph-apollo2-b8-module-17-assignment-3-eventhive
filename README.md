# EventHive 🎟️ — Database Design & SQL Queries

**EventHive** is a PostgreSQL relational database design and SQL reporting project built for an event management and ticket booking system. Developed as part of the **Programming Hero – Next Level Software Development (Module 17, Assignment 3)** curriculum, it models users, events, and ticket bookings with strict data integrity constraints, relationship cardinality, and four analytical SQL reports.

---

## 🔗 Quick Links

| Resource | Link |
| :--- | :--- |
| **ERD (DrawSQL)** | https://drawsql.app/teams/samiul-karim/diagrams/ph-apollo2-b8-module-17-assignment-3-eventhive |
| **Viva Video 1 (Primary Keys)** | https://www.youtube.com/watch?v=gZtX4-cPEoM |
| **Viva Video 2 (Foreign Keys)** | https://www.youtube.com/watch?v=tYVOzQyXxyE |
| **Viva Video 3 (Filtering: `WHERE` vs `HAVING`)** | https://www.youtube.com/watch?v=z4Bpp7PwzJI |
| **Viva Video 4 (Joins: `INNER JOIN` vs `LEFT JOIN`)** | https://www.youtube.com/watch?v=8cxWG7U-2h4 |

---

## 🎯 Project Overview

Event organizers and platform administrators need accurate visibility into event demand, seat availability, and ticket revenue—even when bookings span multiple tickets, prices change over time, or bookings are cancelled. **EventHive** solves this at the database layer using a normalized three-table PostgreSQL schema (`users`, `events`, `bookings`) and four targeted SQL queries in [`queries.sql`](./queries.sql).

---

## 🧠 Design Considerations

- **Snapshot Pricing (`bookings.total_price`):** Each booking stores `total_price` at the time of booking (`tickets_booked × events.price`). If an organizer later updates an event's ticket price, earlier booking totals remain unchanged, keeping historical revenue reports accurate.
- **Seat Inventory Integrity (`total_seats` & `available_seats`):** `events.total_seats` must be positive (`> 0`), and `available_seats` is constrained to stay between `0` and `total_seats` inclusive. Confirmed bookings reduce `available_seats`, while cancellations restore them.
- **Cancellation History Preservation:** Cancelled bookings are never deleted; instead, `status` transitions from `'confirmed'` to `'cancelled'`. This preserves full booking history (Query 1 & Query 2) while allowing sales and revenue reports (Query 4) to exclude cancelled bookings.
- **Multiple Bookings Allowed:** `bookings` uses its own `id` primary key without a `UNIQUE(event_id, attendee_id)` constraint, allowing the same user to book the same event more than once.
- **Organizer vs. Attendee Separation:** Both `'attendee'` and `'organizer'` users can book tickets, except an organizer cannot book their own event (`bookings.attendee_id <> events.organizer_id`).
- **Timezone-Safe & Exact Monetary Types:** Event `date`, `created_at`, and `updated_at` use `TIMESTAMPTZ` (with `updated_at` automatically refreshed on row updates), and monetary columns (`price`, `total_price`) use `DECIMAL(10, 2)` for exact two-decimal precision.

---

## 🗄️ Table Details

### 1. `users`
Stores all registered accounts (both attendees and organizers).

| Column | Type | Constraints |
| :--- | :--- | :--- |
| `id` | `SERIAL` | `PRIMARY KEY` |
| `name` | `VARCHAR(50)` | `NOT NULL` |
| `email` | `VARCHAR(100)` | `NOT NULL`, `UNIQUE` |
| `password` | `TEXT` | `NOT NULL` |
| `role` | `VARCHAR(20)` | `NOT NULL`, `DEFAULT 'attendee'`, `CHECK (role IN ('attendee', 'organizer'))` |
| `created_at` | `TIMESTAMPTZ` | `NOT NULL`, `DEFAULT now()` |
| `updated_at` | `TIMESTAMPTZ` | `NOT NULL`, `DEFAULT now()` (auto-refreshed on `UPDATE`) |

### 2. `events`
Stores events created by organizers, including schedule, capacity, and ticket price.

| Column | Type | Constraints |
| :--- | :--- | :--- |
| `id` | `SERIAL` | `PRIMARY KEY` |
| `title` | `VARCHAR(100)` | `NOT NULL` (non-unique; different events may share a title) |
| `description` | `TEXT` | `NOT NULL` |
| `category` | `VARCHAR(50)` | `NOT NULL` |
| `date` | `TIMESTAMPTZ` | `NOT NULL` |
| `location` | `TEXT` | `NOT NULL` |
| `total_seats` | `INTEGER` | `NOT NULL`, `CHECK (total_seats > 0)` |
| `available_seats` | `INTEGER` | `NOT NULL`, `CHECK (available_seats >= 0 AND available_seats <= total_seats)` |
| `price` | `DECIMAL(10, 2)` | `NOT NULL`, `CHECK (price >= 0)` |
| `organizer_id` | `INTEGER` | `NOT NULL`, `REFERENCES users(id)` |
| `created_at` | `TIMESTAMPTZ` | `NOT NULL`, `DEFAULT now()` |
| `updated_at` | `TIMESTAMPTZ` | `NOT NULL`, `DEFAULT now()` (auto-refreshed on `UPDATE`) |

### 3. `bookings`
Records ticket reservations, snapshotted totals, and booking statuses.

| Column | Type | Constraints |
| :--- | :--- | :--- |
| `id` | `SERIAL` | `PRIMARY KEY` |
| `event_id` | `INTEGER` | `NOT NULL`, `REFERENCES events(id)` |
| `attendee_id` | `INTEGER` | `NOT NULL`, `REFERENCES users(id)` |
| `tickets_booked` | `INTEGER` | `NOT NULL`, `CHECK (tickets_booked >= 1)` |
| `total_price` | `DECIMAL(10, 2)` | `NOT NULL`, `CHECK (total_price >= 0)` |
| `status` | `VARCHAR(20)` | `NOT NULL`, `DEFAULT 'confirmed'`, `CHECK (status IN ('confirmed', 'cancelled'))` |
| `created_at` | `TIMESTAMPTZ` | `NOT NULL`, `DEFAULT now()` |
| `updated_at` | `TIMESTAMPTZ` | `NOT NULL`, `DEFAULT now()` (auto-refreshed on `UPDATE`) |

---

## 🔗 Table Relationships

| Relationship | Forward | Reverse | Description |
| :--- | :---: | :---: | :--- |
| **User organizes events** | `1:N` | `N:1` | One organizer (`users.id`) can organize zero or more events (`events.organizer_id`). Each event belongs to exactly one organizer. |
| **User makes bookings** | `1:N` | `N:1` | One user (`users.id`) can make zero or more bookings (`bookings.attendee_id`). Each booking belongs to one user. |
| **Event receives bookings** | `1:N` | `N:1` | One event (`events.id`) can receive zero or more bookings (`bookings.event_id`). Each booking is for one event. |

- **Many-to-Many (`M:N`) Attendance:** A user can attend many events, and an event can have many attendees. This `M:N` attendance relationship is resolved through the `bookings` table using the last two `1:N` relationships (`users → bookings ← events`), kept completely separate from `events.organizer_id`.

---

## 🗺️ Entity Relationship Diagram (ERD)

![EventHive ERD](./drawSQL-image-export-2026-12-30.webp)

- **Viewable DrawSQL Diagram:** https://drawsql.app/teams/samiul-karim/diagrams/ph-apollo2-b8-module-17-assignment-3-eventhive

---

## 📊 Query Explanations (`queries.sql`)

### Query 1 · Booking History
- **What it does:** Lists every booking (both `confirmed` and `cancelled`) along with the attendee's name and event title, sorted by `booking_id` ascending.
- **How it works:** Uses `INNER JOIN` across `bookings`, `events`, and `users` (matching `bookings.event_id = events.id` and `bookings.attendee_id = users.id`) so every booking resolves its event and attendee details.

### Query 2 · Events with No Booking History
- **What it does:** Finds events that have never received any booking at all, sorted by `event_id` ascending.
- **How it works:** Uses `WHERE NOT EXISTS (SELECT 1 FROM bookings b WHERE b.event_id = e.id)` without filtering out `'cancelled'` rows. As a result, an event whose bookings were all cancelled still counts as having booking history and is excluded.

### Query 3 · Available Tech Events
- **What it does:** Finds `tech` events that still have at least one seat available and start on or after `2027-02-01 09:00:00+06` (Dhaka time), sorted by start time ascending and then `event_id` ascending.
- **How it works:** Uses `WHERE` with `AND` to combine `category = 'tech'`, `available_seats >= 1`, and `date >= '2027-02-01 09:00:00+06'` (a fixed `TIMESTAMPTZ` cutoff), followed by `ORDER BY date, events.id ASC`.

### Query 4 · Ticket Sales and Revenue
- **What it does:** Reports events with more than two confirmed bookings, showing confirmed booking count, total tickets sold, and total revenue, ordered by highest revenue first (ties broken by smaller `event_id`).
- **How it works:** Filters out cancelled bookings before grouping using `WHERE b.status = 'confirmed'`, groups by `e.id, e.title` (keeping different events with the same title separate), aggregates with `COUNT` and `SUM(b.tickets_booked)` / `SUM(b.total_price)`, and filters groups using `HAVING COUNT(b.id) > 2`.

---

## 🎥 Viva Video

1. **Question 1 — Primary Keys:** https://www.youtube.com/watch?v=gZtX4-cPEoM
2. **Question 2 — Foreign Keys:** https://www.youtube.com/watch?v=tYVOzQyXxyE
3. **Question 3 — Filtering (`WHERE` vs `HAVING`):** https://www.youtube.com/watch?v=z4Bpp7PwzJI
4. **Question 4 — Joins (`INNER JOIN` vs `LEFT JOIN`):** https://www.youtube.com/watch?v=8cxWG7U-2h4

---

## ✅ Conclusion

Designing **EventHive** reinforced how schema decisions directly shape SQL reporting accuracy. Separating the organizer foreign key (`events.organizer_id`) from the `bookings` junction table cleanly models both event ownership and `M:N` attendance, while preserving cancelled rows and snapshotting `total_price` ensures historical reports remain reliable even after ticket prices or seat counts change.
