import sqlite3
from pathlib import Path

# Database location
db_path = Path(__file__).resolve().parent / "Travel_database.db"

# Create and connect to the database
conn = sqlite3.connect(db_path)
conn.execute("PRAGMA foreign_keys = ON")
cursor = conn.cursor()

# Create Trip table
cursor.execute("""
CREATE TABLE IF NOT EXISTS Trip (
    Trip_ID VARCHAR(36) PRIMARY KEY NOT NULL,
    Trip_name VARCHAR(100) NOT NULL,
    Start_date DATE NOT NULL,
    End_date DATE NOT NULL,
    Trip_city VARCHAR(50) NOT NULL,
    Trip_country VARCHAR(50) NOT NULL,
    CHECK (End_date >= Start_date)
)
""")

# Create Traveler table
cursor.execute("""
CREATE TABLE IF NOT EXISTS Traveler (
    Traveler_ID VARCHAR(36) PRIMARY KEY NOT NULL,
    Traveler_name VARCHAR(100) NOT NULL,
    Traveler_contact VARCHAR(15)
)
""")

# Create Trip_Traveler table
cursor.execute("""
CREATE TABLE IF NOT EXISTS Trip_Traveler (
    Trip_ID VARCHAR(36) NOT NULL,
    Traveler_ID VARCHAR(36) NOT NULL,
    PRIMARY KEY (Trip_ID, Traveler_ID),
    FOREIGN KEY (Trip_ID) REFERENCES Trip(Trip_ID),
    FOREIGN KEY (Traveler_ID) REFERENCES Traveler(Traveler_ID)
)
""")

# Create Expense table
cursor.execute("""
CREATE TABLE IF NOT EXISTS Expense (
    Expense_ID VARCHAR(36) PRIMARY KEY NOT NULL,
    Trip_ID VARCHAR(36) NOT NULL,
    Traveler_ID VARCHAR(36) NOT NULL,
    Expense_category VARCHAR(50) NOT NULL,
    Amount DECIMAL(10,2) NOT NULL CHECK (Amount >= 0),
    FOREIGN KEY (Trip_ID, Traveler_ID)
        REFERENCES Trip_Traveler(Trip_ID, Traveler_ID)
)
""")

# Create Activity table
cursor.execute("""
CREATE TABLE IF NOT EXISTS Activity (
    Activity_ID VARCHAR(36) PRIMARY KEY NOT NULL,
    Activity_name VARCHAR(100) NOT NULL,
    Activity_category VARCHAR(50) NOT NULL,
    Activity_city VARCHAR(50) NOT NULL,
    Activity_country VARCHAR(50) NOT NULL
)
""")

# Create Trip_Activity table
cursor.execute("""
CREATE TABLE IF NOT EXISTS Trip_Activity (
    Trip_ID VARCHAR(36) NOT NULL,
    Activity_ID VARCHAR(36) NOT NULL,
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