import random
from pathlib import Path

# Keep generated sample data consistent between runs
random.seed(42)

# Store generated SQL statements
sql = ["-- loads sample data into an empty library database"]

# Start SQL transaction
sql.append("BEGIN;")

# Prevent loading into a nonempty database
sql.append("""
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
""")

sql.append("""
CREATE TEMP TABLE seed_loans (
    seed_number INTEGER PRIMARY KEY,
    loan_id INTEGER
) ON COMMIT DROP;
""")

sql.append("""
CREATE TEMP TABLE seed_reservations (
    seed_number INTEGER PRIMARY KEY,
    reservation_id INTEGER
) ON COMMIT DROP;
""")

# Temporary tables to track generated IDs
sql.append("""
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
""")

# Membership types
memberships = [
    ("Standard", 5, 0.25),
    ("Premium", 10, 0.10),
    ("Student", 3, 0.15)
]

# Generate membership SQL statements
for name, limit, rate in memberships:
    sql.append(f"""
WITH new_membership AS (
    INSERT INTO library.membership_type
        (name, borrowing_limit, daily_late_fee_rate)
    VALUES ('{name}', {limit}, {rate})
    RETURNING membership_type_id
)
INSERT INTO seed_memberships (name, membership_type_id)
SELECT '{name}', membership_type_id
FROM new_membership;
""")

# Sample first names
first_names = [
    "James", "Michael", "Daniel", "David", "Alex",
    "Emma", "Olivia", "Sophia", "Isabella", "Mia",
    "Carlos", "Lucas", "Ethan", "Noah", "Liam",
    "Emily", "Sarah", "Grace", "Chloe", "Ava"
]

# Sample last names
last_names = [
    "Smith", "Johnson", "Williams", "Brown", "Jones",
    "Garcia", "Miller", "Davis", "Wilson", "Anderson",
    "Thomas", "Taylor", "Moore", "Martin", "Lee",
    "Perez", "Clark", "Lewis", "Walker", "Hall"
]

# Generate 50 clients
for i in range(50):
    first_name = random.choice(first_names)
    last_name = random.choice(last_names)
    phone_number = f"785-555-{100 + i:04d}"

    membership = random.choice(memberships)[0]

    if i < 40:
        status = "active"
    elif i < 45:
        status = "inactive"
    else:
        status = "restricted"

    sql.append(f"""
WITH new_client AS (
    INSERT INTO library.client
        (first_name, last_name, phone_number,
        membership_type_id, account_status)
    VALUES (
        '{first_name}',
        '{last_name}',
        '{phone_number}',
        (SELECT membership_type_id FROM seed_memberships
        WHERE name = '{membership}'),
        '{status}'
    )
    RETURNING client_id
)
INSERT INTO seed_clients (seed_number, client_id)
SELECT {i + 1}, client_id
FROM new_client;
""")

# Sample books: title, author, publication year, genre
books = [
    ("The Great Gatsby", "F. Scott Fitzgerald", 1925, "Fiction"),
    ("1984", "George Orwell", 1949, "Dystopian"),
    ("The Hobbit", "J.R.R. Tolkien", 1937, "Fantasy"),
    ("To Kill a Mockingbird", "Harper Lee", 1960, "Fiction"),
    ("The Hunger Games", "Suzanne Collins", 2008, "Dystopian"),
    ("The Martian", "Andy Weir", 2011, "Science Fiction"),
    ("Dune", "Frank Herbert", 1965, "Science Fiction"),
    ("The Alchemist", "Paulo Coelho", 1988, "Fantasy"),
    ("The Road", "Cormac McCarthy", 2006, "Fiction"),
    ("The Giver", "Lois Lowry", 1993, "Dystopian"),
    ("Atomic Habits", "James Clear", 2018, "Self Help"),
    ("Deep Work", "Cal Newport", 2016, "Self Help"),
    ("The Psychology of Money", "Morgan Housel", 2020, "Finance"),
    ("Steve Jobs", "Walter Isaacson", 2011, "Biography"),
    ("Clean Code", "Robert Martin", 2008, "Technology"),
    ("The Pragmatic Programmer", "Andrew Hunt and David Thomas", 1999, "Technology"),
    ("The Silent Patient", "Alex Michaelides", 2019, "Mystery"),
    ("Gone Girl", "Gillian Flynn", 2012, "Mystery"),
    ("Educated", "Tara Westover", 2018, "Memoir"),
    ("A Brief History of Time", "Stephen Hawking", 1988, "Science")
]

