-- loads sample data into an empty library database
BEGIN;

SELECT pg_advisory_xact_lock(447, 5);

DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM library.membership_type)
        OR EXISTS (SELECT 1 FROM library.client)
        OR EXISTS (SELECT 1 FROM library.library_item)
        OR EXISTS (SELECT 1 FROM library.loan)
        OR EXISTS (SELECT 1 FROM library.reservation)
        OR EXISTS (SELECT 1 FROM library.late_fee)
        OR EXISTS (SELECT 1 FROM library.notification)
    THEN
        RAISE EXCEPTION 'Seed requires an empty library database.';
    END IF;
END;
$$;


CREATE TEMP TABLE seed_loans (
    seed_number INTEGER PRIMARY KEY,
    loan_id INTEGER
) ON COMMIT DROP;


CREATE TEMP TABLE seed_reservations (
    seed_number INTEGER PRIMARY KEY,
    reservation_id INTEGER
) ON COMMIT DROP;


CREATE TEMP TABLE seed_memberships (
    name TEXT PRIMARY KEY,
    membership_type_id INTEGER
) ON COMMIT DROP;

CREATE TEMP TABLE seed_clients (
    seed_number INTEGER PRIMARY KEY,
    client_id INTEGER
) ON COMMIT DROP;

CREATE TEMP TABLE seed_items (
    seed_number INTEGER PRIMARY KEY,
    item_id INTEGER
) ON COMMIT DROP;


WITH new_membership AS (
    INSERT INTO library.membership_type
        (name, borrowing_limit, daily_late_fee_rate)
    VALUES ('Standard', 5, 0.25)
    RETURNING membership_type_id
)
INSERT INTO seed_memberships (name, membership_type_id)
SELECT 'Standard', membership_type_id
FROM new_membership;


WITH new_membership AS (
    INSERT INTO library.membership_type
        (name, borrowing_limit, daily_late_fee_rate)
    VALUES ('Premium', 10, 0.1)
    RETURNING membership_type_id
)
INSERT INTO seed_memberships (name, membership_type_id)
SELECT 'Premium', membership_type_id
FROM new_membership;


WITH new_membership AS (
    INSERT INTO library.membership_type
        (name, borrowing_limit, daily_late_fee_rate)
    VALUES ('Student', 3, 0.15)
    RETURNING membership_type_id
)
INSERT INTO seed_memberships (name, membership_type_id)
SELECT 'Student', membership_type_id
FROM new_membership;


WITH new_client AS (
    INSERT INTO library.client
        (first_name, last_name, phone_number,
        membership_type_id, account_status)
    VALUES (
        'David',
        'Smith',
        '785-555-0100',
        (SELECT membership_type_id FROM seed_memberships
        WHERE name = 'Student'),
        'active'
    )
    RETURNING client_id
)
INSERT INTO seed_clients (seed_number, client_id)
SELECT 1, client_id
FROM new_client;


WITH new_client AS (
    INSERT INTO library.client
        (first_name, last_name, phone_number,
        membership_type_id, account_status)
    VALUES (
        'Isabella',
        'Davis',
        '785-555-0101',
        (SELECT membership_type_id FROM seed_memberships
        WHERE name = 'Standard'),
        'active'
    )
    RETURNING client_id
)
INSERT INTO seed_clients (seed_number, client_id)
SELECT 2, client_id
FROM new_client;


WITH new_client AS (
    INSERT INTO library.client
        (first_name, last_name, phone_number,
        membership_type_id, account_status)
    VALUES (
        'Alex',
        'Brown',
        '785-555-0102',
        (SELECT membership_type_id FROM seed_memberships
        WHERE name = 'Student'),
        'active'
    )
    RETURNING client_id
)
INSERT INTO seed_clients (seed_number, client_id)
SELECT 3, client_id
FROM new_client;


WITH new_client AS (
    INSERT INTO library.client
        (first_name, last_name, phone_number,
        membership_type_id, account_status)
    VALUES (
        'Grace',
        'Williams',
        '785-555-0103',
        (SELECT membership_type_id FROM seed_memberships
        WHERE name = 'Student'),
        'active'
    )
    RETURNING client_id
)
INSERT INTO seed_clients (seed_number, client_id)
SELECT 4, client_id
FROM new_client;


WITH new_client AS (
    INSERT INTO library.client
        (first_name, last_name, phone_number,
        membership_type_id, account_status)
    VALUES (
        'Noah',
        'Johnson',
        '785-555-0104',
        (SELECT membership_type_id FROM seed_memberships
        WHERE name = 'Standard'),
        'active'
    )
    RETURNING client_id
)
INSERT INTO seed_clients (seed_number, client_id)
SELECT 5, client_id
FROM new_client;


WITH new_client AS (
    INSERT INTO library.client
        (first_name, last_name, phone_number,
        membership_type_id, account_status)
    VALUES (
        'Daniel',
        'Miller',
        '785-555-0105',
        (SELECT membership_type_id FROM seed_memberships
        WHERE name = 'Standard'),
        'active'
    )
    RETURNING client_id
)
INSERT INTO seed_clients (seed_number, client_id)
SELECT 6, client_id
FROM new_client;


WITH new_client AS (
    INSERT INTO library.client
        (first_name, last_name, phone_number,
        membership_type_id, account_status)
    VALUES (
        'Sarah',
        'Hall',
        '785-555-0106',
        (SELECT membership_type_id FROM seed_memberships
        WHERE name = 'Standard'),
        'active'
    )
    RETURNING client_id
)
INSERT INTO seed_clients (seed_number, client_id)
SELECT 7, client_id
FROM new_client;


WITH new_client AS (
    INSERT INTO library.client
        (first_name, last_name, phone_number,
        membership_type_id, account_status)
    VALUES (
        'Grace',
        'Miller',
        '785-555-0107',
        (SELECT membership_type_id FROM seed_memberships
        WHERE name = 'Student'),
        'active'
    )
    RETURNING client_id
)
INSERT INTO seed_clients (seed_number, client_id)
SELECT 8, client_id
FROM new_client;


WITH new_client AS (
    INSERT INTO library.client
        (first_name, last_name, phone_number,
        membership_type_id, account_status)
    VALUES (
        'Grace',
        'Martin',
        '785-555-0108',
        (SELECT membership_type_id FROM seed_memberships
        WHERE name = 'Standard'),
        'active'
    )
    RETURNING client_id
)
INSERT INTO seed_clients (seed_number, client_id)
SELECT 9, client_id
FROM new_client;


WITH new_client AS (
    INSERT INTO library.client
        (first_name, last_name, phone_number,
        membership_type_id, account_status)
    VALUES (
        'Liam',
        'Walker',
        '785-555-0109',
        (SELECT membership_type_id FROM seed_memberships
        WHERE name = 'Premium'),
        'active'
    )
    RETURNING client_id
)
INSERT INTO seed_clients (seed_number, client_id)
SELECT 10, client_id
FROM new_client;


