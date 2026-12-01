import sqlite3

# Create and connect to the database
conn = sqlite3.connect("CheckIn1.db")
conn.execute("PRAGMA foreign_keys = ON")
cursor = conn.cursor()

# Create Trip table before normalization
cursor.execute("""
CREATE TABLE IF NOT EXISTS Trip (
    Trip_ID VARCHAR(10) NOT NULL,
    Traveler_ID VARCHAR(10) NOT NULL,
    Traveler_name VARCHAR(100),
    Traveler_contact VARCHAR(15),
    Start_date DATE,
    End_date DATE,
    City VARCHAR(50),
    Country VARCHAR(50),
    PRIMARY KEY (Trip_ID, Traveler_ID)
)
""")

# Create Expense table before normalization
cursor.execute("""
CREATE TABLE IF NOT EXISTS Expense (
    Expense_ID VARCHAR(10) PRIMARY KEY NOT NULL,
    Trip_ID VARCHAR(10) NOT NULL,
    Traveler_ID VARCHAR(10) NOT NULL,
    Expense_category VARCHAR(50),
    Amount DECIMAL(10,2) CHECK (Amount >= 0),
    FOREIGN KEY (Trip_ID, Traveler_ID)
        REFERENCES Trip (Trip_ID, Traveler_ID)
)
""")

# Create Activity table before normalization
cursor.execute("""
CREATE TABLE IF NOT EXISTS Activity (
    Activity_ID VARCHAR(10) NOT NULL,
    Trip_ID VARCHAR(10) NOT NULL,
    Activity_name VARCHAR(100),
    Activity_category VARCHAR(50),
    Activity_city VARCHAR(50),
    Activity_country VARCHAR(50),
    PRIMARY KEY (Activity_ID, Trip_ID)
)
""")

# Save changes
conn.commit()

# Close connection
conn.close()

print("Database created successfully!")