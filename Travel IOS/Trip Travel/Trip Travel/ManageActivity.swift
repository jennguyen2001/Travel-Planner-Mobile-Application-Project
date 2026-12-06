//
//  ManageActivity.swift
//  Trip Travel
//
//  Created by dipu on 5/12/26.
//

import SwiftUI

struct Category: Decodable {
    let Activity_category: String
}

struct Activity: Decodable {
    let Activity_ID: String
    let Activity_name: String
}

struct ManageActivity: View {
    @State private var selected = ""
    @State private var selected_category = ""
    @State private var trips: [Trip] = []
    @State private var categories: [Category] = []
    @State private var activities: [Activity] = []
    @State private var tripActivities: [Activity] = []
    @State private var showAlert = false
    @State private var alertMessage = ""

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

                HStack {
                    Text("Select Category")

                    Spacer()

                    Picker("Select Category", selection: $selected_category) {
                        Text("Choose a category").tag("")

                        ForEach(categories, id: \.Activity_category) { category in
                            Text(category.Activity_category).tag(category.Activity_category)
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
                        await findActivity()
                    }
                } label: {
                    Text("Find activity")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .foregroundStyle(.white)
                        .background(.blue)
                        .cornerRadius(10)
                }

                ForEach(activities, id: \.Activity_ID) { activity in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(.blue, lineWidth: 2)
                            .frame(height: 100)

                        HStack {
                            ZStack {
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(Color.blue.opacity(0.15))
                                    .frame(height: 80)

                                VStack {
                                    Text(activity.Activity_name)
                                        .fontWeight(.bold)
                                        .foregroundStyle(.blue)
                                        .lineLimit(1)
                                }
                            }

                            Spacer()

                            Button {
                                Task {
                                    await addActivity(activity.Activity_ID)
                                }
                            } label: {
                                VStack {
                                    Image(systemName: "plus.circle.fill")
                                        .font(.largeTitle)
                                        .foregroundStyle(.blue)

                                    Text("Add to selected trip")
                                        .font(.caption2)
                                        .foregroundStyle(.blue)
                                }
                            }
                        }
                        .padding(10)
                    }
                }

                Button {
                    Task {
                        await viewActivity()
                    }
                } label: {
                    Text("View Trip Activities")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .foregroundStyle(.white)
                        .background(.blue)
                        .cornerRadius(10)
                }

                ForEach(tripActivities, id: \.Activity_ID) { activity in
                    Text(activity.Activity_name)
                        .fontWeight(.bold)
                        .foregroundStyle(.blue)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(.blue, lineWidth: 2)
                        )
                }
            }
            .padding(20)
        }
        .task {
            await getTrip()
            await getCategory()
        }
        .task(id: selected) {
            selected_category = ""
            activities = []
            tripActivities = []
        }
        .task(id: selected_category) {
            activities = []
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
    func getCategory() async {
        guard let url = URL(string: "http://127.0.0.1:5000/get_categories") else {
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"

        do {
            let (data, response) = try await URLSession.shared.data(for: request)

            if let http = response as? HTTPURLResponse,
               (200..<300).contains(http.statusCode) {

                categories = try JSONDecoder().decode([Category].self, from: data)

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
    func findActivity() async {
        guard !selected.isEmpty else {
            alertMessage = "Please select a trip."
            showAlert = true
            return
        }

        guard !selected_category.isEmpty else {
            alertMessage = "Please select a category."
            showAlert = true
            return
        }

        let trip_id = selected
        let category = selected_category

        guard let url = URL(string: "http://127.0.0.1:5000/get_database_activity?Trip_ID=\(trip_id)&Activity_category=\(category)") else {
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"

        do {
            let (data, response) = try await URLSession.shared.data(for: request)

            guard selected == trip_id, selected_category == category else {
                return
            }

            if let http = response as? HTTPURLResponse,
               (200..<300).contains(http.statusCode) {

                activities = try JSONDecoder().decode([Activity].self, from: data)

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
    func addActivity(_ activity_id: String) async {
        guard !selected.isEmpty else {
            alertMessage = "Please select a trip."
            showAlert = true
            return
        }

        guard let url = URL(string: "http://127.0.0.1:5000/add_trip_activity") else {
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json",
                         forHTTPHeaderField: "Content-Type")

        let data = [
            "Trip_ID": selected,
            "Activity_ID": activity_id
        ]

        do {
            request.httpBody = try JSONEncoder().encode(data)

            let (_, response) = try await URLSession.shared.data(for: request)

            if let http = response as? HTTPURLResponse,
               (200..<300).contains(http.statusCode) {

                alertMessage = "Activity added successfully!"
                showAlert = true

            } else if let http = response as? HTTPURLResponse,
                      http.statusCode == 409 {

                alertMessage = "Activity already exists in this trip."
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

    @MainActor
    func viewActivity() async {
        guard !selected.isEmpty else {
            alertMessage = "Please select a trip."
            showAlert = true
            return
        }

        let trip_id = selected

        guard let url = URL(string: "http://127.0.0.1:5000/get_trip_activity?Trip_ID=\(trip_id)") else {
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"

        do {
            let (data, response) = try await URLSession.shared.data(for: request)

            guard selected == trip_id else {
                return
            }

            if let http = response as? HTTPURLResponse,
               (200..<300).contains(http.statusCode) {

                tripActivities = try JSONDecoder().decode([Activity].self, from: data)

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
    ManageActivity()
}
