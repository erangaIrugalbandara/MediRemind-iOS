import SwiftUI
import SwiftData
import Charts

// MARK: - 1. Welcome Screen
struct WelcomeView: View {
    @AppStorage("hasSeenWelcome") private var hasSeenWelcome = false
    
    var body: some View {
        VStack(spacing: 30) {
            Image(systemName: "cross.case.fill")
                .resizable()
                .scaledToFit()
                .frame(width: 100, height: 100)
                .foregroundColor(.blue)
            
            Text("Welcome to MediRemind")
                .font(.largeTitle)
                .fontWeight(.bold)
                .multilineTextAlignment(.center)
            
            Text("Manage your medications, set reminders, and track your health easily and securely.")
                .font(.body)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button(action: {
                hasSeenWelcome = true
            }) {
                Text("Get Started")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(12)
            }
            .padding(.horizontal, 40)
        }
        .padding()
    }
}

// MARK: - 2. Dashboard Screen
struct DashboardView: View {
    @Environment(\.modelContext) private var context
    @Query private var medications: [Medication]
    
    var body: some View {
        NavigationView {
            List {
                Section(header: Text("Today's Schedule")) {
                    if medications.isEmpty {
                        Text("No medications for today.")
                            .foregroundColor(.gray)
                    } else {
                        ForEach(medications) { med in
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(med.name).font(.headline)
                                    Text("\(med.dosage)").font(.subheadline).foregroundColor(.secondary)
                                }
                                Spacer()
                                Button(action: {
                                    markAsTaken(med)
                                }) {
                                    Image(systemName: "checkmark.circle")
                                        .foregroundColor(.green)
                                        .font(.title2)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Dashboard")
        }
    }
    
    private func markAsTaken(_ med: Medication) {
        let log = DoseLog(takenAt: Date(), medication: med)
        context.insert(log)
    }
}

// MARK: - 3. Add Medication Screen
struct AddMedicationView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.presentationMode) var presentationMode
    
    @State private var name = ""
    @State private var dosage = ""
    @State private var frequency = 1
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Medication Details")) {
                    TextField("Name (e.g. Aspirin)", text: $name)
                    TextField("Dosage (e.g. 500mg)", text: $dosage)
                    Stepper("Frequency: \(frequency) times a day", value: $frequency, in: 1...10)
                }
                
                Button("Next: Set Reminders") {
                    saveAndContinue()
                }
                .disabled(name.isEmpty || dosage.isEmpty)
            }
            .navigationTitle("Add Medication")
            .navigationBarItems(leading: Button("Cancel") { presentationMode.wrappedValue.dismiss() })
        }
    }
    
    private func saveAndContinue() {
        let med = Medication(name: name, dosage: dosage, frequency: frequency, reminderTimes: [])
        context.insert(med)
        presentationMode.wrappedValue.dismiss()
        // Note: Real flow would push ReminderScheduleView here
    }
}

// MARK: - 4. My Medications Screen
struct MyMedicationsView: View {
    @Environment(\.modelContext) private var context
    @Query private var medications: [Medication]
    @State private var showingAddMed = false
    
    var body: some View {
        NavigationView {
            List {
                ForEach(medications) { med in
                    NavigationLink(destination: ReminderScheduleView(medication: med)) {
                        VStack(alignment: .leading) {
                            Text(med.name).font(.headline)
                            Text(med.dosage).font(.subheadline)
                        }
                    }
                }
                .onDelete(perform: deleteMed)
            }
            .navigationTitle("My Medications")
            .toolbar {
                Button(action: { showingAddMed = true }) {
                    Image(systemName: "plus")
                }
            }
            .sheet(isPresented: $showingAddMed) {
                AddMedicationView()
            }
        }
    }
    
    private func deleteMed(at offsets: IndexSet) {
        for index in offsets {
            let med = medications[index]
            NotificationManager.shared.removeReminders(for: med)
            context.delete(med)
        }
    }
}

// MARK: - 5. History Screen
struct HistoryView: View {
    @Query(sort: \DoseLog.takenAt, order: .reverse) private var logs: [DoseLog]
    
    var body: some View {
        NavigationView {
            List(logs) { log in
                HStack {
                    VStack(alignment: .leading) {
                        Text(log.medication?.name ?? "Unknown").font(.headline)
                        Text(log.takenAt, style: .time).font(.subheadline).foregroundColor(.secondary)
                    }
                    Spacer()
                    Text(log.takenAt, style: .date)
                }
            }
            .navigationTitle("History")
        }
    }
}

// MARK: - 6. Stats Screen
struct StatsView: View {
    @Query private var logs: [DoseLog]
    
    var body: some View {
        NavigationView {
            VStack {
                if logs.isEmpty {
                    Text("No data to display.")
                } else {
                    Chart {
                        ForEach(logs) { log in
                            BarMark(
                                x: .value("Date", log.takenAt, unit: .day),
                                y: .value("Count", 1)
                            )
                        }
                    }
                    .frame(height: 300)
                    .padding()
                }
                Spacer()
            }
            .navigationTitle("Statistics")
        }
    }
}

// MARK: - 7. Reminder Schedule Screen
struct ReminderScheduleView: View {
    @Bindable var medication: Medication
    @State private var newTime = Date()
    
    var body: some View {
        Form {
            Section(header: Text("Scheduled Times")) {
                ForEach(medication.reminderTimes, id: \.self) { time in
                    Text(time, style: .time)
                }
                .onDelete(perform: removeTime)
            }
            
            Section(header: Text("Add Reminder")) {
                DatePicker("Time", selection: $newTime, displayedComponents: .hourAndMinute)
                Button("Add Time") {
                    medication.reminderTimes.append(newTime)
                    NotificationManager.shared.scheduleReminder(for: medication)
                }
            }
        }
        .navigationTitle("Reminders for \(medication.name)")
    }
    
    private func removeTime(at offsets: IndexSet) {
        medication.reminderTimes.remove(atOffsets: offsets)
        NotificationManager.shared.removeReminders(for: medication)
        NotificationManager.shared.scheduleReminder(for: medication) // Reschedule remaining
    }
}

// MARK: - 8. Settings Screen
struct SettingsView: View {
    @State private var isHealthKitEnabled = false
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Integrations")) {
                    Toggle("Apple Health Sync", isOn: $isHealthKitEnabled)
                        .onChange(of: isHealthKitEnabled) { newValue in
                            if newValue {
                                HealthKitManager.shared.requestAuthorization { success in
                                    DispatchQueue.main.async {
                                        isHealthKitEnabled = success
                                    }
                                }
                            }
                        }
                }
                
                Section(header: Text("App Permissions")) {
                    Button("Request Notifications") {
                        NotificationManager.shared.requestPermission()
                    }
                }
            }
            .navigationTitle("Settings")
        }
    }
}