WITH new_client AS (
    INSERT INTO library.client
        (first_name, last_name, phone_number,
        membership_type_id, account_status)
    VALUES (
        'James',
        'Garcia',
        '785-555-0110',
        (SELECT membership_type_id FROM seed_memberships
        WHERE name = 'Student'),
        'active'
    )
    RETURNING client_id
)
INSERT INTO seed_clients (seed_number, client_id)
SELECT 11, client_id
FROM new_client;


WITH new_client AS (
    INSERT INTO library.client
        (first_name, last_name, phone_number,
        membership_type_id, account_status)
    VALUES (
        'Noah',
        'Thomas',
        '785-555-0111',
        (SELECT membership_type_id FROM seed_memberships
        WHERE name = 'Premium'),
        'active'
    )
    RETURNING client_id
)
INSERT INTO seed_clients (seed_number, client_id)
SELECT 12, client_id
FROM new_client;


WITH new_client AS (
    INSERT INTO library.client
        (first_name, last_name, phone_number,
        membership_type_id, account_status)
    VALUES (
        'Alex',
        'Miller',
        '785-555-0112',
        (SELECT membership_type_id FROM seed_memberships
        WHERE name = 'Premium'),
        'active'
    )
    RETURNING client_id
)
INSERT INTO seed_clients (seed_number, client_id)
SELECT 13, client_id
FROM new_client;


WITH new_client AS (
    INSERT INTO library.client
        (first_name, last_name, phone_number,
        membership_type_id, account_status)
    VALUES (
        'David',
        'Williams',
        '785-555-0113',
        (SELECT membership_type_id FROM seed_memberships
        WHERE name = 'Premium'),
        'active'
    )
    RETURNING client_id
)
INSERT INTO seed_clients (seed_number, client_id)
SELECT 14, client_id
FROM new_client;


WITH new_client AS (
    INSERT INTO library.client
        (first_name, last_name, phone_number,
        membership_type_id, account_status)
    VALUES (
        'David',
        'Taylor',
        '785-555-0114',
        (SELECT membership_type_id FROM seed_memberships
        WHERE name = 'Premium'),
        'active'
    )
    RETURNING client_id
)
INSERT INTO seed_clients (seed_number, client_id)
SELECT 15, client_id
FROM new_client;


WITH new_client AS (
    INSERT INTO library.client
        (first_name, last_name, phone_number,
        membership_type_id, account_status)
    VALUES (
        'Ava',
        'Wilson',
        '785-555-0115',
        (SELECT membership_type_id FROM seed_memberships
        WHERE name = 'Standard'),
        'active'
    )
    RETURNING client_id
)
INSERT INTO seed_clients (seed_number, client_id)
SELECT 16, client_id
FROM new_client;


WITH new_client AS (
    INSERT INTO library.client
        (first_name, last_name, phone_number,
        membership_type_id, account_status)
    VALUES (
        'Liam',
        'Lewis',
        '785-555-0116',
        (SELECT membership_type_id FROM seed_memberships
        WHERE name = 'Standard'),
        'active'
    )
    RETURNING client_id
)
INSERT INTO seed_clients (seed_number, client_id)
SELECT 17, client_id
FROM new_client;


WITH new_client AS (
    INSERT INTO library.client
        (first_name, last_name, phone_number,
        membership_type_id, account_status)
    VALUES (
        'Ethan',
        'Williams',
        '785-555-0117',
        (SELECT membership_type_id FROM seed_memberships
        WHERE name = 'Student'),
        'active'
    )
    RETURNING client_id
)
INSERT INTO seed_clients (seed_number, client_id)
SELECT 18, client_id
FROM new_client;


WITH new_client AS (
    INSERT INTO library.client
        (first_name, last_name, phone_number,
        membership_type_id, account_status)
    VALUES (
        'Mia',
        'Hall',
        '785-555-0118',
        (SELECT membership_type_id FROM seed_memberships
        WHERE name = 'Premium'),
        'active'
    )
    RETURNING client_id
)
INSERT INTO seed_clients (seed_number, client_id)
SELECT 19, client_id
FROM new_client;


WITH new_client AS (
    INSERT INTO library.client
        (first_name, last_name, phone_number,
        membership_type_id, account_status)
    VALUES (
        'Chloe',
        'Miller',
        '785-555-0119',
        (SELECT membership_type_id FROM seed_memberships
        WHERE name = 'Student'),
        'active'
    )
    RETURNING client_id
)
INSERT INTO seed_clients (seed_number, client_id)
SELECT 20, client_id
FROM new_client;


WITH new_client AS (
    INSERT INTO library.client
        (first_name, last_name, phone_number,
        membership_type_id, account_status)
    VALUES (
        'Daniel',
        'Johnson',
        '785-555-0120',
        (SELECT membership_type_id FROM seed_memberships
        WHERE name = 'Student'),
        'active'
    )
    RETURNING client_id
)
INSERT INTO seed_clients (seed_number, client_id)
SELECT 21, client_id
FROM new_client;


WITH new_client AS (
    INSERT INTO library.client
        (first_name, last_name, phone_number,
        membership_type_id, account_status)
    VALUES (
        'Sophia',
        'Anderson',
        '785-555-0121',
        (SELECT membership_type_id FROM seed_memberships
        WHERE name = 'Standard'),
        'active'
    )
    RETURNING client_id
)
INSERT INTO seed_clients (seed_number, client_id)
SELECT 22, client_id
FROM new_client;


WITH new_client AS (
    INSERT INTO library.client
        (first_name, last_name, phone_number,
        membership_type_id, account_status)
    VALUES (
        'Sophia',
        'Brown',
        '785-555-0122',
        (SELECT membership_type_id FROM seed_memberships
        WHERE name = 'Premium'),
        'active'
    )
    RETURNING client_id
)
INSERT INTO seed_clients (seed_number, client_id)
SELECT 23, client_id
FROM new_client;


WITH new_client AS (
    INSERT INTO library.client
        (first_name, last_name, phone_number,
        membership_type_id, account_status)
    VALUES (
        'Isabella',
        'Lee',
        '785-555-0123',
        (SELECT membership_type_id FROM seed_memberships
        WHERE name = 'Student'),
        'active'
    )
    RETURNING client_id
)
INSERT INTO seed_clients (seed_number, client_id)
SELECT 24, client_id
FROM new_client;


WITH new_client AS (
    INSERT INTO library.client
        (first_name, last_name, phone_number,
        membership_type_id, account_status)
    VALUES (
        'Lucas',
        'Garcia',
        '785-555-0124',
        (SELECT membership_type_id FROM seed_memberships
        WHERE name = 'Premium'),
        'active'
    )
    RETURNING client_id
)
INSERT INTO seed_clients (seed_number, client_id)
SELECT 25, client_id
FROM new_client;


