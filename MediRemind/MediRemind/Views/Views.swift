import SwiftUI
import SwiftData
import Charts

// MARK: - App Wide UI Modifiers
struct AppBackground: View {
    var body: some View {
        LinearGradient(
            gradient: Gradient(colors: [Color.blue.opacity(0.15), Color.purple.opacity(0.15)]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
}

struct GlassyCardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding()
            .background(.ultraThinMaterial)
            .cornerRadius(20)
            .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
    }
}

extension View {
    func glassyCard() -> some View {
        self.modifier(GlassyCardModifier())
    }
}

// MARK: - 1. Dashboard Screen (Rich UI Organized)
struct DashboardView: View {
    @Environment(\.modelContext) private var context
    @Query private var medications: [Medication]
    @Query private var logs: [DoseLog]
    @AppStorage("userName") private var userName = ""
    
    @State private var showingAddMed = false
    @State private var showingSchedule = false
    
    // Calculate today's dose stats
    var todayLogs: [DoseLog] {
        logs.filter { Calendar.current.isDateInToday($0.takenAt) }
    }
    
    var dailyProgress: Double {
        let totalDosesRequired = max(medications.reduce(0) { $0 + $1.frequency }, 1)
        let takenDoses = todayLogs.count
        return min(Double(takenDoses) / Double(totalDosesRequired), 1.0)
    }

    var body: some View {
        NavigationView {
            ZStack {
                AppBackground()
                
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        
                        // Header
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(getGreetingMessage())
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                Text(userName.isEmpty ? "Dashboard" : userName)
                                    .font(.largeTitle)
                                    .bold()
                            }
                            Spacer()
                            Image(systemName: "person.crop.circle.fill")
                                .font(.system(size: 40))
                                .foregroundColor(.purple.opacity(0.8))
                        }
                        
                        // Circular Stats Card
                        HStack(spacing: 20) {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Daily Progress")
                                    .font(.headline)
                                Text("\(todayLogs.count) out of \(medications.reduce(0) { $0 + $1.frequency }) doses taken")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            
                            // Donut Chart Progress
                            ZStack {
                                Circle()
                                    .stroke(Color.gray.opacity(0.2), lineWidth: 8)
                                Circle()
                                    .trim(from: 0, to: dailyProgress)
                                    .stroke(LinearGradient(colors: [.blue, .purple], startPoint: .leading, endPoint: .trailing), style: StrokeStyle(lineWidth: 8, lineCap: .round))
                                    .rotationEffect(.degrees(-90))
                                    .animation(.easeInOut, value: dailyProgress)
                                
                                Text("\(Int(dailyProgress * 100))%")
                                    .font(.caption)
                                    .bold()
                            }
                            .frame(width: 60, height: 60)
                        }
                        .glassyCard()
                        
                        // Quick Action Buttons
                        HStack(spacing: 15) {
                            Button(action: { showingAddMed = true }) {
                                VStack {
                                    Image(systemName: "plus.circle.fill")
                                        .font(.title)
                                        .foregroundColor(.blue)
                                        .padding(.bottom, 2)
                                    Text("Add Med")
                                        .font(.caption)
                                        .bold()
                                        .foregroundColor(.primary)
                                }
                                .frame(maxWidth: .infinity)
                                .glassyCard()
                            }
                            
                            NavigationLink(destination: HistoryView()) {
                                VStack {
                                    Image(systemName: "clock.fill")
                                        .font(.title)
                                        .foregroundColor(.purple)
                                        .padding(.bottom, 2)
                                    Text("History")
                                        .font(.caption)
                                        .bold()
                                        .foregroundColor(.primary)
                                }
                                .frame(maxWidth: .infinity)
                                .glassyCard()
                            }
                        }
                        
                        // Health Tips Card
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Image(systemName: "lightbulb.fill")
                                    .foregroundColor(.yellow)
                                Text("Daily Health Tip")
                                    .font(.headline)
                            }
                            Text("Drink a full glass of water with your medication to help absorption and keep you properly hydrated throughout the day.")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .glassyCard()
                        
