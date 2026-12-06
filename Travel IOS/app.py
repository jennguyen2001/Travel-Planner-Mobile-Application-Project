from flask import Flask, request, jsonify
import sqlite3
import uuid
from pathlib import Path

app = Flask(__name__)

# Database location
db_path = Path(__file__).resolve().parent / "Travel_database.db"

# Connect to database
def get_db_connection():
    conn = sqlite3.connect(db_path)
    conn.row_factory = sqlite3.Row
    conn.execute("PRAGMA foreign_keys = ON")
    return conn


@app.route("/get_trips", methods=["GET"])
def get_trips():
    conn = get_db_connection()

    try:
        trips = conn.execute(
            """SELECT Trip_ID, Trip_name
            FROM Trip"""
        ).fetchall()

        return jsonify([dict(trip) for trip in trips]), 200

    except sqlite3.Error as e:
        print(f"Database error occurred: {e}")
        return jsonify({"error": "Failed to get trips"}), 500

    finally:
        conn.close()


@app.route("/get_paid_by", methods=["GET"])
def get_paid_by():
    trip_id = request.args.get("Trip_ID")

    if not trip_id:
        return jsonify({"error": "Trip_ID is required"}), 400

    conn = get_db_connection()

    try:
        trip_travelers = conn.execute(
            """SELECT Traveler.Traveler_ID, Traveler.Traveler_name, Traveler.Traveler_contact
            FROM Trip_Traveler
            JOIN Traveler
            ON Trip_Traveler.Traveler_ID = Traveler.Traveler_ID
            WHERE Trip_Traveler.Trip_ID = ?""",
            (trip_id,)
        ).fetchall()

        return jsonify([dict(traveler) for traveler in trip_travelers]), 200

    except sqlite3.Error as e:
        print(f"Database error occurred: {e}")
        return jsonify({"error": "Failed to get trip travelers"}), 500

    finally:
        conn.close()


@app.route("/get_total_expenses", methods=["GET"])
def get_total_expenses():
    trip_id = request.args.get("Trip_ID")

    if not trip_id:
        return jsonify({"error": "Trip_ID is required"}), 400

    conn = get_db_connection()

    try:
        total_expense = conn.execute(
            """
            SELECT ROUND(COALESCE(SUM(Amount), 0), 2) AS Total_expense
            FROM Expense
            WHERE Trip_ID = ?
            """,
            (trip_id,)
        ).fetchone()["Total_expense"]

        total_travelers = conn.execute(
            """
            SELECT COUNT(Traveler_ID) AS Total_travelers
            FROM Trip_Traveler
            WHERE Trip_ID = ?
            """,
            (trip_id,)
        ).fetchone()["Total_travelers"]

        amount_per_person = (
            round(total_expense / total_travelers, 2)
            if total_travelers > 0 else 0
        )

        return jsonify({
            "Total_expense": total_expense,
            "Total_travelers": total_travelers,
            "Amount_per_person": amount_per_person
        }), 200

    except sqlite3.Error as e:
        print(f"Database error occurred: {e}")
        return jsonify({"error": "Failed to get total expenses"}), 500

    finally:
        conn.close()


@app.route("/get_expenses_summary", methods=["GET"])
def get_expenses_summary():
    trip_id = request.args.get("Trip_ID")

    if not trip_id:
        return jsonify({"error": "Trip_ID is required"}), 400

    conn = get_db_connection()

    try:
        travelers_total_paid = conn.execute(
            """
            SELECT Traveler.Traveler_ID,
                   Traveler.Traveler_name,
                   Traveler.Traveler_contact,
                   ROUND(COALESCE(SUM(Expense.Amount), 0), 2) AS Total_paid
            FROM Trip_Traveler
            JOIN Traveler
                ON Trip_Traveler.Traveler_ID = Traveler.Traveler_ID
            LEFT JOIN Expense
                ON Trip_Traveler.Traveler_ID = Expense.Traveler_ID
                AND Trip_Traveler.Trip_ID = Expense.Trip_ID
            WHERE Trip_Traveler.Trip_ID = ?
            GROUP BY Traveler.Traveler_ID, Traveler.Traveler_name, Traveler.Traveler_contact
            ORDER BY Total_paid DESC
            """,
            (trip_id,)
        ).fetchall()

        total_expense = conn.execute(
            """
            SELECT ROUND(COALESCE(SUM(Amount), 0), 2) AS Total_expense
            FROM Expense
            WHERE Trip_ID = ?
            """,
            (trip_id,)
        ).fetchone()["Total_expense"]

        total_travelers = len(travelers_total_paid)

        amount_per_person = (
            total_expense / total_travelers
            if total_travelers > 0 else 0
        )

        travelers_summary = []

        for traveler in travelers_total_paid:
            traveler = dict(traveler)

            traveler["Balance"] = round(
                traveler["Total_paid"] - amount_per_person, 2
            )

            travelers_summary.append(traveler)

        return jsonify(travelers_summary), 200

    except sqlite3.Error as e:
        print(f"Database error occurred: {e}")
        return jsonify({"error": "Failed to get expenses summary"}), 500

    finally:
        conn.close()