WITH new_client AS (
    INSERT INTO library.client
        (first_name, last_name, phone_number,
        membership_type_id, account_status)
    VALUES (
        'Lucas',
        'Miller',
        '785-555-0125',
        (SELECT membership_type_id FROM seed_memberships
        WHERE name = 'Student'),
        'active'
    )
    RETURNING client_id
)
INSERT INTO seed_clients (seed_number, client_id)
SELECT 26, client_id
FROM new_client;


WITH new_client AS (
    INSERT INTO library.client
        (first_name, last_name, phone_number,
        membership_type_id, account_status)
    VALUES (
        'Isabella',
        'Williams',
        '785-555-0126',
        (SELECT membership_type_id FROM seed_memberships
        WHERE name = 'Student'),
        'active'
    )
    RETURNING client_id
)
INSERT INTO seed_clients (seed_number, client_id)
SELECT 27, client_id
FROM new_client;


WITH new_client AS (
    INSERT INTO library.client
        (first_name, last_name, phone_number,
        membership_type_id, account_status)
    VALUES (
        'Emma',
        'Lewis',
        '785-555-0127',
        (SELECT membership_type_id FROM seed_memberships
        WHERE name = 'Student'),
        'active'
    )
    RETURNING client_id
)
INSERT INTO seed_clients (seed_number, client_id)
SELECT 28, client_id
FROM new_client;


WITH new_client AS (
    INSERT INTO library.client
        (first_name, last_name, phone_number,
        membership_type_id, account_status)
    VALUES (
        'Sophia',
        'Garcia',
        '785-555-0128',
        (SELECT membership_type_id FROM seed_memberships
        WHERE name = 'Premium'),
        'active'
    )
    RETURNING client_id
)
INSERT INTO seed_clients (seed_number, client_id)
SELECT 29, client_id
FROM new_client;


WITH new_client AS (
    INSERT INTO library.client
        (first_name, last_name, phone_number,
        membership_type_id, account_status)
    VALUES (
        'Ethan',
        'Wilson',
        '785-555-0129',
        (SELECT membership_type_id FROM seed_memberships
        WHERE name = 'Student'),
        'active'
    )
    RETURNING client_id
)
INSERT INTO seed_clients (seed_number, client_id)
SELECT 30, client_id
FROM new_client;


WITH new_client AS (
    INSERT INTO library.client
        (first_name, last_name, phone_number,
        membership_type_id, account_status)
    VALUES (
        'Grace',
        'Davis',
        '785-555-0130',
        (SELECT membership_type_id FROM seed_memberships
        WHERE name = 'Student'),
        'active'
    )
    RETURNING client_id
)
INSERT INTO seed_clients (seed_number, client_id)
SELECT 31, client_id
FROM new_client;


WITH new_client AS (
    INSERT INTO library.client
        (first_name, last_name, phone_number,
        membership_type_id, account_status)
    VALUES (
        'Carlos',
        'Johnson',
        '785-555-0131',
        (SELECT membership_type_id FROM seed_memberships
        WHERE name = 'Standard'),
        'active'
    )
    RETURNING client_id
)
INSERT INTO seed_clients (seed_number, client_id)
SELECT 32, client_id
FROM new_client;


WITH new_client AS (
    INSERT INTO library.client
        (first_name, last_name, phone_number,
        membership_type_id, account_status)
    VALUES (
        'Michael',
        'Thomas',
        '785-555-0132',
        (SELECT membership_type_id FROM seed_memberships
        WHERE name = 'Premium'),
        'active'
    )
    RETURNING client_id
)
INSERT INTO seed_clients (seed_number, client_id)
SELECT 33, client_id
FROM new_client;


WITH new_client AS (
    INSERT INTO library.client
        (first_name, last_name, phone_number,
        membership_type_id, account_status)
    VALUES (
        'Isabella',
        'Williams',
        '785-555-0133',
        (SELECT membership_type_id FROM seed_memberships
        WHERE name = 'Standard'),
        'active'
    )
    RETURNING client_id
)
INSERT INTO seed_clients (seed_number, client_id)
SELECT 34, client_id
FROM new_client;


WITH new_client AS (
    INSERT INTO library.client
        (first_name, last_name, phone_number,
        membership_type_id, account_status)
    VALUES (
        'Chloe',
        'Thomas',
        '785-555-0134',
        (SELECT membership_type_id FROM seed_memberships
        WHERE name = 'Standard'),
        'active'
    )
    RETURNING client_id
)
INSERT INTO seed_clients (seed_number, client_id)
SELECT 35, client_id
FROM new_client;


WITH new_client AS (
    INSERT INTO library.client
        (first_name, last_name, phone_number,
        membership_type_id, account_status)
    VALUES (
        'Emily',
        'Moore',
        '785-555-0135',
        (SELECT membership_type_id FROM seed_memberships
        WHERE name = 'Student'),
        'active'
    )
    RETURNING client_id
)
INSERT INTO seed_clients (seed_number, client_id)
SELECT 36, client_id
FROM new_client;


WITH new_client AS (
    INSERT INTO library.client
        (first_name, last_name, phone_number,
        membership_type_id, account_status)
    VALUES (
        'Liam',
        'Jones',
        '785-555-0136',
        (SELECT membership_type_id FROM seed_memberships
        WHERE name = 'Premium'),
        'active'
    )
    RETURNING client_id
)
INSERT INTO seed_clients (seed_number, client_id)
SELECT 37, client_id
FROM new_client;


WITH new_client AS (
    INSERT INTO library.client
        (first_name, last_name, phone_number,
        membership_type_id, account_status)
    VALUES (
        'Alex',
        'Davis',
        '785-555-0137',
        (SELECT membership_type_id FROM seed_memberships
        WHERE name = 'Student'),
        'active'
    )
    RETURNING client_id
)
INSERT INTO seed_clients (seed_number, client_id)
SELECT 38, client_id
FROM new_client;


WITH new_client AS (
    INSERT INTO library.client
        (first_name, last_name, phone_number,
        membership_type_id, account_status)
    VALUES (
        'Grace',
        'Lewis',
        '785-555-0138',
        (SELECT membership_type_id FROM seed_memberships
        WHERE name = 'Premium'),
        'active'
    )
    RETURNING client_id
)
INSERT INTO seed_clients (seed_number, client_id)
SELECT 39, client_id
FROM new_client;


WITH new_client AS (
    INSERT INTO library.client
        (first_name, last_name, phone_number,
        membership_type_id, account_status)
    VALUES (
        'Chloe',
        'Martin',
        '785-555-0139',
        (SELECT membership_type_id FROM seed_memberships
        WHERE name = 'Student'),
        'active'
    )
    RETURNING client_id
)
INSERT INTO seed_clients (seed_number, client_id)
SELECT 40, client_id
FROM new_client;


