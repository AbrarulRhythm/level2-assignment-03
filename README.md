# L2 A3 EventHive: Database Design & SQL Queries

## Project Overview

EventHive is a PostgreSQL database for an event and ticket booking platform. Organizers create events, and users (attendees or organizers) book tickets for them. One booking can cover several tickets, and cancelling a booking keeps the record in the booking history while releasing its seats.

## 🔗 Important Links

| Item              | Link                                                                |
| ----------------- | ------------------------------------------------------------------- |
| GitHub Repository | https://github.com/AbrarulRhythm/level2-assignment-03               |
| ERD               | https://drawsql.app/teams/abrarul-rhythm/diagrams/eventhive         |
| Viva Video        | https://youtube.com/playlist?list=PLFM3ANNl4GWI&si=xrl5BlaWQTvl6pm2 |

## Design Considerations

- The database has three tables: `users`, `events` and `bookings`.
- A user can book the same event more than once, and an event can be booked by many users.
- Roles and booking statuses use ENUM types (`user_role`, `booking_status`), so only the allowed values can be stored.
- A booking keeps its total price as it was at booking time. A later change to an event's ticket price does not change old bookings.
- Available seats always stay between zero and the total number of seats.
- Cancelled bookings stay in the history, but they are excluded from ticket sales and revenue.
- Passwords are stored as hashes (`password_hash`), never as plain text.
- Every table has `created_at` and `updated_at` timestamps. `created_at` fills in automatically, and a trigger refreshes `updated_at` whenever a row changes.
- SQL keywords are written in UPPERCASE and every table has a short alias to keep the queries readable.

## Database Tables

### Users Table

Stores the people who use the platform.

Attributes:

- `id` (Primary Key, auto-generated)
- `name` (required)
- `email` (unique, required)
- `password_hash` (required, hashed)
- `role` (attendee or organizer, default attendee)
- `created_at`, `updated_at`

### Events Table

Stores the events run by organizers.

Attributes:

- `id` (Primary Key, auto-generated)
- `title` (required, not unique because different events can share a title)
- `description` (required)
- `category` (required)
- `date` (required, date and time with time zone)
- `location` (required)
- `total_seats` (greater than 0)
- `available_seats` (between 0 and `total_seats`)
- `price` (0 or more, two decimal places)
- `organizer_id` (Foreign Key referencing Users)
- `created_at`, `updated_at`

### Bookings Table

Stores every booking a user makes for an event. It links users and events.

Attributes:

- `id` (Primary Key, auto-generated)
- `event_id` (Foreign Key referencing Events)
- `attendee_id` (Foreign Key referencing Users)
- `tickets_booked` (at least 1)
- `total_price` (0 or more, fixed at booking time)
- `status` (confirmed or cancelled, default confirmed)
- `created_at`, `updated_at`

## Table Relationships

| Relationship     | Forward | Reverse | Meaning                                                                                                                                                                       |
| ---------------- | ------- | ------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| User → Events    | 1:N     | N:1     | An organizer can run zero or more events. Each event has one organizer (`events.organizer_id`).                                                                               |
| User → Bookings  | 1:N     | N:1     | A user can make zero or more bookings. Each booking belongs to one user (`bookings.attendee_id`).                                                                             |
| Event → Bookings | 1:N     | N:1     | An event can receive zero or more bookings. Each booking is for one event (`bookings.event_id`).                                                                              |
| Users ↔ Events   | M:N     | M:N     | A user can attend many events and an event can have many attendees. The `bookings` table sits in the middle and holds the extra data such as tickets, total price and status. |

## ERD

https://drawsql.app/teams/abrarul-rhythm/diagrams/eventhive

## queries.sql Explanation

All four queries are written in the `queries.sql` file, in order, and each one is labelled with a comment.

### Query 1: INNER JOIN

Requirement:
Show every booking with the attendee's name and the event's title, ordered by booking ID.

Explanation:
The `bookings` table is joined to `users` through `attendee_id` and to `events` through `event_id`, both with `INNER JOIN`.
Every booking has a valid user and a valid event because of the foreign keys, so no booking is lost.
Confirmed and cancelled bookings both appear, and `ORDER BY` booking ID gives the required order.

### Query 2: NOT EXISTS

Requirement:
Find events that have never received a booking.

Explanation:
For each event, the inner `SELECT` looks for any row in `bookings` that points to it.
`NOT EXISTS` keeps the event only when that search finds nothing.
There is no status condition inside, so an event with only cancelled bookings still has history and is not listed.

### Query 3: WHERE

Requirement:
List tech events that still have a free seat and start on or after 2027-02-01 09:00 in Dhaka.

Explanation:
Three conditions are joined with `AND`: the category is `tech`, `available_seats` is above zero, and the date is on or after `2027-02-01 09:00:00+06` (the cutoff itself is included, so `>=` is used).
The `+06` offset keeps the cutoff in Dhaka time whatever the session time zone is.
The result is sorted by start time, then by event ID.

### Query 4: GROUP BY and HAVING

Requirement:
Find events with more than two confirmed bookings and show their confirmed bookings, tickets sold and revenue.

Explanation:
`WHERE` removes cancelled bookings before the grouping happens, because `WHERE` filters rows.
`GROUP BY` event ID and title makes one group per event, which keeps two events with the same title separate.
`HAVING COUNT(*) > 2` then removes small groups, because `HAVING` filters groups after `COUNT` and `SUM` are calculated.
The result is sorted by revenue (highest first), then by event ID.

## Key Features

- Clean three-table design with proper keys and constraints
- Booking total stored at booking time
- Use of INNER JOIN, NOT EXISTS, WHERE, GROUP BY, HAVING, COUNT and SUM
- Queries tested in PostgreSQL against the sample dataset (5 users, 7 events, 15 bookings)

## Files

- `queries.sql`: the four SQL reports
    1. Booking history (`INNER JOIN` across all three tables)
    2. Events with no booking history (`NOT EXISTS`)
    3. Available tech events (`WHERE`, `AND`, `ORDER BY`)
    4. Ticket sales and revenue (`GROUP BY`, `HAVING`, `COUNT`, `SUM`)
- `schema.sql`: table definitions, triggers, and sample data (run this first, then `queries.sql`)

## Viva Video

https://youtube.com/playlist?list=PLFM3ANNl4GWI&si=xrl5BlaWQTvl6pm2

## Conclusion

EventHive shows how an event booking platform can be modelled with three related tables and queried with joins, existence checks, filters and grouped reports.