                        // Categorized List: To Take Today
                        VStack(alignment: .leading, spacing: 15) {
                            HStack {
                                Text("To Take Today")
                                    .font(.title3)
                                    .bold()
                                Spacer()
                            }
                            .padding(.horizontal, 5)
                            
                            if medications.isEmpty {
                                VStack(spacing: 10) {
                                    Image(systemName: "checkmark.seal.fill")
                                        .font(.largeTitle)
                                        .foregroundColor(.green.opacity(0.5))
                                    Text("No medications scheduled.")
                                        .foregroundColor(.secondary)
                                }
                                .frame(maxWidth: .infinity)
                                .glassyCard()
                            } else {
                                ForEach(medications) { med in
                                    HStack {
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(med.name)
                                                .font(.headline)
                                                .foregroundColor(.primary)
                                            Text("\(med.dosage) • \(med.frequency)x daily")
                                                .font(.subheadline)
                                                .foregroundColor(.secondary)
                                        }
                                        Spacer()
                                        Button(action: {
                                            markAsTaken(med)
                                        }) {
                                            Image(systemName: "checkmark.circle.fill")
                                                .font(.system(size: 30))
                                                .foregroundColor(.green)
                                                .background(Circle().fill(Color.white))
                                                .shadow(radius: 2)
                                        }
                                    }
                                    .glassyCard()
                                }
                            }
                        }
                        
                        Spacer(minLength: 40)
                    }
                    .padding()
                }
            }
            .navigationBarHidden(true)
            .onAppear {
                NotificationManager.shared.requestPermission()
            }
            .sheet(isPresented: $showingAddMed) {
                AddMedicationView()
            }
        }
    }
    
    private func getGreetingMessage() -> String {
        let hour = Calendar.current.component(.hour, from: Date())
        if hour < 12 { return "Good Morning," }
        else if hour < 18 { return "Good Afternoon," }
        else { return "Good Evening," }
    }
    
    private func markAsTaken(_ med: Medication) {
        let log = DoseLog(takenAt: Date(), medication: med)
        context.insert(log)
    }
}

