//
//  ContentView.swift
//  BetterRest
//
//  Created by kenneth pole on 1/29/26.
//
import CoreML
import SwiftUI

struct ContentView: View {
    @State private var wakeUp = defaultWakeTime
    @State private var sleepAmount = 8.0
    @State private var sleepQuality: Int = 5
    @State private var coffeeAmount = 1

    @State private var alertTitle = ""
    @State private var alertMessage = ""
    @State private var showingAlert: Bool = false

    static var defaultWakeTime: Date {
        var components = DateComponents()
        components.hour = 7
        components.minute = 0
        return Calendar.current.date(from: components) ?? Date.now
    }
    var body: some View {
        NavigationStack {
            Form {
                VStack(alignment: .leading, spacing: 2) {
                    Text("When do you want to wake up?").font(.headline)
                    DatePicker(
                        "Please enter a time",
                        selection: $wakeUp,
                        displayedComponents: .hourAndMinute
                    ).labelsHidden().environment(
                        \.locale,
                        Locale(identifier: "en_PH")
                    )
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text("Desired amount of sleep").font(.headline)
                    Stepper(
                        "\(sleepAmount.formatted()) hours",
                        value: $sleepAmount,
                        in: 4...12,
                        step: 0.25
                    )
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text("Daily coffee intake per day").font(.headline)
                    Stepper(
                        "^[\(coffeeAmount) cups](inflect: true)",  //add plural on cup word
                        value: $coffeeAmount,
                        in: 1...10
                    )
                }
            }.navigationTitle("Better Rest")
                .toolbar {
                    Button("Calculate", action: calculateBedTime)
                }.alert(alertTitle, isPresented: $showingAlert) {
                    Button("Ok") {}
                } message: {
                    Text(alertMessage)
                }

        }
    }
    func calculateBedTime() {
        do {
            let config = MLModelConfiguration()
            let model = try BetterRestTrainedData(configuration: config)
            let components = Calendar.current.dateComponents(
                [.hour, .minute],
                from: wakeUp
            )
            let hour = (components.hour ?? 0) * 60 * 60
            let minutes = (components.minute ?? 0) * 60

            let prediction = try model.prediction(
                wake: Double(hour + minutes),
                estimatedSleep: sleepAmount,
                coffee: Double(coffeeAmount)
            )

            let sleepTime = wakeUp - prediction.actualSleep
            alertTitle = "Your ideal bedtime is"
            alertMessage = sleepTime.formatted(
                .dateTime
                    .hour(.defaultDigits(amPM: .abbreviated))
                    .minute()
            )
        } catch {
            alertTitle = "Error"
            alertMessage = "Failed to perform prediction."
        }
        showingAlert = true
    }
}

#Preview {
    ContentView()
}
