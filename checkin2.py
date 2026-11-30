import sqlite3

# Create and connect to the database
conn = sqlite3.connect("Travel_database.db")
conn.execute("PRAGMA foreign_keys = ON")
cursor = conn.cursor()

# Create Trip table
cursor.execute("""
CREATE TABLE IF NOT EXISTS Trip (
    Trip_ID VARCHAR(10) PRIMARY KEY NOT NULL,
    Start_date DATE,
    End_date DATE,
    City VARCHAR(50),
    Country VARCHAR(50)
)
""")

# Create Traveler table
cursor.execute("""
CREATE TABLE IF NOT EXISTS Traveler (
    Traveler_ID VARCHAR(10) PRIMARY KEY NOT NULL,
    Traveler_name VARCHAR(100),
    Traveler_contact VARCHAR(15)
)
""")

# Create Trip_Traveler table
cursor.execute("""
CREATE TABLE IF NOT EXISTS Trip_Traveler (
    Trip_ID VARCHAR(10) NOT NULL,
    Traveler_ID VARCHAR(10) NOT NULL,
    PRIMARY KEY (Trip_ID, Traveler_ID),
    FOREIGN KEY (Trip_ID) REFERENCES Trip(Trip_ID),
    FOREIGN KEY (Traveler_ID) REFERENCES Traveler(Traveler_ID)
)
""")

# Create Expense table
cursor.execute("""
CREATE TABLE IF NOT EXISTS Expense (
    Expense_ID VARCHAR(10) PRIMARY KEY NOT NULL,
    Trip_ID VARCHAR(10) NOT NULL,
    Traveler_ID VARCHAR(10) NOT NULL,
    Expense_category VARCHAR(50),
    Amount DECIMAL(10,2) CHECK (Amount >= 0),
    FOREIGN KEY (Trip_ID, Traveler_ID)
        REFERENCES Trip_Traveler(Trip_ID, Traveler_ID)
)
""")

# Create Activity table
cursor.execute("""
CREATE TABLE IF NOT EXISTS Activity (
    Activity_ID VARCHAR(10) PRIMARY KEY NOT NULL,
    Activity_name VARCHAR(100),
    Activity_category VARCHAR(50),
    Activity_city VARCHAR(50),
    Activity_country VARCHAR(50)
)
""")

# Create Trip_Activity table
cursor.execute("""
CREATE TABLE IF NOT EXISTS Trip_Activity (
    Trip_ID VARCHAR(10) NOT NULL,
    Activity_ID VARCHAR(10) NOT NULL,
    PRIMARY KEY (Trip_ID, Activity_ID),
    FOREIGN KEY (Trip_ID) REFERENCES Trip(Trip_ID),
    FOREIGN KEY (Activity_ID) REFERENCES Activity(Activity_ID)
)
""")

# Save changes
conn.commit()

# Close connection
conn.close()

print("Database created successfully!")