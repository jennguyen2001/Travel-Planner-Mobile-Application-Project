//
//  ManageExpense.swift
//  Trip Travel
//
//  Created by dipu on 4/12/26.
//

import SwiftUI

struct Traveler: Decodable {
    let Traveler_ID: String
    let Traveler_name: String
    let Traveler_contact: String
}

struct TotalExpense: Decodable {
    let Total_expense: Double
    let Total_travelers: Int
    let Amount_per_person: Double
}

struct ExpenseSummary: Decodable {
    let Traveler_ID: String
    let Traveler_name: String
    let Traveler_contact: String
    let Total_paid: Double
    let Balance: Double
}

struct ManageExpense: View {
    @State private var expense_category = ""
    @State private var expense_amount = ""
    @State private var showAlert = false
    @State private var alertMessage = ""
    @State private var selected = ""
    @State private var paid_by = ""
    @State private var trips: [Trip] = []
    @State private var travelers: [Traveler] = []
    @State private var totalExpense: TotalExpense? = nil
    @State private var expenseSummary: [ExpenseSummary] = []

    var validAmount: Bool {
        guard let amount = Double(expense_amount) else {
            return false
        }

        return amount.isFinite && amount > 0
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                HStack {
                    Text("Select Trip")

                    Spacer()

                    Picker("Select Trip", selection: $selected) {
                        Text("Choose a trip").tag("")

                        ForEach(trips, id: \.Trip_ID) { trip in
                            Text(trip.Trip_name).tag(trip.Trip_ID)
                        }
                    }
                    .pickerStyle(.menu)
                    .padding()
                    .overlay(
                        RoundedRectangle(cornerRadius: 10.0)
                            .stroke(.blue, lineWidth: 2.0)
                    )
                }

                Text("Add Expense")

                TextField("Enter Expense Category", text: $expense_category)
                    .padding()
                    .overlay(
                        RoundedRectangle(cornerRadius: 10.0)
                            .stroke(.blue, lineWidth: 2.0)
                    )

                TextField("Enter Expense Amount", text: $expense_amount)
                    .padding()
                    .overlay(
                        RoundedRectangle(cornerRadius: 10.0)
                            .stroke(.blue, lineWidth: 2.0)
                    )

                HStack {
                    Text("Paid by")

                    Spacer()

                    Picker("Paid by", selection: $paid_by) {
                        Text("Choose a traveler").tag("")

                        ForEach(travelers, id: \.Traveler_ID) { traveler in
                            Text("\(traveler.Traveler_name) - \(traveler.Traveler_contact)")
                                .tag(traveler.Traveler_ID)
                        }
                    }
                    .pickerStyle(.menu)
                    .padding()
                    .overlay(
                        RoundedRectangle(cornerRadius: 10.0)
                            .stroke(.blue, lineWidth: 2.0)
                    )
                    .disabled(selected.isEmpty)
                }

                Button {
                    Task {
                        await addTripExpense()
                    }
                } label: {
                    Text("Add Expense")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .foregroundStyle(.white)
                        .background(.blue)
                        .cornerRadius(10)
                }

                Button {
                    Task {
                        await calculateTotalExpenses()
                    }
                } label: {
                    Text("Calculate Total Expense")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .foregroundStyle(.white)
                        .background(.blue)
                        .cornerRadius(10)
                }

                if let totalExpense {
                    VStack {
                        Text("Total Expense")
                        Text("$\(totalExpense.Total_expense, specifier: "%.2f")")
                            .bold()
                    }
                    .frame(maxWidth: .infinity)

                    Divider()

                    HStack {
                        VStack {
                            Text("Total Travelers")
                            Text("\(totalExpense.Total_travelers)")
                                .bold()
                        }
                        .frame(maxWidth: .infinity)

                        Divider()

                        VStack {
                            Text("Amount per Person")
                            Text("$\(totalExpense.Amount_per_person, specifier: "%.2f")")
                                .bold()
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .multilineTextAlignment(.center)
                    .font(.subheadline)
                    .frame(height: 50)
                    .padding(.horizontal)
                }

                Button {
                    Task {
                        await summaryExpense()
                    }
                } label: {
                    Text("Split Expense")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .foregroundStyle(.white)
                        .background(.blue)
                        .cornerRadius(10)
                }

                ForEach(expenseSummary, id: \.Traveler_ID) { traveler in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(.blue, lineWidth: 2)
                            .frame(height: 100)

                        HStack {
                            ZStack {
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(Color.blue.opacity(0.15))
                                    .frame(width: 100, height: 80)

                                VStack {
                                    Text(traveler.Traveler_name)
                                        .fontWeight(.bold)
                                        .foregroundStyle(.blue)

                                    Text(traveler.Traveler_contact)
                                        .font(.caption)
                                        .foregroundStyle(.blue)
                                }
                            }

                            Text("Total Paid: $\(traveler.Total_paid, specifier: "%.2f")")

                            Spacer()

                            VStack {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 10)
                                        .fill(Color.gray.opacity(0.1))
                                        .frame(width: 100, height: 40)

                                    if traveler.Balance > 0 {
                                        Text("+$\(traveler.Balance, specifier: "%.2f")")
                                            .fontWeight(.bold)
                                            .foregroundStyle(.green)

                                    } else if traveler.Balance < 0 {
                                        Text("-$\(abs(traveler.Balance), specifier: "%.2f")")
                                            .fontWeight(.bold)
                                            .foregroundStyle(.red)

                                    } else {
                                        Text("$0.00")
                                            .fontWeight(.bold)
                                            .foregroundStyle(.gray)
                                    }
                                }

                                if traveler.Balance > 0 {
                                    Text("Receive back")
                                        .font(.caption)
                                        .foregroundStyle(.green)

                                } else if traveler.Balance < 0 {
                                    Text("Pay back")
                                        .font(.caption)
                                        .foregroundStyle(.red)
                                }
                            }
                        }
                        .padding(10)
                    }
                }
            }
            .padding(20)
        }
        .task {
            await getTrip()
        }
        .task(id: selected) {
            expense_category = ""
            expense_amount = ""
            paid_by = ""
            travelers = []
            totalExpense = nil
            expenseSummary = []

            if !selected.isEmpty {
                await getTripMember()
            }
        }
        .alert("Notification", isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }

    @MainActor
    func getTrip() async {
        guard let url = URL(string: "http://127.0.0.1:5000/get_trips") else {
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"

        do {
            let (data, response) = try await URLSession.shared.data(for: request)

            if let http = response as? HTTPURLResponse,
               (200..<300).contains(http.statusCode) {

                trips = try JSONDecoder().decode([Trip].self, from: data)

            } else {
                alertMessage = "Server error. Please try again."
                showAlert = true
            }

        } catch {
            print(error)
            alertMessage = "Could not complete the request. Please try again."
            showAlert = true
        }
    }

    @MainActor
    func getTripMember() async {
        let trip_id = selected

        guard let url = URL(string: "http://127.0.0.1:5000/get_paid_by?Trip_ID=\(trip_id)") else {
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"

        do {
            let (data, response) = try await URLSession.shared.data(for: request)

            guard !Task.isCancelled, selected == trip_id else {
                return
            }

            if let http = response as? HTTPURLResponse,
               (200..<300).contains(http.statusCode) {

                travelers = try JSONDecoder().decode([Traveler].self, from: data)

            } else {
                alertMessage = "Server error. Please try again."
                showAlert = true
            }

        } catch {
            if Task.isCancelled {
                return
            }

            print(error)
            alertMessage = "Could not complete the request. Please try again."
            showAlert = true
        }
    }

    @MainActor
    func addTripExpense() async {
        guard !selected.isEmpty else {
            alertMessage = "Please select a trip."
            showAlert = true
            return
        }

        guard !expense_category.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            alertMessage = "Please enter an expense category."
            showAlert = true
            return
        }

        guard validAmount else {
            alertMessage = "Please enter a valid amount greater than 0."
            showAlert = true
            return
        }

        guard !paid_by.isEmpty else {
            alertMessage = "Please select a traveler."
            showAlert = true
            return
        }

        guard let url = URL(string: "http://127.0.0.1:5000/add_expense") else {
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"

        request.setValue("application/json",
                         forHTTPHeaderField: "Content-Type")

        let data = [
            "Trip_ID": selected,
            "Traveler_ID": paid_by,
            "Expense_category": expense_category,
            "Amount": expense_amount
        ]

        do {
            request.httpBody = try JSONEncoder().encode(data)

            let (_, response) = try await URLSession.shared.data(for: request)

            if let http = response as? HTTPURLResponse,
               (200..<300).contains(http.statusCode) {

                alertMessage = "Expense added successfully!"
                showAlert = true

                expense_category = ""
                expense_amount = ""
                selected = ""

            } else {
                alertMessage = "Server error. Please try again."
                showAlert = true
            }

        } catch {
            print(error)
            alertMessage = "Could not complete the request. Please try again."
            showAlert = true
        }
    }

    @MainActor
    func calculateTotalExpenses() async {
        let trip_id = selected

        guard !trip_id.isEmpty else {
            alertMessage = "Please select a trip."
            showAlert = true
            return
        }

        guard let url = URL(string: "http://127.0.0.1:5000/get_total_expenses?Trip_ID=\(trip_id)") else {
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"

        do {
            let (data, response) = try await URLSession.shared.data(for: request)

            if let http = response as? HTTPURLResponse,
               (200..<300).contains(http.statusCode) {

                totalExpense = try JSONDecoder().decode(TotalExpense.self, from: data)

            } else {
                alertMessage = "Server error. Please try again."
                showAlert = true
            }

        } catch {
            print(error)
            alertMessage = "Could not complete the request. Please try again."
            showAlert = true
        }
    }

    @MainActor
    func summaryExpense() async {
        let trip_id = selected

        guard !trip_id.isEmpty else {
            alertMessage = "Please select a trip."
            showAlert = true
            return
        }

        guard let url = URL(string: "http://127.0.0.1:5000/get_expenses_summary?Trip_ID=\(trip_id)") else {
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"

        do {
            let (data, response) = try await URLSession.shared.data(for: request)

            if let http = response as? HTTPURLResponse,
               (200..<300).contains(http.statusCode) {

                expenseSummary = try JSONDecoder().decode([ExpenseSummary].self, from: data)

            } else {
                alertMessage = "Server error. Please try again."
                showAlert = true
            }

        } catch {
            print(error)
            alertMessage = "Could not complete the request. Please try again."
            showAlert = true
        }
    }
}

#Preview {
    ManageExpense()
}
