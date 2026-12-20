# EventHive Event Management and Ticket Booking System

Demo submission for the EventHive PostgreSQL database assignment.

## Project Overview

EventHive is a PostgreSQL database project for an event management and ticket booking system.

It stores users, events and bookings, and answers practical questions such as which bookings have been made, which events have never received a booking, which tech events still have available seats, and how many tickets have been sold for each event.

The project demonstrates relational database design (primary keys, foreign keys and constraints) together with four core SQL query types: joins, existence checks, filtering and grouping.

## Design Considerations

The database has three tables: users, events and bookings.

One user can organize multiple events, and each event belongs to one organizer.

Both attendees and organizers can book events. However, an organizer cannot book their own event.

One user can book the same event more than once, and one event can have bookings from many users.

Roles and booking statuses use CHECK constraints instead of ENUM types, so the allowed values are easy to change later.

A booking keeps its total price as it was at the time of booking. A later change to an event's ticket price does not change existing bookings.

The number of available seats decreases when a booking is confirmed and increases when a confirmed booking is cancelled. Available seats always stay between zero and the total number of seats.

Passwords are stored as hashes, never as plain text.

Every table has created_at and updated_at timestamps that fill in automatically. The updated_at value changes whenever a row is updated.

## Database Tables

### Users Table

Stores the people who use the system.

**Attributes:**

- id (Primary Key, auto-generated)
- name (required)
- email (Unique, required)
- password (required, hashed)
- role (attendee or organizer, default attendee)
- created_at, updated_at

### Events Table

Stores the events created by organizers.

**Attributes:**

- id (Primary Key, auto-generated)
- title (required, not unique because different events can share a title)
- description (required)
- category (required)
- date (required, date and time with time zone)
- location (required)
- total_seats (greater than 0)
- available_seats (between 0 and total_seats)
- price (0 or more, two decimal places)
- organizer_id (Foreign Key referencing Users)
- created_at, updated_at

### Bookings Table

Stores every ticket booking. It connects users and events.

**Attributes:**

- id (Primary Key, auto-generated)
- event_id (Foreign Key referencing Events)
- attendee_id (Foreign Key referencing Users)
- tickets_booked (at least 1)
- total_price (0 or more, fixed at booking time)
- status (confirmed or cancelled, default confirmed)
- created_at, updated_at

## Table Relationships

| Relationship | Forward | Reverse | Meaning |
|---|---|---|---|
| User → Events | 1:N | N:1 | A user can organize zero or more events. Each event belongs to one organizer. |
| User → Bookings | 1:N | N:1 | A user can have zero or more bookings. Each booking belongs to one user. |
| Events → Bookings | 1:N | N:1 | An event can have zero or more bookings. Each booking is for one event. |
| Users ↔ Events | M:N | M:N | A user can book many events, and an event can be booked by many users. The bookings table sits in the middle and holds extra data such as ticket quantity, status and total price. |

## ERD

[EventHive Database ERD](https://drawsql.app/teams/abdur-rob/diagrams/event-hive-erd)

## queries.sql Explanation

All four queries are written in the queries.sql file, in order, and each one is labelled with a comment.

### Query 1: INNER JOIN

**Requirement:**

Show every booking with the attendee's name and event title, including cancelled bookings, ordered by booking ID from lowest to highest.

**Explanation:**

The bookings table is joined to users through attendee_id and to events through event_id, both with INNER JOIN.

Every booking has a valid user and event because of the foreign keys, so no booking is lost.

Both confirmed and cancelled bookings appear, and ORDER BY booking ID gives the required order.

### Query 2: NOT EXISTS

**Requirement:**

Find events that have never received a booking.

**Explanation:**

For each event, the inner SELECT looks for any row in bookings that points to it.

NOT EXISTS keeps an event only when that search finds nothing.

An event whose only booking was cancelled still has booking history, so it is not listed.

### Query 3: WHERE

**Requirement:**

List tech events that have at least one available seat and start on or after 1 February 2027 at 09:00 in Dhaka.

**Explanation:**

Three conditions are joined with AND: the category is tech, available_seats is above zero, and the event date is on or after the fixed cutoff.

Events with no available seats or dates before the cutoff are filtered out.

The result is sorted by event date, then by event ID.

### Query 4: GROUP BY and HAVING

**Requirement:**

Find events with more than two confirmed bookings and show the number of confirmed bookings, total tickets sold and revenue earned from them.

**Explanation:**

WHERE removes cancelled bookings before the grouping happens, because WHERE filters rows.

GROUP BY event ID and title makes one group per event, which keeps two events with the same title separate.

COUNT calculates the number of confirmed bookings, and SUM calculates the total tickets sold and revenue.

HAVING then removes groups with two or fewer confirmed bookings, because HAVING filters groups after COUNT and SUM are calculated.

The result is sorted by revenue (highest first), then by event ID.

## Key Features

- Clean three-table design with proper primary keys, foreign keys and constraints
- Separate organizer and attendee roles
- Prevention of organizers booking their own events
- Booking price snapshot stored at booking time
- Automatic seat availability updates when bookings are confirmed or cancelled
- Automatic created_at and updated_at timestamps
- Use of INNER JOIN, NOT EXISTS, WHERE, GROUP BY, HAVING, COUNT and SUM
- Queries tested in PostgreSQL against a sample dataset (5 users, 7 events, 15 bookings)

## Viva Video

[Viva Video](https://drive.google.com/drive/folders/1yCR327XA2vjtyqStiKjk_gBG9fGFJ6z0?usp=sharing)

## Conclusion

EventHive shows how an event management and ticket booking system can be modelled using three related PostgreSQL tables and queried with joins, existence checks, filters and grouped reports. It also demonstrates how database constraints, functions and triggers can maintain booking rules, ticket prices and seat availability.