WITH new_client AS (
    INSERT INTO library.client
        (first_name, last_name, phone_number,
        membership_type_id, account_status)
    VALUES (
        'Ethan',
        'Taylor',
        '785-555-0140',
        (SELECT membership_type_id FROM seed_memberships
        WHERE name = 'Standard'),
        'inactive'
    )
    RETURNING client_id
)
INSERT INTO seed_clients (seed_number, client_id)
SELECT 41, client_id
FROM new_client;


WITH new_client AS (
    INSERT INTO library.client
        (first_name, last_name, phone_number,
        membership_type_id, account_status)
    VALUES (
        'Alex',
        'Clark',
        '785-555-0141',
        (SELECT membership_type_id FROM seed_memberships
        WHERE name = 'Premium'),
        'inactive'
    )
    RETURNING client_id
)
INSERT INTO seed_clients (seed_number, client_id)
SELECT 42, client_id
FROM new_client;


WITH new_client AS (
    INSERT INTO library.client
        (first_name, last_name, phone_number,
        membership_type_id, account_status)
    VALUES (
        'Daniel',
        'Johnson',
        '785-555-0142',
        (SELECT membership_type_id FROM seed_memberships
        WHERE name = 'Standard'),
        'inactive'
    )
    RETURNING client_id
)
INSERT INTO seed_clients (seed_number, client_id)
SELECT 43, client_id
FROM new_client;


WITH new_client AS (
    INSERT INTO library.client
        (first_name, last_name, phone_number,
        membership_type_id, account_status)
    VALUES (
        'Alex',
        'Garcia',
        '785-555-0143',
        (SELECT membership_type_id FROM seed_memberships
        WHERE name = 'Student'),
        'inactive'
    )
    RETURNING client_id
)
INSERT INTO seed_clients (seed_number, client_id)
SELECT 44, client_id
FROM new_client;


WITH new_client AS (
    INSERT INTO library.client
        (first_name, last_name, phone_number,
        membership_type_id, account_status)
    VALUES (
        'Noah',
        'Hall',
        '785-555-0144',
        (SELECT membership_type_id FROM seed_memberships
        WHERE name = 'Standard'),
        'inactive'
    )
    RETURNING client_id
)
INSERT INTO seed_clients (seed_number, client_id)
SELECT 45, client_id
FROM new_client;


WITH new_client AS (
    INSERT INTO library.client
        (first_name, last_name, phone_number,
        membership_type_id, account_status)
    VALUES (
        'Ethan',
        'Moore',
        '785-555-0145',
        (SELECT membership_type_id FROM seed_memberships
        WHERE name = 'Student'),
        'restricted'
    )
    RETURNING client_id
)
INSERT INTO seed_clients (seed_number, client_id)
SELECT 46, client_id
FROM new_client;


WITH new_client AS (
    INSERT INTO library.client
        (first_name, last_name, phone_number,
        membership_type_id, account_status)
    VALUES (
        'Liam',
        'Clark',
        '785-555-0146',
        (SELECT membership_type_id FROM seed_memberships
        WHERE name = 'Premium'),
        'restricted'
    )
    RETURNING client_id
)
INSERT INTO seed_clients (seed_number, client_id)
SELECT 47, client_id
FROM new_client;


WITH new_client AS (
    INSERT INTO library.client
        (first_name, last_name, phone_number,
        membership_type_id, account_status)
    VALUES (
        'Grace',
        'Smith',
        '785-555-0147',
        (SELECT membership_type_id FROM seed_memberships
        WHERE name = 'Student'),
        'restricted'
    )
    RETURNING client_id
)
INSERT INTO seed_clients (seed_number, client_id)
SELECT 48, client_id
FROM new_client;


WITH new_client AS (
    INSERT INTO library.client
        (first_name, last_name, phone_number,
        membership_type_id, account_status)
    VALUES (
        'David',
        'Lewis',
        '785-555-0148',
        (SELECT membership_type_id FROM seed_memberships
        WHERE name = 'Premium'),
        'restricted'
    )
    RETURNING client_id
)
INSERT INTO seed_clients (seed_number, client_id)
SELECT 49, client_id
FROM new_client;


