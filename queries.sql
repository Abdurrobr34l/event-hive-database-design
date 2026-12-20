-- Event Hive · queries.sql
-- Database: PostgreSQL
-- Tables used: users, events, bookings

-- Query 1 · BOOKING HISTORY
-- Return the booking ID, attendee’s name, event ID, event title, ticket quantity, original booking total, and status for every booking. 
-- Include cancelled bookings and order by booking ID from lowest to highest.
-- Required columns: booking_id, attendee_name, event_id, event_title, tickets_booked, total_price, status
-- Use INNER JOIN across all three tables.
select
  bookings.id as booking_id,
  users.name as attendee_name,
  events.id as event_id,
  events.title as event_title,
  bookings.tickets_booked as tickets_booked,
  bookings.total_price as total_price,
  bookings.status as status
from
  bookings
  inner join events on events.id = bookings.event_id
  inner join users on users.id = bookings.attendee_id
order by
  booking_id asc;
  
  -- Query 2 · EVENTS WITH NO BOOKING HISTORY
  -- Find events that have never received a booking. An event with only cancelled bookings still has booking history.
  -- Return the event ID, title, and category in ascending event ID order.
  -- Required columns: event_id, title, category
  -- Use NOT EXISTS.
select
  events.id as event_id,
  title,
  category
from
  events
  where not exists (select 1 from bookings where bookings.event_id = events.id)
  order by event_id asc;

-- Query 3 · AVAILABLE TECH EVENTS
-- Find events in the tech category that have at least one available seat and start on or after 1 February 2027 at 09:00 in Dhaka (2027-02-01 09:00:00+06).
-- Use this fixed cutoff even if you run the query on another day.
-- Return the event ID, title, available seats, and price.
-- Sort by start time, then event ID, both ascending.
-- Required columns: event_id, title, available_seats, price
-- Use WHERE, AND, and ORDER BY.
select 
  events.id as event_id,
  title,
  available_seats,
  price
  from events
where category='tech' and available_seats > 0 and events.date >= '2027-02-01 09:00:00+06'
order by date asc, event_id asc;

-- Query 4 · TICKET SALES AND REVENUE
-- Report only events with more than two confirmed bookings.
-- For each qualifying event, show its ID, title, number of confirmed bookings, total tickets sold, and revenue from confirmed bookings.
-- Keep events with the same title separate. Show the highest revenue first.
-- If two events have the same revenue, show the smaller event ID first.
-- Required columns: event_id, title, confirmed_bookings, tickets_sold, revenue
-- Use WHERE, GROUP BY, HAVING, COUNT, and SUM.
select 
  events.id as event_id,
  title,
  count(bookings.tickets_booked) as confirmed_bookings,
  SUM(bookings.tickets_booked) as tickets_sold,
  sum(bookings.total_price) as revenue
from events
inner join bookings on bookings.event_id = events.id
where bookings.status = 'confirmed'
group by events.id, title
having count(bookings.tickets_booked) > 2
order by revenue desc, event_id asc;