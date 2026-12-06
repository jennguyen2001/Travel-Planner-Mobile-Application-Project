//
//  ContentView.swift
//  Trip Travel
//
//  Created by dipu on 3/12/26.
//

import SwiftUI

struct ManageTrip: View {
    @State private var trip_name = ""
    @State private var start_date = Date()
    @State private var end_date = Date()
    @State private var city_name = ""
    @State private var country_name = ""
    @State private var showAlert = false
    @State private var alertMessage = ""

    var body: some View {
        VStack(spacing: 16) {
            Text("Trip Name")

            TextField("Enter Your Trip Name", text: $trip_name)
                .padding()
                .overlay(
                    RoundedRectangle(cornerRadius: 10.0)
                        .stroke(.blue, lineWidth: 2.0)
                )

            DatePicker("Start Date", selection: $start_date,
                       displayedComponents: .date)

            DatePicker("End Date", selection: $end_date,
                       displayedComponents: .date)

            Text("City")

            TextField("Enter city", text: $city_name)
                .padding()
                .overlay(
                    RoundedRectangle(cornerRadius: 10.0)
                        .stroke(.blue, lineWidth: 2.0)
                )

            Text("Country")

            TextField("Enter country", text: $country_name)
                .padding()
                .overlay(
                    RoundedRectangle(cornerRadius: 10.0)
                        .stroke(.blue, lineWidth: 2.0)
                )

            Button {
                Task {
                    await addTrip()
                }
            } label: {
                Text("Add trip")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .foregroundStyle(.white)
                    .background(.blue)
                    .cornerRadius(10)
            }
        }
        .padding(20)
        .alert("Notification", isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }

    @MainActor
    func addTrip() async {
        guard !trip_name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                alertMessage = "Please enter a trip name."
                showAlert = true
                return
            }

            guard Calendar.current.startOfDay(for: end_date) >=
                  Calendar.current.startOfDay(for: start_date) else {
                alertMessage = "End date cannot be earlier than start date."
                showAlert = true
                return
            }

            guard !city_name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                alertMessage = "Please enter a city."
                showAlert = true
                return
            }

            guard !country_name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                alertMessage = "Please enter a country."
                showAlert = true
                return
            }

        guard let url = URL(string: "http://127.0.0.1:5000/add_trip") else {
            return
        }

        var request = URLRequest(url: url)

        request.httpMethod = "POST"
        request.setValue("application/json",
                         forHTTPHeaderField: "Content-Type")

        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"

        let data = [
            "Trip_name": trip_name,
            "Start_date": formatter.string(from: start_date),
            "End_date": formatter.string(from: end_date),
            "Trip_city": city_name,
            "Trip_country": country_name
        ]

        do {
            request.httpBody = try JSONEncoder().encode(data)

            let (_, response) = try await URLSession.shared.data(for: request)

            if let http = response as? HTTPURLResponse,
               (200..<300).contains(http.statusCode) {

                alertMessage = "Trip added successfully!"
                showAlert = true

                trip_name = ""
                start_date = Date()
                end_date = Date()
                city_name = ""
                country_name = ""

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
    ManageTrip()
}