WITH new_client AS (
    INSERT INTO library.client
        (first_name, last_name, phone_number,
        membership_type_id, account_status)
    VALUES (
        'Carlos',
        'Brown',
        '785-555-0149',
        (SELECT membership_type_id FROM seed_memberships
        WHERE name = 'Premium'),
        'restricted'
    )
    RETURNING client_id
)
INSERT INTO seed_clients (seed_number, client_id)
SELECT 50, client_id
FROM new_client;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, author_creator, publication_year,
         genre, borrowing_restricted)
    VALUES ('The Great Gatsby', 'book', 'F. Scott Fitzgerald',
            1925, 'Fiction', false)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 1, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, author_creator, publication_year,
         genre, borrowing_restricted)
    VALUES ('1984', 'book', 'George Orwell',
            1949, 'Dystopian', false)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 2, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, author_creator, publication_year,
         genre, borrowing_restricted)
    VALUES ('The Hobbit', 'book', 'J.R.R. Tolkien',
            1937, 'Fantasy', false)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 3, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, author_creator, publication_year,
         genre, borrowing_restricted)
    VALUES ('To Kill a Mockingbird', 'book', 'Harper Lee',
            1960, 'Fiction', false)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 4, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, author_creator, publication_year,
         genre, borrowing_restricted)
    VALUES ('The Hunger Games', 'book', 'Suzanne Collins',
            2008, 'Dystopian', false)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 5, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, author_creator, publication_year,
         genre, borrowing_restricted)
    VALUES ('The Martian', 'book', 'Andy Weir',
            2011, 'Science Fiction', false)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 6, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, author_creator, publication_year,
         genre, borrowing_restricted)
    VALUES ('Dune', 'book', 'Frank Herbert',
            1965, 'Science Fiction', false)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 7, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, author_creator, publication_year,
         genre, borrowing_restricted)
    VALUES ('The Alchemist', 'book', 'Paulo Coelho',
            1988, 'Fantasy', false)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 8, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, author_creator, publication_year,
         genre, borrowing_restricted)
    VALUES ('The Road', 'book', 'Cormac McCarthy',
            2006, 'Fiction', false)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 9, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, author_creator, publication_year,
         genre, borrowing_restricted)
    VALUES ('The Giver', 'book', 'Lois Lowry',
            1993, 'Dystopian', false)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 10, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, author_creator, publication_year,
         genre, borrowing_restricted)
    VALUES ('Atomic Habits', 'book', 'James Clear',
            2018, 'Self Help', false)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 11, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, author_creator, publication_year,
         genre, borrowing_restricted)
    VALUES ('Deep Work', 'book', 'Cal Newport',
            2016, 'Self Help', false)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 12, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, author_creator, publication_year,
         genre, borrowing_restricted)
    VALUES ('The Psychology of Money', 'book', 'Morgan Housel',
            2020, 'Finance', false)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 13, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, author_creator, publication_year,
         genre, borrowing_restricted)
    VALUES ('Steve Jobs', 'book', 'Walter Isaacson',
            2011, 'Biography', false)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 14, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, author_creator, publication_year,
         genre, borrowing_restricted)
    VALUES ('Clean Code', 'book', 'Robert Martin',
            2008, 'Technology', false)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 15, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, author_creator, publication_year,
         genre, borrowing_restricted)
    VALUES ('The Pragmatic Programmer', 'book', 'Andrew Hunt and David Thomas',
            1999, 'Technology', false)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 16, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, author_creator, publication_year,
         genre, borrowing_restricted)
    VALUES ('The Silent Patient', 'book', 'Alex Michaelides',
            2019, 'Mystery', false)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 17, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, author_creator, publication_year,
         genre, borrowing_restricted)
    VALUES ('Gone Girl', 'book', 'Gillian Flynn',
            2012, 'Mystery', false)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 18, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, author_creator, publication_year,
         genre, borrowing_restricted)
    VALUES ('Educated', 'book', 'Tara Westover',
            2018, 'Memoir', true)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 19, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, author_creator, publication_year,
         genre, borrowing_restricted)
    VALUES ('A Brief History of Time', 'book', 'Stephen Hawking',
            1988, 'Science', true)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 20, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, author_creator, publication_year,
         genre, borrowing_restricted)
    VALUES ('Interstellar', 'digital_media', 'Christopher Nolan',
            2014, 'Science Fiction', false)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 21, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, author_creator, publication_year,
         genre, borrowing_restricted)
    VALUES ('Inception', 'digital_media', 'Christopher Nolan',
            2010, 'Science Fiction', false)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 22, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, author_creator, publication_year,
         genre, borrowing_restricted)
    VALUES ('The Dark Knight', 'digital_media', 'Christopher Nolan',
            2008, 'Action', false)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 23, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, author_creator, publication_year,
         genre, borrowing_restricted)
    VALUES ('Titanic', 'digital_media', 'James Cameron',
            1997, 'Romance', false)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 24, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, author_creator, publication_year,
         genre, borrowing_restricted)
    VALUES ('Avatar', 'digital_media', 'James Cameron',
            2009, 'Science Fiction', false)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 25, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, author_creator, publication_year,
         genre, borrowing_restricted)
    VALUES ('Jurassic Park', 'digital_media', 'Steven Spielberg',
            1993, 'Adventure', false)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 26, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, author_creator, publication_year,
         genre, borrowing_restricted)
    VALUES ('The Social Network', 'digital_media', 'David Fincher',
            2010, 'Drama', false)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 27, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, author_creator, publication_year,
         genre, borrowing_restricted)
    VALUES ('The Matrix', 'digital_media', 'The Wachowskis',
            1999, 'Science Fiction', false)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 28, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, author_creator, publication_year,
         genre, borrowing_restricted)
    VALUES ('Gladiator', 'digital_media', 'Ridley Scott',
            2000, 'Action', false)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 29, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, author_creator, publication_year,
         genre, borrowing_restricted)
    VALUES ('Oppenheimer', 'digital_media', 'Christopher Nolan',
            2023, 'History', false)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 30, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, author_creator, publication_year,
         genre, borrowing_restricted)
    VALUES ('Free Solo', 'digital_media', 'Jimmy Chin and Elizabeth Chai Vasarhelyi',
            2018, 'Documentary', false)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 31, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, author_creator, publication_year,
         genre, borrowing_restricted)
    VALUES ('The Last Dance', 'digital_media', 'Jason Hehir',
            2020, 'Sports', false)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 32, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, author_creator, publication_year,
         genre, borrowing_restricted)
    VALUES ('Planet Earth', 'digital_media', 'BBC',
            2006, 'Nature', false)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 33, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, author_creator, publication_year,
         genre, borrowing_restricted)
    VALUES ('Blue Planet II', 'digital_media', 'BBC',
            2017, 'Nature', false)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 34, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, author_creator, publication_year,
         genre, borrowing_restricted)
    VALUES ('Our Planet', 'digital_media', 'Silverback Films',
            2019, 'Nature', false)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 35, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, author_creator, publication_year,
         genre, borrowing_restricted)
    VALUES ('Becoming Audiobook', 'digital_media', 'Michelle Obama',
            2018, 'Memoir', false)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 36, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, author_creator, publication_year,
         genre, borrowing_restricted)
    VALUES ('Atomic Habits Audiobook', 'digital_media', 'James Clear',
            2018, 'Self Help', false)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 37, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, author_creator, publication_year,
         genre, borrowing_restricted)
    VALUES ('Sapiens Audiobook', 'digital_media', 'Yuval Noah Harari',
            2015, 'History', false)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 38, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, author_creator, publication_year,
         genre, borrowing_restricted)
    VALUES ('Cosmos', 'digital_media', 'Carl Sagan',
            1980, 'Science', true)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 39, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, author_creator, publication_year,
         genre, borrowing_restricted)
    VALUES ('The Vietnam War', 'digital_media', 'Ken Burns and Lynn Novick',
            2017, 'History', true)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 40, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, issue_number, publication_date,
         borrowing_restricted)
    VALUES ('National Geographic', 'magazine', '1',
            '2026-01-01', false)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 41, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, issue_number, publication_date,
         borrowing_restricted)
    VALUES ('National Geographic', 'magazine', '2',
            '2026-02-01', false)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 42, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, issue_number, publication_date,
         borrowing_restricted)
    VALUES ('TIME', 'magazine', '1',
            '2026-01-01', false)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 43, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, issue_number, publication_date,
         borrowing_restricted)
    VALUES ('TIME', 'magazine', '2',
            '2026-02-01', false)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 44, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, issue_number, publication_date,
         borrowing_restricted)
    VALUES ('Forbes', 'magazine', '1',
            '2026-01-01', false)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 45, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, issue_number, publication_date,
         borrowing_restricted)
    VALUES ('Forbes', 'magazine', '2',
            '2026-02-01', false)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 46, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, issue_number, publication_date,
         borrowing_restricted)
    VALUES ('Sports Illustrated', 'magazine', '1',
            '2026-01-01', false)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 47, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, issue_number, publication_date,
         borrowing_restricted)
    VALUES ('Sports Illustrated', 'magazine', '2',
            '2026-02-01', false)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 48, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, issue_number, publication_date,
         borrowing_restricted)
    VALUES ('Wired', 'magazine', '1',
            '2026-01-01', false)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 49, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, issue_number, publication_date,
         borrowing_restricted)
    VALUES ('Wired', 'magazine', '2',
            '2026-02-01', false)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 50, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, issue_number, publication_date,
         borrowing_restricted)
    VALUES ('Popular Mechanics', 'magazine', '1',
            '2026-01-01', false)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 51, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, issue_number, publication_date,
         borrowing_restricted)
    VALUES ('Popular Mechanics', 'magazine', '2',
            '2026-02-01', false)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 52, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, issue_number, publication_date,
         borrowing_restricted)
    VALUES ('Scientific American', 'magazine', '1',
            '2026-01-01', false)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 53, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, issue_number, publication_date,
         borrowing_restricted)
    VALUES ('Scientific American', 'magazine', '2',
            '2026-02-01', false)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 54, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, issue_number, publication_date,
         borrowing_restricted)
    VALUES ('Vogue', 'magazine', '1',
            '2026-01-01', false)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 55, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, issue_number, publication_date,
         borrowing_restricted)
    VALUES ('Vogue', 'magazine', '2',
            '2026-02-01', false)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 56, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, issue_number, publication_date,
         borrowing_restricted)
    VALUES ('Fortune', 'magazine', '1',
            '2026-01-01', false)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 57, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, issue_number, publication_date,
         borrowing_restricted)
    VALUES ('Fortune', 'magazine', '2',
            '2026-02-01', false)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 58, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, issue_number, publication_date,
         borrowing_restricted)
    VALUES ('Discover', 'magazine', '1',
            '2026-01-01', true)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 59, item_id
