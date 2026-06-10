import SwiftUI

struct BookingsView: View {
    @Environment(AppState.self) private var appState
    @State private var liveBooking: DateBooking?
    @State private var ratingBooking: DateBooking?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    if appState.upcomingBookings.isEmpty && appState.pastBookings.isEmpty {
                        emptyState
                    }
                    if !appState.upcomingBookings.isEmpty {
                        SectionHeader(title: "Upcoming")
                        ForEach(appState.upcomingBookings) { booking in
                            BookingCard(booking: booking) {
                                appState.startLiveDate(booking)
                                liveBooking = appState.liveDate
                            }
                        }
                    }
                    if !appState.pastBookings.isEmpty {
                        SectionHeader(title: "Past dates")
                        ForEach(appState.pastBookings) { booking in
                            PastBookingRow(booking: booking) {
                                ratingBooking = booking
                            }
                        }
                    }
                }
                .padding(20)
            }
            .t42Screen()
            .navigationTitle("Bookings")
            .navigationBarTitleDisplayMode(.inline)
        }
        .fullScreenCover(item: $liveBooking) { booking in
            LiveDateSafetyView(
                booking: booking,
                trustedContact: appState.currentUser.trustedContact)
        }
        .sheet(item: $ratingBooking) { booking in
            PostDateFeedbackView(booking: booking)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "calendar.badge.plus")
                .font(.system(size: 52))
                .foregroundStyle(T42.purple)
            Text("Nothing on the calendar")
                .font(T42.display(22))
                .foregroundStyle(T42.textPrimary)
            Text("Confirmed dates appear here with every detail handled.")
                .font(.subheadline)
                .foregroundStyle(T42.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 80)
    }
}

private struct BookingCard: View {
    let booking: DateBooking
    let startLiveDate: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                MatchPhotoView(candidate: booking.companion, initialsSize: 22)
                    .frame(width: 48, height: 48)
                    .clipShape(Circle())
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(booking.companion.firstName) · \(booking.experience.venueName)")
                        .font(.headline)
                        .foregroundStyle(T42.textPrimary)
                    Text(booking.experience.venueDetail)
                        .font(.caption)
                        .foregroundStyle(T42.textSecondary)
                }
                Spacer()
                if let code = booking.confirmationCode {
                    Text(code)
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(T42.purple)
                }
            }

            HStack(spacing: 14) {
                Label(booking.scheduledFor.formatted(date: .abbreviated, time: .shortened),
                      systemImage: "calendar")
                Label(booking.total.formatted(.currency(code: "USD")),
                      systemImage: "creditcard")
            }
            .font(.caption)
            .foregroundStyle(T42.textSecondary)

            if !booking.selectedAddOns.isEmpty {
                HStack(spacing: 8) {
                    ForEach(booking.selectedAddOns) { addOn in
                        Label(addOn.kind.rawValue, systemImage: addOn.kind.icon)
                            .font(.caption2.weight(.medium))
                            .foregroundStyle(T42.gold)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Capsule().fill(T42.gold.opacity(0.12)))
                    }
                }
            }

            Button {
                startLiveDate()
            } label: {
                Label("Start Live Date Mode", systemImage: "shield.lefthalf.filled")
            }
            .buttonStyle(T42PrimaryButtonStyle())
        }
        .t42Card(padding: 16)
    }
}

private struct PastBookingRow: View {
    let booking: DateBooking
    let rate: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: booking.experience.category.icon)
                .font(.title3)
                .foregroundStyle(T42.purple)
                .frame(width: 44, height: 44)
                .background(Circle().fill(T42.surfaceRaised))

            VStack(alignment: .leading, spacing: 3) {
                Text("\(booking.companion.firstName) · \(booking.experience.venueName)")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(T42.textPrimary)
                Text(booking.scheduledFor.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption)
                    .foregroundStyle(T42.textSecondary)
            }

            Spacer()

            Button("Rate", action: rate)
                .font(.caption.weight(.bold))
                .foregroundStyle(T42.gold)
        }
        .t42Card(padding: 14)
    }
}
