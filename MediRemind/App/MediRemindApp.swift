import SwiftUI
import SwiftData

@main
struct MediRemindApp: App {
    @StateObject private var authManager = AuthManager()
    
    var body: some Scene {
        WindowGroup {
            if authManager.isAuthenticated {
                MainTabView()
            } else {
                LockedView(authManager: authManager)
            }
        }
        .modelContainer(for: [Medication.self, DoseLog.self])
    }
}

struct LockedView: View {
    @ObservedObject var authManager: AuthManager
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "lock.shield")
                .font(.system(size: 80))
                .foregroundColor(.blue)
            
            Text("MediRemind Locked")
                .font(.title)
                .bold()
            
            Button(action: {
                authManager.authenticate()
            }) {
                Text("Unlock with Face ID / Touch ID")
                    .foregroundColor(.white)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(10)
            }
        }
        .onAppear {
            authManager.authenticate()
        }
    }
}

struct MainTabView: View {
    var body: some View {
        TabView {
            DashboardView()
                .tabItem {
                    Label("Dashboard", systemImage: "house")
                }
            
            MyMedicationsView()
                .tabItem {
                    Label("My Meds", systemImage: "pills")
                }
            
            HistoryView()
                .tabItem {
                    Label("History", systemImage: "clock.fill")
                }
            
            StatsView()
                .tabItem {
                    Label("Stats", systemImage: "chart.bar.fill")
                }
                
            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gear")
                }
        }
        .accentColor(.blue)
    }
}