FROM new_item;


WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, issue_number, publication_date,
         borrowing_restricted)
    VALUES ('Discover', 'magazine', '2',
            '2026-02-01', true)
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT 60, item_id
FROM new_item;


INSERT INTO seed_loans (seed_number, loan_id)
SELECT 1, library.checkout_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 1),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 8),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 30)::timestamp
     AT TIME ZONE 'America/Chicago')
);


SELECT library.return_item(
    (SELECT loan_id FROM seed_loans
     WHERE seed_number = 1),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 20)::timestamp
     AT TIME ZONE 'America/Chicago')
);


INSERT INTO seed_loans (seed_number, loan_id)
SELECT 2, library.checkout_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 2),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 28),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 30)::timestamp
     AT TIME ZONE 'America/Chicago')
);


SELECT library.return_item(
    (SELECT loan_id FROM seed_loans
     WHERE seed_number = 2),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 20)::timestamp
     AT TIME ZONE 'America/Chicago')
);


INSERT INTO seed_loans (seed_number, loan_id)
SELECT 3, library.checkout_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 3),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 3),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 30)::timestamp
     AT TIME ZONE 'America/Chicago')
);


SELECT library.return_item(
    (SELECT loan_id FROM seed_loans
     WHERE seed_number = 3),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 20)::timestamp
     AT TIME ZONE 'America/Chicago')
);


INSERT INTO seed_loans (seed_number, loan_id)
SELECT 4, library.checkout_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 4),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 30),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 30)::timestamp
     AT TIME ZONE 'America/Chicago')
);


SELECT library.return_item(
    (SELECT loan_id FROM seed_loans
     WHERE seed_number = 4),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 20)::timestamp
     AT TIME ZONE 'America/Chicago')
);


INSERT INTO seed_loans (seed_number, loan_id)
SELECT 5, library.checkout_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 5),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 9),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 30)::timestamp
     AT TIME ZONE 'America/Chicago')
);


SELECT library.return_item(
    (SELECT loan_id FROM seed_loans
     WHERE seed_number = 5),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 20)::timestamp
     AT TIME ZONE 'America/Chicago')
);


INSERT INTO seed_loans (seed_number, loan_id)
SELECT 6, library.checkout_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 6),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 13),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 30)::timestamp
     AT TIME ZONE 'America/Chicago')
);


SELECT library.return_item(
    (SELECT loan_id FROM seed_loans
     WHERE seed_number = 6),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 20)::timestamp
     AT TIME ZONE 'America/Chicago')
);


INSERT INTO seed_loans (seed_number, loan_id)
SELECT 7, library.checkout_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 7),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 41),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 30)::timestamp
     AT TIME ZONE 'America/Chicago')
);


SELECT library.return_item(
    (SELECT loan_id FROM seed_loans
     WHERE seed_number = 7),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 20)::timestamp
     AT TIME ZONE 'America/Chicago')
);


INSERT INTO seed_loans (seed_number, loan_id)
SELECT 8, library.checkout_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 8),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 14),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 30)::timestamp
     AT TIME ZONE 'America/Chicago')
);


SELECT library.return_item(
    (SELECT loan_id FROM seed_loans
     WHERE seed_number = 8),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 20)::timestamp
     AT TIME ZONE 'America/Chicago')
);


INSERT INTO seed_loans (seed_number, loan_id)
SELECT 9, library.checkout_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 9),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 25),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 30)::timestamp
     AT TIME ZONE 'America/Chicago')
);


SELECT library.return_item(
    (SELECT loan_id FROM seed_loans
     WHERE seed_number = 9),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 20)::timestamp
     AT TIME ZONE 'America/Chicago')
);


INSERT INTO seed_loans (seed_number, loan_id)
SELECT 10, library.checkout_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 10),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 21),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 30)::timestamp
     AT TIME ZONE 'America/Chicago')
);


SELECT library.return_item(
    (SELECT loan_id FROM seed_loans
     WHERE seed_number = 10),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 20)::timestamp
     AT TIME ZONE 'America/Chicago')
);


INSERT INTO seed_loans (seed_number, loan_id)
SELECT 11, library.checkout_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 11),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 4),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 30)::timestamp
     AT TIME ZONE 'America/Chicago')
);


SELECT library.return_item(
    (SELECT loan_id FROM seed_loans
     WHERE seed_number = 11),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 10)::timestamp
     AT TIME ZONE 'America/Chicago')
);


INSERT INTO seed_loans (seed_number, loan_id)
SELECT 12, library.checkout_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 12),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 29),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 30)::timestamp
     AT TIME ZONE 'America/Chicago')
);


SELECT library.return_item(
    (SELECT loan_id FROM seed_loans
     WHERE seed_number = 12),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 10)::timestamp
     AT TIME ZONE 'America/Chicago')
);


INSERT INTO seed_loans (seed_number, loan_id)
SELECT 13, library.checkout_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 13),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 43),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 30)::timestamp
     AT TIME ZONE 'America/Chicago')
);


SELECT library.return_item(
    (SELECT loan_id FROM seed_loans
     WHERE seed_number = 13),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 10)::timestamp
     AT TIME ZONE 'America/Chicago')
);


INSERT INTO seed_loans (seed_number, loan_id)
SELECT 14, library.checkout_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 14),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 2),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 30)::timestamp
     AT TIME ZONE 'America/Chicago')
);