# Generate book SQL statements
for i in range(len(books)):
    title, author, year, genre = books[i]

    if i < 18:
        restricted = "false"
    else:
        restricted = "true"

    sql.append(f"""
WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, author_creator, publication_year,
         genre, borrowing_restricted)
    VALUES ('{title}', 'book', '{author}',
            {year}, '{genre}', {restricted})
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT {i + 1}, item_id
FROM new_item;
""")

# Sample digital media: title, creator, year, genre
digital_media = [
    ("Interstellar", "Christopher Nolan", 2014, "Science Fiction"),
    ("Inception", "Christopher Nolan", 2010, "Science Fiction"),
    ("The Dark Knight", "Christopher Nolan", 2008, "Action"),
    ("Titanic", "James Cameron", 1997, "Romance"),
    ("Avatar", "James Cameron", 2009, "Science Fiction"),
    ("Jurassic Park", "Steven Spielberg", 1993, "Adventure"),
    ("The Social Network", "David Fincher", 2010, "Drama"),
    ("The Matrix", "The Wachowskis", 1999, "Science Fiction"),
    ("Gladiator", "Ridley Scott", 2000, "Action"),
    ("Oppenheimer", "Christopher Nolan", 2023, "History"),
    ("Free Solo", "Jimmy Chin and Elizabeth Chai Vasarhelyi", 2018, "Documentary"),
    ("The Last Dance", "Jason Hehir", 2020, "Sports"),
    ("Planet Earth", "BBC", 2006, "Nature"),
    ("Blue Planet II", "BBC", 2017, "Nature"),
    ("Our Planet", "Silverback Films", 2019, "Nature"),
    ("Becoming Audiobook", "Michelle Obama", 2018, "Memoir"),
    ("Atomic Habits Audiobook", "James Clear", 2018, "Self Help"),
    ("Sapiens Audiobook", "Yuval Noah Harari", 2015, "History"),
    ("Cosmos", "Carl Sagan", 1980, "Science"),
    ("The Vietnam War", "Ken Burns and Lynn Novick", 2017, "History")
]

# Generate digital media SQL statements
for i in range(len(digital_media)):
    title, creator, year, genre = digital_media[i]

    if i < 18:
        restricted = "false"
    else:
        restricted = "true"

    sql.append(f"""
WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, author_creator, publication_year,
         genre, borrowing_restricted)
    VALUES ('{title}', 'digital_media', '{creator}',
            {year}, '{genre}', {restricted})
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT {i + 21}, item_id
FROM new_item;
""")

# Sample magazine titles
magazines = [
    "National Geographic",
    "TIME",
    "Forbes",
    "Sports Illustrated",
    "Wired",
    "Popular Mechanics",
    "Scientific American",
    "Vogue",
    "Fortune",
    "Discover"
]

# Start magazine seed numbers at 41
seed_number = 41

# Generate 20 magazines
for i in range(len(magazines)):
    title = magazines[i]

    if i < 9:
        restricted = "false"
    else:
        restricted = "true"

    for issue in range(1, 3):
        publication_date = f"2026-{issue:02d}-01"

        sql.append(f"""
WITH new_item AS (
    INSERT INTO library.library_item
        (title, item_type, issue_number, publication_date,
         borrowing_restricted)
    VALUES ('{title}', 'magazine', '{issue}',
            '{publication_date}', {restricted})
    RETURNING item_id
)
INSERT INTO seed_items (seed_number, item_id)
SELECT {seed_number}, item_id
FROM new_item;
""")

        seed_number += 1

# Select 40 unrestricted library items
loan_items = (
    list(range(1, 15)) +
    list(range(21, 35)) +
    list(range(41, 53))
)

random.shuffle(loan_items)

