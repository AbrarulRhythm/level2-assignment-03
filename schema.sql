CREATE TYPE user_role AS ENUM ('attendee', 'organizer');
CREATE TYPE booking_status AS ENUM ('confirmed', 'cancelled');

-- Create Users Table
CREATE TABLE users (
  id SERIAL PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  email VARCHAR(255) NOT NULL UNIQUE,
  password_hash TEXT NOT NULL,
  role user_role NOT NULL DEFAULT 'attendee',
  created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Create Events Table
CREATE TABLE events (
  id SERIAL PRIMARY KEY,
  title VARCHAR(255) NOT NULL,
  description TEXT NOT NULL,
  category VARCHAR(255) NOT NULL,
  date TIMESTAMPTZ NOT NULL,
  location TEXT NOT NULL,
  total_seats INT NOT NULL CHECK (total_seats > 0),
  available_seats INT NOT NULL CHECK (available_seats >= 0 AND available_seats <= total_seats),
  price DECIMAL(10, 2) NOT NULL CHECK (price >= 0),
  organizer_id INT NOT NULL REFERENCES users(id),
  created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Create Bookings Table
CREATE TABLE bookings (
  id SERIAL PRIMARY KEY,
  event_id INT NOT NULL REFERENCES events(id),
  attendee_id INT NOT NULL REFERENCES users(id),
  tickets_booked INT NOT NULL CHECK (tickets_booked > 0),
  total_price DECIMAL(10, 2) NOT NULL CHECK (total_price >= 0),
  status booking_status NOT NULL DEFAULT 'confirmed',
  created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- updated_at function
CREATE FUNCTION set_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
AS
$$
  BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
  END;
$$;

-- User Trigger
CREATE TRIGGER users_set_updated_at
BEFORE UPDATE 
ON users
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

-- Events Trigger
CREATE TRIGGER events_set_updated_at
BEFORE UPDATE
ON events
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

-- Bookings Trigger
CREATE TRIGGER set_bookings_updated_at
BEFORE UPDATE
ON bookings
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

-- prevent_self_booking
CREATE FUNCTION prevent_self_booking()
RETURNS TRIGGER
LANGUAGE plpgsql
AS
$$
  BEGIN
    IF EXISTS(
      SELECT 
        1
      FROM 
        events
      WHERE 
        id = NEW.event_id
      AND
        organizer_id = NEW.attendee_id
    ) THEN
      RAISE EXCEPTION 'An organizer cannot book tickets for their own event.';
    END IF;
    RETURN NEW;
  END;
$$;

-- Organizer Trigger
CREATE TRIGGER bookings_prevent_self_booking
BEFORE INSERT
ON bookings
FOR EACH ROW
EXECUTE FUNCTION prevent_self_booking();

-- Insert User
INSERT INTO users (id, name, email, password_hash, role)
VALUES 
  (1, 'Farah Ahmed', 'farah@example.com', '$2y$10$r.R4w8cxfN2s6DvMXL/Kke7.iLPmUeHWwspXppxKuOI/X97vLWkNq', 'organizer'),
  (2, 'Sami Khan', 'sami@example.com', '$2y$10$llOw4OXGa8o8SyjsPUumwOs5qm1TXhevkuKA5D7v3rxasLuZBF0FG', 'organizer'),
  (3, 'Nadia Islam', 'nadia@example.com', '$2y$10$jwSUz3GemSwvq0VPFLR5O.DdJiA0UXBh5Lq0py/OXz8jVgjm89J42', 'attendee'),
  (4, 'Arif Rahman', 'arif@example.com', '$2y$10$ZsYsdQOoi26dCOge9JzlAOUCD9mt7BKJG45rKSAikeDRw1iJJdO7m', 'attendee'),
  (5, 'Jui Roy', 'jui@example.com', '$2y$10$/0Tos9aGhI5DiD6dbmLFT.9zSxEjQc1LVOSf36gKd19eUXODC7GnS', 'attendee');

-- Insert Events
INSERT INTO events (id, title, description, category, date, location, total_seats, available_seats, price, organizer_id)
VALUES
  (101, 'SQL Bootcamp', 'Practice joins and grouping.', 'tech', '2027-02-12 10:00:00+06', 'Dhaka', 12, 6, 500.00, 1),
  (102, 'Acoustic Night', 'Live acoustic music.', 'music', '2027-02-08 18:00:00+06', 'Dhaka', 10, 5, 800.00, 2),
  (103, 'Git Workshop', 'Learn Git with a team.', 'tech', '2027-02-01 09:00:00+06', 'Online', 20, 20, 0.00, 1),
  (104, 'SQL Bootcamp', 'Explore relational databases.', 'tech', '2027-02-20 10:00:00+06', 'Chattogram', 6, 0, 350.00, 2),
  (105, 'Design Lab', 'Build a design system.', 'workshop', '2027-02-18 15:00:00+06', 'Khulna', 25, 25, 350.00, 1),
  (106, 'Cloud Basics', 'Learn cloud fundamentals.', 'tech', '2027-01-31 14:00:00+06', 'Online', 15, 15, 250.00, 2),
  (107, 'Photo Walk', 'Practice outdoor photography.', 'workshop', '2027-02-14 08:00:00+06', 'Sylhet', 10, 5, 600.00, 2);

-- Insert Bookings
INSERT INTO bookings (id, event_id, attendee_id, tickets_booked, total_price, status)
VALUES
  (1, 101, 3, 2, 1000.00, 'confirmed'),
  (2, 102, 4, 4, 3200.00, 'confirmed'),
  (3, 101, 2, 1, 500.00, 'confirmed'),
  (4, 104, 3, 1, 300.00, 'confirmed'),
  (5, 102, 3, 1, 800.00, 'cancelled'),
  (6, 101, 5, 3, 1500.00, 'confirmed'),
  (7, 104, 4, 2, 600.00, 'confirmed'),
  (8, 102, 1, 1, 800.00, 'confirmed'),
  (9, 104, 5, 1, 350.00, 'confirmed'),
  (10, 106, 4, 2, 500.00, 'cancelled'),
  (11, 104, 3, 2, 700.00, 'confirmed'),
  (12, 101, 4, 2, 1000.00, 'cancelled'),
  (13, 107, 3, 2, 1200.00, 'confirmed'),
  (14, 107, 5, 2, 1200.00, 'confirmed'),
  (15, 107, 1, 1, 600.00, 'confirmed');