SELECT library.return_item(
    (SELECT loan_id FROM seed_loans
     WHERE seed_number = 14),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 10)::timestamp
     AT TIME ZONE 'America/Chicago')
);


INSERT INTO seed_loans (seed_number, loan_id)
SELECT 15, library.checkout_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 15),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 31),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 30)::timestamp
     AT TIME ZONE 'America/Chicago')
);


SELECT library.return_item(
    (SELECT loan_id FROM seed_loans
     WHERE seed_number = 15),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 10)::timestamp
     AT TIME ZONE 'America/Chicago')
);


INSERT INTO seed_loans (seed_number, loan_id)
SELECT 16, library.checkout_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 16),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 22),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 30)::timestamp
     AT TIME ZONE 'America/Chicago')
);


SELECT library.return_item(
    (SELECT loan_id FROM seed_loans
     WHERE seed_number = 16),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 10)::timestamp
     AT TIME ZONE 'America/Chicago')
);


INSERT INTO seed_loans (seed_number, loan_id)
SELECT 17, library.checkout_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 17),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 51),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 30)::timestamp
     AT TIME ZONE 'America/Chicago')
);


SELECT library.return_item(
    (SELECT loan_id FROM seed_loans
     WHERE seed_number = 17),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 10)::timestamp
     AT TIME ZONE 'America/Chicago')
);


INSERT INTO seed_loans (seed_number, loan_id)
SELECT 18, library.checkout_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 18),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 49),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 30)::timestamp
     AT TIME ZONE 'America/Chicago')
);


SELECT library.return_item(
    (SELECT loan_id FROM seed_loans
     WHERE seed_number = 18),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 10)::timestamp
     AT TIME ZONE 'America/Chicago')
);


INSERT INTO seed_loans (seed_number, loan_id)
SELECT 19, library.checkout_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 19),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 32),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 30)::timestamp
     AT TIME ZONE 'America/Chicago')
);


SELECT library.return_item(
    (SELECT loan_id FROM seed_loans
     WHERE seed_number = 19),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 10)::timestamp
     AT TIME ZONE 'America/Chicago')
);


INSERT INTO seed_loans (seed_number, loan_id)
SELECT 20, library.checkout_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 20),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 24),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 30)::timestamp
     AT TIME ZONE 'America/Chicago')
);


SELECT library.return_item(
    (SELECT loan_id FROM seed_loans
     WHERE seed_number = 20),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 10)::timestamp
     AT TIME ZONE 'America/Chicago')
);


INSERT INTO seed_loans (seed_number, loan_id)
SELECT 21, library.checkout_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 21),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 6),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 5)::timestamp
     AT TIME ZONE 'America/Chicago')
);


INSERT INTO seed_loans (seed_number, loan_id)
SELECT 22, library.checkout_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 22),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 46),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 5)::timestamp
     AT TIME ZONE 'America/Chicago')
);


INSERT INTO seed_loans (seed_number, loan_id)
SELECT 23, library.checkout_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 23),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 5),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 5)::timestamp
     AT TIME ZONE 'America/Chicago')
);


INSERT INTO seed_loans (seed_number, loan_id)
SELECT 24, library.checkout_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 24),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 44),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 5)::timestamp
     AT TIME ZONE 'America/Chicago')
);


INSERT INTO seed_loans (seed_number, loan_id)
SELECT 25, library.checkout_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 25),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 26),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 5)::timestamp
     AT TIME ZONE 'America/Chicago')
);


INSERT INTO seed_loans (seed_number, loan_id)
SELECT 26, library.checkout_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 26),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 48),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 5)::timestamp
     AT TIME ZONE 'America/Chicago')
);


INSERT INTO seed_loans (seed_number, loan_id)
SELECT 27, library.checkout_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 27),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 50),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 5)::timestamp
     AT TIME ZONE 'America/Chicago')
);


INSERT INTO seed_loans (seed_number, loan_id)
SELECT 28, library.checkout_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 28),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 33),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 5)::timestamp
     AT TIME ZONE 'America/Chicago')
);


INSERT INTO seed_loans (seed_number, loan_id)
SELECT 29, library.checkout_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 29),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 10),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 5)::timestamp
     AT TIME ZONE 'America/Chicago')
);


INSERT INTO seed_loans (seed_number, loan_id)
SELECT 30, library.checkout_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 30),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 27),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 5)::timestamp
     AT TIME ZONE 'America/Chicago')
);


INSERT INTO seed_loans (seed_number, loan_id)
SELECT 31, library.checkout_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 31),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 52),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 12)::timestamp
     AT TIME ZONE 'America/Chicago')
);


INSERT INTO seed_loans (seed_number, loan_id)
SELECT 32, library.checkout_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 32),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 7),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 12)::timestamp
     AT TIME ZONE 'America/Chicago')
);


INSERT INTO seed_loans (seed_number, loan_id)
SELECT 33, library.checkout_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 33),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 47),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 12)::timestamp
     AT TIME ZONE 'America/Chicago')
);


INSERT INTO seed_loans (seed_number, loan_id)
SELECT 34, library.checkout_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 34),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 12),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 12)::timestamp
     AT TIME ZONE 'America/Chicago')
);


INSERT INTO seed_loans (seed_number, loan_id)
SELECT 35, library.checkout_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 35),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 45),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 12)::timestamp
     AT TIME ZONE 'America/Chicago')
);


INSERT INTO seed_loans (seed_number, loan_id)
SELECT 36, library.checkout_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 36),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 23),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 20)::timestamp
     AT TIME ZONE 'America/Chicago')
);


INSERT INTO seed_loans (seed_number, loan_id)
SELECT 37, library.checkout_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 37),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 1),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 20)::timestamp
     AT TIME ZONE 'America/Chicago')
);


INSERT INTO seed_loans (seed_number, loan_id)
SELECT 38, library.checkout_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 38),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 42),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 20)::timestamp
     AT TIME ZONE 'America/Chicago')
);


INSERT INTO seed_loans (seed_number, loan_id)
SELECT 39, library.checkout_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 39),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 11),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 20)::timestamp
     AT TIME ZONE 'America/Chicago')
);


