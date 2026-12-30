-- Active: 1798054200063@@127.0.0.1@5432@school
-- Query 1. Booking history
SELECT
    b.id AS booking_id,
    u.name AS attendee_name,
    b.event_id AS event_id,
    e.title AS event_title,
    b.tickets_booked AS tickets_booked,
    b.total_price AS total_price,
    b.status AS status
FROM
    bookings AS b
    INNER JOIN events AS e ON e.id = b.event_id
    INNER JOIN users AS u ON u.id = b.attendee_id
ORDER BY b.id ASC;

-- Query 2: Events WITH NO booking history
SELECT e.id AS event_id, e.title AS title, e.category AS category
FROM events e
WHERE
    NOT EXISTS (
        SELECT 1
        FROM bookings b
        WHERE
            b.event_id = e.id
    )
ORDER BY e.id ASC;

-- Query 3: Available tech events
SELECT
    events.id AS event_id,
    title,
    available_seats,
    price
FROM events
WHERE
    category = 'tech'
    AND available_seats >= 1
    AND date >= '2027-02-01 09:00:00+06'
ORDER BY date, events.id ASC;

-- Query 4: Ticket sales AND revenue
SELECT
    e.id AS event_id,
    e.title AS title,
    count(e.id) AS confirmed_bookings,
    sum(b.tickets_booked) AS tickets_sold,
    sum(b.total_price) AS revenue
FROM bookings AS b
    JOIN events e ON e.id = b.event_id
WHERE
    b.status = 'confirmed'
GROUP BY
    e.id,
    e.title
HAVING
    count(b.id) > 2
ORDER BY revenue DESC, e.id ASC;