// MARK: - 2. Add Medication Screen
struct AddMedicationView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.presentationMode) var presentationMode
    
    @State private var name = ""
    @State private var dosage = ""
    @State private var frequency = 1
    
    var body: some View {
        NavigationView {
            ZStack {
                AppBackground()
                
                Form {
                    Section(header: Text("Medication Details")) {
                        TextField("Name (e.g. Aspirin)", text: $name)
                        TextField("Dosage (e.g. 500mg)", text: $dosage)
                        Stepper("Frequency: \(frequency) times a day", value: $frequency, in: 1...10)
                    }
                    .listRowBackground(Color.white.opacity(0.6))
                    
                    Button(action: {
                        saveAndContinue()
                    }) {
                        Text("Save Medication")
                            .bold()
                            .frame(maxWidth: .infinity, alignment: .center)
                    }
                    .disabled(name.isEmpty || dosage.isEmpty)
                    .listRowBackground(Color.white.opacity(0.6))
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Add Medication")
            .navigationBarItems(leading: Button("Cancel") { presentationMode.wrappedValue.dismiss() })
        }
    }
    
    private func saveAndContinue() {
        let med = Medication(name: name, dosage: dosage, frequency: frequency, reminderTimes: [])
        context.insert(med)
        presentationMode.wrappedValue.dismiss()
    }
}

// MARK: - 3. My Medications Screen
struct MyMedicationsView: View {
    @Environment(\.modelContext) private var context
    @Query private var medications: [Medication]
    @State private var showingAddMed = false
    
    var body: some View {
        NavigationView {
            ZStack {
                AppBackground()
                
                if medications.isEmpty {
                    VStack {
                        Image(systemName: "pills.fill").font(.largeTitle).foregroundColor(.gray)
                        Text("No medications yet.").foregroundColor(.gray).padding(.top, 5)
                    }
                } else {
                    List {
                        ForEach(medications) { med in
                            NavigationLink(destination: ReminderScheduleView(medication: med)) {
                                VStack(alignment: .leading) {
                                    Text(med.name).font(.headline)
                                    Text(med.dosage).font(.subheadline).foregroundColor(.secondary)
                                }
                            }
                            .padding(.vertical, 8)
                            .listRowBackground(Color.white.opacity(0.6))
                        }
                        .onDelete(perform: deleteMed)
                    }
                    .scrollContentBackground(.hidden)
                }
            }
            .navigationTitle("My Medications")
            .toolbar {
                Button(action: { showingAddMed = true }) {
                    Image(systemName: "plus.circle.fill").font(.title2).foregroundColor(.blue)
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

// MARK: - 4. History Screen
struct HistoryView: View {
    @Query(sort: \DoseLog.takenAt, order: .reverse) private var logs: [DoseLog]
    
    var body: some View {
        NavigationView {
            ZStack {
                AppBackground()
                
                if logs.isEmpty {
                    Text("No history available.").foregroundColor(.gray)
                } else {
                    List(logs) { log in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(log.medication?.name ?? "Unknown").font(.headline)
                                Text(log.takenAt, style: .time).font(.subheadline).foregroundColor(.blue)
                            }
                            Spacer()
                            Text(log.takenAt, style: .date)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .padding(.vertical, 4)
                        .listRowBackground(Color.white.opacity(0.6))
                    }
                    .scrollContentBackground(.hidden)
                }
            }
            .navigationTitle("History")
        }
    }
}

// MARK: - 5. Stats Screen
struct StatsView: View {
    @Query private var logs: [DoseLog]
    
    var body: some View {
        NavigationView {
            ZStack {
                AppBackground()
                
                VStack {
                    if logs.isEmpty {
                        Text("No data to display.")
                            .foregroundColor(.gray)
                    } else {
                        Chart {
                            ForEach(logs) { log in
                                BarMark(
                                    x: .value("Date", log.takenAt, unit: .day),
                                    y: .value("Count", 1)
                                )
                                .foregroundStyle(LinearGradient(colors: [.blue, .purple], startPoint: .bottom, endPoint: .top))
                            }
                        }
                        .frame(height: 300)
                        .padding()
                        .background(.ultraThinMaterial)
                        .cornerRadius(20)
                        .padding()
                        .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
                    }
                    Spacer()
                }
            }
            .navigationTitle("Statistics")
        }
    }
}

// MARK: - 6. Reminder Schedule Screen
struct ReminderScheduleView: View {
    @Bindable var medication: Medication
    @State private var newTime = Date()
    
    var body: some View {
        ZStack {
            AppBackground()
            
            Form {
                Section(header: Text("Scheduled Times")) {
                    ForEach(medication.reminderTimes, id: \.self) { time in
                        Text(time, style: .time)
                    }
                    .onDelete(perform: removeTime)
                }
                .listRowBackground(Color.white.opacity(0.6))
                
                Section(header: Text("Add Reminder")) {
                    DatePicker("Time", selection: $newTime, displayedComponents: .hourAndMinute)
                    Button("Add Time") {
                        medication.reminderTimes.append(newTime)
                        NotificationManager.shared.scheduleReminder(for: medication)
                    }
                    .foregroundColor(.blue)
                }
                .listRowBackground(Color.white.opacity(0.6))
            }
            .scrollContentBackground(.hidden)
        }
        .navigationTitle("Reminders for \(medication.name)")
    }
    
    private func removeTime(at offsets: IndexSet) {
        medication.reminderTimes.remove(atOffsets: offsets)
        NotificationManager.shared.removeReminders(for: medication)
        NotificationManager.shared.scheduleReminder(for: medication)
    }
}

// MARK: - 7. Settings Screen
struct SettingsView: View {
    @EnvironmentObject var authManager: AuthManager
    
    @State private var isHealthKitEnabled = false
    @AppStorage("userName") private var userName = ""
    @AppStorage("userEmail") private var userEmail = ""
    
    var body: some View {
        NavigationView {
            ZStack {
                AppBackground()
                
                Form {
                    Section(header: Text("Profile Information")) {
                        TextField("Full Name", text: $userName)
                        TextField("Email Address", text: $userEmail)
                            .keyboardType(.emailAddress)
                            .autocapitalization(.none)
                    }
                    .listRowBackground(Color.white.opacity(0.6))
                    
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
                    .listRowBackground(Color.white.opacity(0.6))
                    
                    Section(header: Text("App Permissions")) {
                        Button("Request Notifications") {
                            NotificationManager.shared.requestPermission()
                        }
                        .foregroundColor(.blue)
                    }
                    .listRowBackground(Color.white.opacity(0.6))
                    
                    Section {
                        Button(action: {
                            authManager.isAuthenticated = false
                        }) {
                            Text("Log Out")
                                .bold()
                                .foregroundColor(.red)
                                .frame(maxWidth: .infinity, alignment: .center)
                        }
                    }
                    .listRowBackground(Color.white.opacity(0.6))
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Settings")
        }
    }
}
