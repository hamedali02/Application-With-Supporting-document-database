-- ============================================================
-- DATABASE MANAGEMENT ASSESSMENT 2
-- Historical STEM Figures Database
-- 3rd Normal Form (3NF) Implementation
-- ============================================================

DROP DATABASE IF EXISTS historical_stem;
CREATE DATABASE historical_stem;
USE historical_stem;

-- ============================================================
-- SECTION 1: CORE LOOKUP TABLES
-- ============================================================

CREATE TABLE country (
    country_id   INT          NOT NULL AUTO_INCREMENT,
    country_name VARCHAR(100) NOT NULL,
    PRIMARY KEY (country_id),
    UNIQUE KEY uq_country_name (country_name)
);

CREATE TABLE field (
    field_id   INT          NOT NULL AUTO_INCREMENT,
    field_name VARCHAR(100) NOT NULL,
    PRIMARY KEY (field_id),
    UNIQUE KEY uq_field_name (field_name)
);

CREATE TABLE organisation (
    org_id   INT          NOT NULL AUTO_INCREMENT,
    org_name VARCHAR(100) NOT NULL,
    PRIMARY KEY (org_id),
    UNIQUE KEY uq_org_name (org_name)
);

-- ============================================================
-- SECTION 2: MAIN ENTITIES
-- ============================================================

CREATE TABLE historical_figure (
    figure_id   INT          NOT NULL AUTO_INCREMENT,
    full_name   VARCHAR(255) NOT NULL,
    birth_year  INT,
    death_year  INT,
    biography   TEXT,
    country_id  INT,
    PRIMARY KEY (figure_id),
    FOREIGN KEY (country_id) REFERENCES country(country_id)
);

CREATE TABLE speaker (
    speaker_id  INT          NOT NULL AUTO_INCREMENT,
    first_name  VARCHAR(100) NOT NULL,
    last_name   VARCHAR(100) NOT NULL,
    expertise   VARCHAR(255),
    PRIMARY KEY (speaker_id)
);

-- ============================================================
-- SECTION 3: JUNCTION TABLES (Many-to-Many)
-- ============================================================

CREATE TABLE figure_field (
    figure_id INT NOT NULL,
    field_id  INT NOT NULL,
    PRIMARY KEY (figure_id, field_id),
    FOREIGN KEY (figure_id) REFERENCES historical_figure(figure_id),
    FOREIGN KEY (field_id)  REFERENCES field(field_id)
);

CREATE TABLE figure_organisation (
    figure_id INT NOT NULL,
    org_id    INT NOT NULL,
    PRIMARY KEY (figure_id, org_id),
    FOREIGN KEY (figure_id) REFERENCES historical_figure(figure_id),
    FOREIGN KEY (org_id)    REFERENCES organisation(org_id)
);

-- ============================================================
-- SECTION 4: BOOKING / EVENTS SCHEMA
-- ============================================================

CREATE TABLE room_type (
    room_type_id   INT         NOT NULL AUTO_INCREMENT,
    room_type_name VARCHAR(50) NOT NULL,
    PRIMARY KEY (room_type_id)
);

CREATE TABLE room (
    room_id      INT          NOT NULL AUTO_INCREMENT,
    room_name    VARCHAR(100) NOT NULL,
    capacity     INT          NOT NULL,
    room_type_id INT,
    PRIMARY KEY (room_id),
    FOREIGN KEY (room_type_id) REFERENCES room_type(room_type_id)
);

CREATE TABLE event (
    event_id        INT          NOT NULL AUTO_INCREMENT,
    event_title     VARCHAR(255) NOT NULL,
    event_date      DATE,
    ticket_required TINYINT(1)   DEFAULT 0,
    ticket_price    DECIMAL(10,2) DEFAULT 0.00,
    PRIMARY KEY (event_id)
);

CREATE TABLE event_room (
    event_id INT NOT NULL,
    room_id  INT NOT NULL,
    PRIMARY KEY (event_id, room_id),
    FOREIGN KEY (event_id) REFERENCES event(event_id),
    FOREIGN KEY (room_id)  REFERENCES room(room_id)
);

CREATE TABLE event_speaker (
    event_id   INT NOT NULL,
    speaker_id INT NOT NULL,
    PRIMARY KEY (event_id, speaker_id),
    FOREIGN KEY (event_id)   REFERENCES event(event_id),
    FOREIGN KEY (speaker_id) REFERENCES speaker(speaker_id)
);

CREATE TABLE event_figure (
    event_id  INT NOT NULL,
    figure_id INT NOT NULL,
    PRIMARY KEY (event_id, figure_id),
    FOREIGN KEY (event_id)  REFERENCES event(event_id),
    FOREIGN KEY (figure_id) REFERENCES historical_figure(figure_id)
);

CREATE TABLE booking (
    booking_id    INT          NOT NULL AUTO_INCREMENT,
    event_id      INT          NOT NULL,
    attendee_name VARCHAR(255) NOT NULL,
    seats_booked  INT          DEFAULT 1,
    PRIMARY KEY (booking_id),
    FOREIGN KEY (event_id) REFERENCES event(event_id)
);

-- ============================================================
-- SECTION 5: DATA INSERTION (Sample Data)
-- ============================================================

INSERT INTO room_type (room_type_name) VALUES ('Lecture Room'), ('Event Room');

INSERT INTO country (country_name) VALUES ('United Kingdom'), ('Poland'), ('USA'), ('France');

INSERT INTO field (field_name) VALUES ('Mathematics'), ('Physics'), ('Computing'), ('Astronomy');

-- Add more inserts here as needed for your specific 10 queries...

-- ============================================================
-- SECTION 6: STORED PROCEDURES
-- ============================================================

DELIMITER //

CREATE PROCEDURE sp_get_event_details(IN p_event_id INT)
BEGIN
    SELECT e.event_title, r.room_name, s.last_name AS speaker, hf.full_name AS topic
    FROM event e
    JOIN event_room er    ON e.event_id = er.event_id
    JOIN room r           ON er.room_id = r.room_id
    JOIN event_speaker es ON e.event_id = es.event_id
    JOIN speaker s        ON es.speaker_id = s.speaker_id
    JOIN event_figure ef  ON e.event_id = ef.event_id
    JOIN historical_figure hf ON ef.figure_id = hf.figure_id
    WHERE e.event_id = p_event_id;
END //

DELIMITER ;

-- ============================================================
-- SECTION 7: THE 10 QUERIES
-- ============================================================

-- Query 4: Update Mary Jackson death year
UPDATE historical_figure SET death_year = 2005 WHERE full_name = 'Mary Jackson';

-- (Add the other 9 queries from your script here)

-- ============================================================
-- END OF SCRIPT
-- ============================================================S