@app.route("/get_categories", methods=["GET"])
def get_categories():
    conn = get_db_connection()

    try:
        categories = conn.execute(
            """SELECT DISTINCT Activity_category
            FROM Activity"""
        ).fetchall()

        return jsonify([dict(category) for category in categories]), 200

    except sqlite3.Error as e:
        print(f"Database error occurred: {e}")
        return jsonify({"error": "Failed to get categories"}), 500

    finally:
        conn.close()

@app.route("/get_database_activity", methods=["GET"])
def get_database_activity():
    trip_id = request.args.get("Trip_ID")
    category = request.args.get("Activity_category")

    if not trip_id:
        return jsonify({"error": "Trip_ID is required"}), 400

    if not category:
        return jsonify({"error": "Activity's category is required"}), 400

    conn = get_db_connection()

    try:
        suggested_activities = conn.execute(
            """SELECT Activity.Activity_ID, Activity.Activity_name
            FROM Activity
            JOIN Trip
            ON Activity.Activity_city = Trip.Trip_city
            AND Activity.Activity_country = Trip.Trip_country
            WHERE Trip.Trip_ID = ?
            AND Activity.Activity_category = ?""",
            (trip_id,category)
        ).fetchall()

        return jsonify([dict(activities) for activities in suggested_activities]), 200

    except sqlite3.Error as e:
        print(f"Database error occurred: {e}")
        return jsonify({"error": "Failed to get similar activities"}), 500

    finally:
        conn.close()

@app.route("/get_trip_activity", methods=["GET"])
def get_trip_activity():
    trip_id = request.args.get("Trip_ID")

    if not trip_id:
        return jsonify({"error": "Trip_ID is required"}), 400


    conn = get_db_connection()

    try:
        trip_activities = conn.execute(
            """SELECT Activity.Activity_ID, Activity.Activity_name
            FROM Activity
            JOIN Trip_Activity
            ON Activity.Activity_ID = Trip_Activity.Activity_ID
            WHERE Trip_Activity.Trip_ID = ?""",
            (trip_id,)
        ).fetchall()

        return jsonify([dict(activities) for activities in trip_activities]), 200

    except sqlite3.Error as e:
        print(f"Database error occurred: {e}")
        return jsonify({"error": "Failed to get trip activities"}), 500

    finally:
        conn.close()


@app.route("/add_trip", methods=["POST"])
def add_trip():
    if not request.is_json:
        return jsonify({"error": "Content-Type must be application/json"}), 415

    data = request.get_json(silent=True)
    if not data:
        return jsonify({"error": "Malformed or empty JSON body"}), 400

    required = ["Trip_name", "Start_date", "End_date", "Trip_city", "Trip_country"]

    missing = [f for f in required if f not in data or not str(data[f]).strip()]

    if missing:
        return jsonify({"error": f"Missing required fields: {', '.join(missing)}"}), 400

    if data["End_date"] < data["Start_date"]:
        return jsonify({"error": "End_date must be >= Start_date"}), 400

    trip_id = str(uuid.uuid4())

    conn = get_db_connection()

    try:
        conn.execute(
            """INSERT INTO Trip
            (Trip_ID, Trip_name, Start_date, End_date, Trip_city, Trip_country)
            VALUES (?, ?, ?, ?, ?, ?)""",
            (
                trip_id,
                data["Trip_name"].strip(),
                data["Start_date"],
                data["End_date"],
                data["Trip_city"].strip(),
                data["Trip_country"].strip()
            )
        )

        conn.commit()

    except sqlite3.Error as e:
        conn.rollback()
        print(f"Database error occurred: {e}")
        return jsonify({"error": "Failed to add trip"}), 500

    finally:
        conn.close()

    return jsonify({
        "message": "Added successfully",
        "Trip_ID": trip_id
    }), 201


