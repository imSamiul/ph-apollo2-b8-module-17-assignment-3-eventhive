-- create users table
CREATE TABLE users (
    id serial PRIMARY KEY,
    name VARCHAR (50) NOT NULL,
    email VARCHAR (100) NOT NULL UNIQUE,
    PASSWORD TEXT NOT NULL,
    ROLE VARCHAR (20) NOT NULL DEFAULT 'attendee' CHECK (ROLE IN ('attendee', 'organizer')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- create events table
CREATE TABLE events (
    id serial NOT NULL PRIMARY KEY,
    title VARCHAR (100) NOT NULL,
    description TEXT NOT NULL,
    category VARCHAR (50) NOT NULL,
    date TIMESTAMPTZ NOT NULL,
    location TEXT NOT NULL,
    total_seats INTEGER NOT NULL CHECK (total_seats > 0),
    available_seats INTEGER NOT NULL CHECK (available_seats >= 0 AND available_seats <= total_seats),
    price DECIMAL(10, 2) NOT NULL CHECK (price >= 0),
    organizer_id INTEGER REFERENCES users(id) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- create bookings table
CREATE TABLE bookings (
    id serial PRIMARY KEY,
    event_id INTEGER REFERENCES events(id) NOT NULL,
    attendee_id INTEGER REFERENCES users(id) NOT NULL,
    tickets_booked INTEGER NOT NULL CHECK (tickets_booked >= 1),
    total_price DECIMAL(10, 2) NOT NULL CHECK (total_price >= 0),
    status VARCHAR (20) NOT NULL DEFAULT 'confirmed' CHECK (status IN ('confirmed', 'cancelled')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- create trigger function to update updated_at column on update
CREATE FUNCTION set_updated_at() RETURNS TRIGGER LANGUAGE plpgsql AS $$
begin
    NEW.updated_at = now();
    return NEW;
end;
$$;

-- create trigger for users, events, and bookings tables to update updated_at column on update
CREATE TRIGGER set_updated_at_trigger BEFORE UPDATE ON users FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER set_updated_at_trigger BEFORE UPDATE ON events FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER set_updated_at_trigger BEFORE UPDATE ON bookings FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- create trigger function to handle booking cancellation and update available seats in events table
CREATE FUNCTION handle_booking_cancel() RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
    UPDATE
        events
    SET
        available_seats = available_seats + old.tickets_booked
    WHERE
        id = old.event_id

    AND old.status = 'confirmed'
    AND new.status = 'cancelled';

RETURN new;

END;

$$;

-- create trigger to handle booking cancellation and update available seats in events table
CREATE TRIGGER trg_booking_cancel AFTER UPDATE ON bookings FOR EACH ROW EXECUTE FUNCTION handle_booking_cancel();
