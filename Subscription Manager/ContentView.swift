//
//  ContentView.swift
//  Subscription Manager
//
//  Created by Bobby on 4/2/26.
//

import SwiftUI

struct SubscriptionEntry: Identifiable, Codable, Equatable {
    var id = UUID()
    var name: String
    var price: String
}

struct ContentView: View {
    private static let savedSubscriptionsKey = "savedSubscriptions"

    @State private var subscriptions = Self.loadSubscriptions()

    var totalMonthlyCost: Double {
        subscriptions.reduce(0) { total, subscription in
            total + (Double(subscription.price) ?? 0)
        }
    }

    static func loadSubscriptions() -> [SubscriptionEntry] {
        guard
            let data = UserDefaults.standard.data(forKey: savedSubscriptionsKey),
            let decodedSubscriptions = try? JSONDecoder().decode([SubscriptionEntry].self, from: data),
            !decodedSubscriptions.isEmpty
        else {
            return [SubscriptionEntry(name: "", price: "")]
        }

        return decodedSubscriptions
    }

    func saveSubscriptions() {
        guard let encodedSubscriptions = try? JSONEncoder().encode(subscriptions) else {
            return
        }

        UserDefaults.standard.set(encodedSubscriptions, forKey: Self.savedSubscriptionsKey)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack {
                Spacer()

                Text("Subscription Manager")
                    .font(.largeTitle)
                    .fontWeight(.bold)

                Spacer()
            }

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    ForEach(subscriptions.indices, id: \.self) { index in
                        HStack {
                            TextField("Subscription name", text: $subscriptions[index].name)
                                .textFieldStyle(.roundedBorder)

                            Spacer()

                            TextField("0.00", text: $subscriptions[index].price)
                                .textFieldStyle(.roundedBorder)
                                .multilineTextAlignment(.trailing)
                                .frame(width: 110)
                        }
                        .padding(.horizontal, 10)
                    }

                    HStack {
                        Spacer()

                        Button {
                            subscriptions.append(SubscriptionEntry(name: "", price: ""))
                        } label: {
                            Image(systemName: "plus")
                                .font(.headline)
                                .frame(width: 32, height: 32)
                        }
                        .buttonStyle(.borderedProminent)

                        Spacer()
                    }
                }
                .padding(.top, 10)
            }

            Spacer()

            HStack {
                Text("Monthly Total")
                    .font(.headline)

                Spacer()

                Text(totalMonthlyCost, format: .number.precision(.fractionLength(2)))
                    .font(.title3)
                    .fontWeight(.semibold)
                    .monospacedDigit()
                    .frame(width: 110, alignment: .trailing)
            }
        }
        .padding()
        .frame(minWidth: 420, minHeight: 320)
        .onChange(of: subscriptions, initial: false) {
            saveSubscriptions()
        }
    }
}

#Preview {
    ContentView()
}
