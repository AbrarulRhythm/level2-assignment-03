# L2 A3 EventHive: Database Design & SQL Queries

EventHive is a PostgreSQL database for an event and ticket booking platform. Organizers create events, and users (attendees or organizers) book tickets for them. One booking can cover several tickets, and cancelling a booking keeps the record in the booking history while releasing its seats.

## 🔗 Important Links

| Item                               | Link                                                        |
| ---------------------------------- | ----------------------------------------------------------- |
| GitHub Repository                  | https://github.com/AbrarulRhythm/level2-assignment-03       |
| ERD                                | https://drawsql.app/teams/abrarul-rhythm/diagrams/eventhive |
| Interview Video 1 (RBAC)           | https://youtu.be/vTc3f7fBDz4?si=cZXZ_fKunekrr-LU            |
| Interview Video 2 (Error Handling) | https://youtu.be/47-BSqUaVlM?si=PmmvHNp1Mk5CjZNH            |
| Interview Video 2 (Error Handling) | https://youtu.be/47-BSqUaVlM?si=PmmvHNp1Mk5CjZNH            |
| Interview Video 2 (Error Handling) | https://youtu.be/47-BSqUaVlM?si=PmmvHNp1Mk5CjZNH            |

## Tables

| Table      | Purpose                                                                                                                           |
| ---------- | --------------------------------------------------------------------------------------------------------------------------------- |
| `users`    | Accounts with a name, unique email, hashed password, and a role (`attendee` by default, or `organizer`)                           |
| `events`   | Events with title, description, category, date, location, seat counts, ticket price, and the organizer who runs them              |
| `bookings` | A user's booking for an event, with the number of tickets, the total price, and a status (`confirmed` by default, or `cancelled`) |

All three tables have an `id` primary key and automatically populated `created_at` and `updated_at` timestamps. `updated_at` is refreshed by a trigger whenever a row changes.

## Relationships

| Relationship            | Forward | Reverse | Foreign key                         |
| ----------------------- | ------- | ------- | ----------------------------------- |
| User organizes events   | 1:N     | N:1     | `events.organizer_id` → `users.id`  |
| User makes bookings     | 1:N     | N:1     | `bookings.attendee_id` → `users.id` |
| Event receives bookings | 1:N     | N:1     | `bookings.event_id` → `events.id`   |

Attendance is a many-to-many (M:N) relationship between users and events. It is implemented through the `bookings` table, which combines the two 1:N relationships above, so no separate junction table is needed. The organizer relationship is separate from attendance.

## Design notes

- **Constraints:** `total_seats` must be positive, `available_seats` must stay between 0 and `total_seats`, `price` cannot be negative, and `tickets_booked` must be at least 1.
- **Prices:** Money values use `DECIMAL(10,2)`.
- **Price at booking time:** `bookings.total_price` stores the total at the time of booking (tickets × price then). Later price changes in `events` do not change earlier bookings.
- **Booking history:** Cancelled bookings stay in the table with status `cancelled`. Reports about ticket sales and revenue count only confirmed bookings.
- **Repeat bookings:** A user can book the same event more than once, so there is no unique constraint on (`event_id`, `attendee_id`).

## Files

- `queries.sql`: the four SQL reports
    1. Booking history (`INNER JOIN` across all three tables)
    2. Events with no booking history (`NOT EXISTS`)
    3. Available tech events (`WHERE`, `AND`, `ORDER BY`)
    4. Ticket sales and revenue (`GROUP BY`, `HAVING`, `COUNT`, `SUM`)
- `schema.sql`: table definitions, triggers, and sample data (run this first, then `queries.sql`)

## ERD

https://drawsql.app/teams/abrarul-rhythm/diagrams/eventhive