# Chicago calendar date at the time of loading
today = "((CURRENT_TIMESTAMP AT TIME ZONE 'America/Chicago')::date)"

# Generate 40 loans
for i in range(40):
    client_number = i + 1
    item_number = loan_items[i]
    loan_number = i + 1

    if i < 10:
        # Returned on time
        checkout_days = 30
        return_days = 20

    elif i < 20:
        # Returned late
        checkout_days = 30
        return_days = 10

    elif i < 30:
        # Currently borrowed
        checkout_days = 5
        return_days = None

    elif i < 35:
        # Due in 2 days
        checkout_days = 12
        return_days = None

    else:
        # Overdue by 6 days
        checkout_days = 20
        return_days = None

    sql.append(f"""
INSERT INTO seed_loans (seed_number, loan_id)
SELECT {loan_number}, library.checkout_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = {client_number}),

    (SELECT item_id FROM seed_items
     WHERE seed_number = {item_number}),

    (({today} - {checkout_days})::timestamp
     AT TIME ZONE 'America/Chicago')
);
""")

    # Return historical loans
    if return_days is not None:
        sql.append(f"""
SELECT library.return_item(
    (SELECT loan_id FROM seed_loans
     WHERE seed_number = {loan_number}),

    (({today} - {return_days})::timestamp
     AT TIME ZONE 'America/Chicago')
);
""")

# Generate 20 reservations
for i in range(20):
    reservation_number = i + 1
    client_number = i + 1
    item_number = loan_items[i + 20]

    sql.append(f"""
INSERT INTO seed_reservations (seed_number, reservation_id)
SELECT {reservation_number}, library.reserve_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = {client_number}),

    (SELECT item_id FROM seed_items
     WHERE seed_number = {item_number}),

    {today} - 1
);
""")
# Make 4 reservations available
for i in range(4):
    loan_number = i + 21

    sql.append(f"""
SELECT library.return_item(
    (SELECT loan_id FROM seed_loans
     WHERE seed_number = {loan_number})
);
""")

# Fulfill 3 reservations
for i in range(4, 7):
    loan_number = i + 21
    client_number = i + 1
    item_number = loan_items[i + 20]

    sql.append(f"""
SELECT library.return_item(
    (SELECT loan_id FROM seed_loans
     WHERE seed_number = {loan_number})
);
""")

    sql.append(f"""
SELECT library.checkout_item(
    (SELECT client_id FROM seed_clients
     WHERE seed_number = {client_number}),

    (SELECT item_id FROM seed_items
     WHERE seed_number = {item_number})
);
""")

# Cancel 3 reservations
for i in range(8, 11):
    sql.append(f"""
SELECT library.cancel_reservation(
    (SELECT reservation_id FROM seed_reservations
     WHERE seed_number = {i})
);
""")

# Assess fees for currently overdue loans
for i in range(36, 41):
    sql.append(f"""
SELECT library.assess_late_fee(
    (SELECT loan_id FROM seed_loans
     WHERE seed_number = {i}),
    {today}
);
""")

# Fully pay 5 late fees
for i in range(11, 16):
    sql.append(f"""
SELECT library.pay_late_fee(fee_id, amount_owed)
FROM library.late_fee
WHERE loan_id = (
    SELECT loan_id FROM seed_loans
    WHERE seed_number = {i}
);
""")

# Partially pay 5 late fees
for i in range(16, 21):
    sql.append(f"""
SELECT library.pay_late_fee(
    fee_id, ROUND(amount_owed / 2, 2)
)
FROM library.late_fee
WHERE loan_id = (
    SELECT loan_id FROM seed_loans
    WHERE seed_number = {i}
);
""")

# Generate notifications over three calendar days
for days_ago in range(2, -1, -1):
    sql.append(f"""
SELECT library.generate_notifications(
    {today} - {days_ago}
);
""")

# End SQL transaction
sql.append("COMMIT;")

# Path to the SQL file
output_path = Path(__file__).resolve().parent.parent / "sql" / "04_seed.sql"

# Write SQL statements to the file
output_path.write_text("\n".join(sql), encoding="utf-8")

print("Seed SQL generated successfully!")