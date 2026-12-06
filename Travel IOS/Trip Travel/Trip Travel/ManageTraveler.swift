//
//  ManageTraveler.swift
//  Trip Travel
//
//  Created by dipu on 4/12/26.
//

import SwiftUI

struct Trip: Decodable {
    let Trip_ID: String
    let Trip_name: String
}

struct ManageTraveler: View {
    @State private var member_name = ""
    @State private var member_contact = ""
    @State private var showAlert = false
    @State private var alertMessage = ""
    @State private var selected = ""
    @State private var trips: [Trip] = []

    var body: some View {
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

            Text("Add Member")

            TextField("Enter Traveler Name", text: $member_name)
                .padding()
                .overlay(
                    RoundedRectangle(cornerRadius: 10.0)
                        .stroke(.blue, lineWidth: 2.0)
                )

            TextField("Enter Traveler Contact", text: $member_contact)
                .padding()
                .overlay(
                    RoundedRectangle(cornerRadius: 10.0)
                        .stroke(.blue, lineWidth: 2.0)
                )

            Button {
                Task {
                    await addTripMember()
                }
            } label: {
                Text("Add Member")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .foregroundStyle(.white)
                    .background(.blue)
                    .cornerRadius(10)
            }
        }
        .padding(20)
        .task {
            await getTrip()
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
    func addTripMember() async {
        guard !selected.isEmpty else {
            alertMessage = "Please select a trip."
            showAlert = true
            return
        }

        guard !member_name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            alertMessage = "Please enter a traveler name."
            showAlert = true
            return
        }

        guard !member_contact.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            alertMessage = "Please enter a traveler contact."
            showAlert = true
            return
        }

        guard let url = URL(string: "http://127.0.0.1:5000/add_trip_member") else {
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"

        request.setValue("application/json",
                         forHTTPHeaderField: "Content-Type")

        let data = [
            "Trip_ID": selected,
            "Traveler_name": member_name,
            "Traveler_contact": member_contact
        ]

        do {
            request.httpBody = try JSONEncoder().encode(data)

            let (_, response) = try await URLSession.shared.data(for: request)

            if let http = response as? HTTPURLResponse,
               (200..<300).contains(http.statusCode) {

                alertMessage = "Member added successfully!"
                showAlert = true

                member_name = ""
                member_contact = ""

            } else if let http = response as? HTTPURLResponse,
                      http.statusCode == 409 {

                alertMessage = "Traveler already exists in this trip."
                showAlert = true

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
    ManageTraveler()
}