INSERT INTO seed_loans (seed_number, loan_id)
SELECT 40, library.checkout_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 40),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 34),

    ((((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 20)::timestamp
     AT TIME ZONE 'America/Chicago')
);


INSERT INTO seed_reservations (seed_number, reservation_id)
SELECT 1, library.reserve_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 1),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 6),

    ((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 1
);


INSERT INTO seed_reservations (seed_number, reservation_id)
SELECT 2, library.reserve_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 2),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 46),

    ((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 1
);


INSERT INTO seed_reservations (seed_number, reservation_id)
SELECT 3, library.reserve_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 3),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 5),

    ((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 1
);


INSERT INTO seed_reservations (seed_number, reservation_id)
SELECT 4, library.reserve_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 4),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 44),

    ((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 1
);


INSERT INTO seed_reservations (seed_number, reservation_id)
SELECT 5, library.reserve_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 5),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 26),

    ((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 1
);


INSERT INTO seed_reservations (seed_number, reservation_id)
SELECT 6, library.reserve_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 6),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 48),

    ((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 1
);


INSERT INTO seed_reservations (seed_number, reservation_id)
SELECT 7, library.reserve_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 7),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 50),

    ((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 1
);


INSERT INTO seed_reservations (seed_number, reservation_id)
SELECT 8, library.reserve_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 8),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 33),

    ((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 1
);


INSERT INTO seed_reservations (seed_number, reservation_id)
SELECT 9, library.reserve_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 9),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 10),

    ((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 1
);


INSERT INTO seed_reservations (seed_number, reservation_id)
SELECT 10, library.reserve_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 10),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 27),

    ((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 1
);


INSERT INTO seed_reservations (seed_number, reservation_id)
SELECT 11, library.reserve_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 11),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 52),

    ((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 1
);


INSERT INTO seed_reservations (seed_number, reservation_id)
SELECT 12, library.reserve_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 12),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 7),

    ((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 1
);


INSERT INTO seed_reservations (seed_number, reservation_id)
SELECT 13, library.reserve_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 13),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 47),

    ((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 1
);


INSERT INTO seed_reservations (seed_number, reservation_id)
SELECT 14, library.reserve_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 14),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 12),

    ((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 1
);


INSERT INTO seed_reservations (seed_number, reservation_id)
SELECT 15, library.reserve_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 15),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 45),

    ((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 1
);


INSERT INTO seed_reservations (seed_number, reservation_id)
SELECT 16, library.reserve_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 16),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 23),

    ((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 1
);


INSERT INTO seed_reservations (seed_number, reservation_id)
SELECT 17, library.reserve_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 17),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 1),

    ((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 1
);


INSERT INTO seed_reservations (seed_number, reservation_id)
SELECT 18, library.reserve_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 18),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 42),

    ((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 1
);


INSERT INTO seed_reservations (seed_number, reservation_id)
SELECT 19, library.reserve_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 19),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 11),

    ((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 1
);


INSERT INTO seed_reservations (seed_number, reservation_id)
SELECT 20, library.reserve_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 20),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 34),

    ((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 1
);


SELECT library.return_item(
    (SELECT loan_id FROM seed_loans
     WHERE seed_number = 21)
);


SELECT library.return_item(
    (SELECT loan_id FROM seed_loans
     WHERE seed_number = 22)
);


SELECT library.return_item(
    (SELECT loan_id FROM seed_loans
     WHERE seed_number = 23)
);


SELECT library.return_item(
    (SELECT loan_id FROM seed_loans
     WHERE seed_number = 24)
);


SELECT library.return_item(
    (SELECT loan_id FROM seed_loans
     WHERE seed_number = 25)
);


SELECT library.checkout_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 5),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 26)
);


SELECT library.return_item(
    (SELECT loan_id FROM seed_loans
     WHERE seed_number = 26)
);


SELECT library.checkout_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 6),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 48)
);


SELECT library.return_item(
    (SELECT loan_id FROM seed_loans
     WHERE seed_number = 27)
);


SELECT library.checkout_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = 7),

    (SELECT item_id FROM seed_items
     WHERE seed_number = 50)
);


SELECT library.cancel_reservation(
    (SELECT reservation_id FROM seed_reservations
     WHERE seed_number = 8)
);


SELECT library.cancel_reservation(
    (SELECT reservation_id FROM seed_reservations
     WHERE seed_number = 9)
);


SELECT library.cancel_reservation(
    (SELECT reservation_id FROM seed_reservations
     WHERE seed_number = 10)
);


SELECT library.assess_late_fee(
    (SELECT loan_id FROM seed_loans
     WHERE seed_number = 36),
    ((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date)
);


SELECT library.assess_late_fee(
    (SELECT loan_id FROM seed_loans
     WHERE seed_number = 37),
    ((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date)
);


SELECT library.assess_late_fee(
    (SELECT loan_id FROM seed_loans
     WHERE seed_number = 38),
    ((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date)
);


SELECT library.assess_late_fee(
    (SELECT loan_id FROM seed_loans
     WHERE seed_number = 39),
    ((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date)
);


SELECT library.assess_late_fee(
    (SELECT loan_id FROM seed_loans
     WHERE seed_number = 40),
    ((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date)
);


SELECT library.pay_late_fee(fee_id, amount_owed)
FROM library.late_fee
WHERE loan_id = (
    SELECT loan_id FROM seed_loans
    WHERE seed_number = 11
);


SELECT library.pay_late_fee(fee_id, amount_owed)
FROM library.late_fee
WHERE loan_id = (
    SELECT loan_id FROM seed_loans
    WHERE seed_number = 12
);


SELECT library.pay_late_fee(fee_id, amount_owed)
FROM library.late_fee
WHERE loan_id = (
    SELECT loan_id FROM seed_loans
    WHERE seed_number = 13
);


SELECT library.pay_late_fee(fee_id, amount_owed)
FROM library.late_fee
WHERE loan_id = (
    SELECT loan_id FROM seed_loans
    WHERE seed_number = 14
);


SELECT library.pay_late_fee(fee_id, amount_owed)
FROM library.late_fee
WHERE loan_id = (
    SELECT loan_id FROM seed_loans
    WHERE seed_number = 15
);


SELECT library.pay_late_fee(
    fee_id, ROUND(amount_owed / 2, 2)
)
FROM library.late_fee
WHERE loan_id = (
    SELECT loan_id FROM seed_loans
    WHERE seed_number = 16
);


SELECT library.pay_late_fee(
    fee_id, ROUND(amount_owed / 2, 2)
)
FROM library.late_fee
WHERE loan_id = (
    SELECT loan_id FROM seed_loans
    WHERE seed_number = 17
);


SELECT library.pay_late_fee(
    fee_id, ROUND(amount_owed / 2, 2)
)
FROM library.late_fee
WHERE loan_id = (
    SELECT loan_id FROM seed_loans
    WHERE seed_number = 18
);


SELECT library.pay_late_fee(
    fee_id, ROUND(amount_owed / 2, 2)
)
FROM library.late_fee
WHERE loan_id = (
    SELECT loan_id FROM seed_loans
    WHERE seed_number = 19
);


SELECT library.pay_late_fee(
    fee_id, ROUND(amount_owed / 2, 2)
)
FROM library.late_fee
WHERE loan_id = (
    SELECT loan_id FROM seed_loans
    WHERE seed_number = 20
);


SELECT library.generate_notifications(
    ((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 2
);


SELECT library.generate_notifications(
    ((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 1
);


SELECT library.generate_notifications(
    ((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date) - 0
);

COMMIT;