@app.route("/add_trip_member", methods=["POST"])
def add_trip_member():
    if not request.is_json:
        return jsonify({"error": "Content-Type must be application/json"}), 415

    data = request.get_json(silent=True)
    if not data:
        return jsonify({"error": "Malformed or empty JSON body"}), 400

    required = ["Trip_ID", "Traveler_name", "Traveler_contact"]

    missing = [f for f in required if f not in data or not str(data[f]).strip()]

    if missing:
        return jsonify({"error": f"Missing required fields: {', '.join(missing)}"}), 400

    conn = get_db_connection()

    try:
        # Check if traveler already exists
        traveler = conn.execute(
            """SELECT Traveler_ID
            FROM Traveler
            WHERE Traveler_name = ?
            AND Traveler_contact = ?""",
            (
                data["Traveler_name"].strip(),
                data["Traveler_contact"].strip()
            )
        ).fetchone()

        if traveler:
            traveler_id = traveler["Traveler_ID"]

        else:
            traveler_id = str(uuid.uuid4())

            conn.execute(
                """INSERT INTO Traveler
                (Traveler_ID, Traveler_name, Traveler_contact)
                VALUES (?, ?, ?)""",
                (
                    traveler_id,
                    data["Traveler_name"].strip(),
                    data["Traveler_contact"].strip()
                )
            )

        # Check if traveler already belongs to this trip
        member = conn.execute(
            """SELECT Traveler_ID
            FROM Trip_Traveler
            WHERE Trip_ID = ?
            AND Traveler_ID = ?""",
            (
                data["Trip_ID"].strip(),
                traveler_id
            )
        ).fetchone()

        if member:
            return jsonify({
                "error": "Traveler already exists in this trip"
            }), 409

        # Add traveler to the trip
        conn.execute(
            """INSERT INTO Trip_Traveler
            (Trip_ID, Traveler_ID)
            VALUES (?, ?)""",
            (
                data["Trip_ID"].strip(),
                traveler_id
            )
        )

        conn.commit()

    except sqlite3.Error as e:
        conn.rollback()
        print(f"Database error occurred: {e}")
        return jsonify({"error": "Failed to add trip member"}), 500

    finally:
        conn.close()

    return jsonify({
        "message": "Member added successfully",
        "Traveler_ID": traveler_id
    }), 201


@app.route("/add_expense", methods=["POST"])
def add_expense():
    if not request.is_json:
        return jsonify({"error": "Content-Type must be application/json"}), 415

    data = request.get_json(silent=True)
    if not data:
        return jsonify({"error": "Malformed or empty JSON body"}), 400

    required = ["Trip_ID", "Traveler_ID", "Expense_category", "Amount"]

    missing = [f for f in required if f not in data or not str(data[f]).strip()]

    if missing:
        return jsonify({"error": f"Missing required fields: {', '.join(missing)}"}), 400

    # Convert Amount input to float and round to 2 decimal places
    try:
        amount = round(float(data["Amount"]), 2)
    except (ValueError, TypeError):
        return jsonify({"error": "Invalid amount"}), 400

    # Ensure Amount is > 0
    if amount <= 0:
        return jsonify({"error": "Amount must be > 0"}), 400

    expense_id = str(uuid.uuid4())

    conn = get_db_connection()

    try:
        conn.execute(
            """INSERT INTO Expense
            (Expense_ID, Trip_ID, Traveler_ID, Expense_category, Amount)
            VALUES (?, ?, ?, ?, ?)""",
            (
                expense_id,
                data["Trip_ID"].strip(),
                data["Traveler_ID"].strip(),
                data["Expense_category"].strip(),
                amount
            )
        )

        conn.commit()

    except sqlite3.Error as e:
        conn.rollback()
        print(f"Database error occurred: {e}")
        return jsonify({"error": "Failed to add expense"}), 500

    finally:
        conn.close()

    return jsonify({
        "message": "Expense added successfully",
        "Expense_ID": expense_id
    }), 201

@app.route("/add_trip_activity", methods=["POST"])
def add_trip_activity():
    if not request.is_json:
        return jsonify({"error": "Content-Type must be application/json"}), 415

    data = request.get_json(silent=True)
    if not data:
        return jsonify({"error": "Malformed or empty JSON body"}), 400

    required = ["Trip_ID", "Activity_ID"]

    missing = [f for f in required if f not in data or not str(data[f]).strip()]

    if missing:
        return jsonify({"error": f"Missing required fields: {', '.join(missing)}"}), 400

    trip_id = data["Trip_ID"].strip()
    activity_id = data["Activity_ID"].strip()

    conn = get_db_connection()

    try:
        activity = conn.execute(
            """SELECT Activity_ID
            FROM Trip_Activity
            WHERE Trip_ID = ?
            AND Activity_ID = ?""",
            (
                trip_id,
                activity_id
            )
        ).fetchone()

        if activity:
            return jsonify({
                "error": "Activity already exists in this trip"
            }), 409

        conn.execute(
            """INSERT INTO Trip_Activity
            (Trip_ID, Activity_ID)
            VALUES (?, ?)""",
            (
                trip_id,
                activity_id
            )
        )

        conn.commit()

    except sqlite3.Error as e:
        conn.rollback()
        print(f"Database error occurred: {e}")
        return jsonify({"error": "Failed to add activity to trip"}), 500

    finally:
        conn.close()

    return jsonify({
        "message": "Added successfully",
        "Trip_ID": trip_id,
        "Activity_ID": activity_id
    }), 201

if __name__ == "__main__":
    app.run(debug=True, port=5000)