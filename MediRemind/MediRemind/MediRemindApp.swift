import SwiftUI
import SwiftData
import LocalAuthentication

@main
struct MediRemindApp: App {
    @StateObject private var authManager = AuthManager()
    @AppStorage("hasSeenWelcome") private var hasSeenWelcome = false
    
    var body: some Scene {
        WindowGroup {
            if authManager.isAuthenticated {
                MainTabView()
                    .environmentObject(authManager)
            } else {
                if !hasSeenWelcome {
                    WelcomeView(hasSeenWelcome: $hasSeenWelcome)
                } else {
                    AuthenticationView(authManager: authManager)
                }
            }
        }
        .modelContainer(for: [Medication.self, DoseLog.self])
    }
}

// MARK: - Welcome View
struct WelcomeView: View {
    @Binding var hasSeenWelcome: Bool
    @State private var selectedLanguage = "English"
    @State private var fontSize: Double = 16
    let languages = ["English"]
    
    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(gradient: Gradient(colors: [Color.blue.opacity(0.3), Color.purple.opacity(0.3)]), startPoint: .topLeading, endPoint: .bottomTrailing)
                    .ignoresSafeArea()
                
                VStack(spacing: 30) {
                    Spacer()
                    
                    Image(systemName: "cross.case.fill")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 100, height: 100)
                        .foregroundColor(.blue)
                        .padding(25)
                        .background(
                            Circle()
                                .fill(.ultraThinMaterial)
                                .shadow(radius: 10)
                        )
                    
                    Text("Welcome to MediRemind")
                        .font(.system(size: CGFloat(fontSize + 12), weight: .bold, design: .rounded))
                        .multilineTextAlignment(.center)
                    
                    Text("Your personal medication tracker and health companion.")
                        .font(.system(size: CGFloat(fontSize)))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                        .foregroundColor(.secondary)
                    
                    VStack(spacing: 20) {
                        VStack(alignment: .leading) {
                            Text("Select Language").font(.system(size: CGFloat(fontSize - 2), weight: .semibold))
                            Picker("Language", selection: $selectedLanguage) {
                                ForEach(languages, id: \.self) { Text($0) }
                            }.pickerStyle(SegmentedPickerStyle())
                        }
                        
                        VStack(alignment: .leading) {
                            Text("Adjust Font Size").font(.system(size: CGFloat(fontSize - 2), weight: .semibold))
                            Slider(value: $fontSize, in: 12...24, step: 1)
                        }
                    }
                    .padding()
                    .background(.ultraThinMaterial)
                    .cornerRadius(20)
                    .padding(.horizontal)
                    
                    Spacer()
                    
                    Button(action: {
                        withAnimation { hasSeenWelcome = true }
                    }) {
                        Text("Get Started")
                            .font(.system(size: CGFloat(fontSize + 2), weight: .bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(LinearGradient(gradient: Gradient(colors: [Color.blue, Color.purple]), startPoint: .leading, endPoint: .trailing))
                            .cornerRadius(15)
                            .shadow(radius: 5)
                    }
                    .padding(.horizontal, 30)
                    .padding(.bottom, 40)
                }
            }
        }
    }
}

// MARK: - Authentication Gateway
struct AuthenticationView: View {
    @ObservedObject var authManager: AuthManager
    @State private var isShowingSignUp = false
    
    var body: some View {
        NavigationStack {
            SignInView(authManager: authManager, isShowingSignUp: $isShowingSignUp)
                .navigationDestination(isPresented: $isShowingSignUp) {
                    SignUpView(authManager: authManager)
                }
        }
    }
}

struct SignInView: View {
    @ObservedObject var authManager: AuthManager
    @Binding var isShowingSignUp: Bool
    @State private var email = ""
    @State private var password = ""
    
    var body: some View {
        ZStack {
            LinearGradient(gradient: Gradient(colors: [Color.blue.opacity(0.2), Color.purple.opacity(0.2)]), startPoint: .topLeading, endPoint: .bottomTrailing).ignoresSafeArea()
            
            VStack(spacing: 25) {
                Image(systemName: "person.circle.fill")
                    .resizable()
                    .frame(width: 80, height: 80)
                    .foregroundColor(.blue)
                    .padding(.bottom, 20)
                
                Text("Welcome Back").font(.largeTitle).bold()
                
                VStack(spacing: 15) {
                    TextField("Email", text: $email)
                        .padding()
                        .background(.ultraThinMaterial)
                        .cornerRadius(12)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                    
                    SecureField("Password", text: $password)
                        .padding()
                        .background(.ultraThinMaterial)
                        .cornerRadius(12)
                }.padding(.horizontal)
                
                Button(action: { authManager.isAuthenticated = true }) {
                    Text("Sign In")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(LinearGradient(gradient: Gradient(colors: [Color.blue, Color.purple]), startPoint: .leading, endPoint: .trailing))
                        .cornerRadius(12)
                        .shadow(radius: 5)
                }.padding(.horizontal)
                
                HStack {
                    Rectangle().frame(height: 1).foregroundColor(.gray.opacity(0.3))
                    Text("OR").font(.caption).foregroundColor(.gray)
                    Rectangle().frame(height: 1).foregroundColor(.gray.opacity(0.3))
                }.padding(.horizontal)
                
                Button(action: { authManager.authenticate() }) {
                    HStack {
                        Image(systemName: "faceid")
                        Text("Sign In with Biometrics")
                    }
                    .font(.headline).foregroundColor(.blue).frame(maxWidth: .infinity).padding()
                    .background(.ultraThinMaterial).cornerRadius(12)
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.blue, lineWidth: 1))
                }.padding(.horizontal)
                
                Spacer()
                
                Button(action: { isShowingSignUp = true }) {
                    Text("Don't have an account? **Sign Up**").foregroundColor(.primary)
                }.padding(.bottom, 20)
            }.padding(.top, 40)
        }
        .navigationBarHidden(true)
    }
}

struct SignUpView: View {
    @ObservedObject var authManager: AuthManager
    @Environment(\.dismiss) var dismiss
    
    @State private var name = ""
    @State private var email = ""
    @State private var password = ""
    
    @AppStorage("userName") private var storedName = ""
    @AppStorage("userEmail") private var storedEmail = ""
    
    var body: some View {
        ZStack {
            LinearGradient(gradient: Gradient(colors: [Color.purple.opacity(0.2), Color.blue.opacity(0.2)]), startPoint: .topLeading, endPoint: .bottomTrailing).ignoresSafeArea()
            
            VStack(spacing: 25) {
                Text("Create Account").font(.largeTitle).bold().padding(.top, 40)
                
                VStack(spacing: 15) {
                    TextField("Full Name", text: $name)
                        .padding()
                        .background(.ultraThinMaterial)
                        .cornerRadius(12)
                    
                    TextField("Email", text: $email)
                        .padding()
                        .background(.ultraThinMaterial)
                        .cornerRadius(12)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                    
                    SecureField("Password", text: $password)
                        .padding()
                        .background(.ultraThinMaterial)
                        .cornerRadius(12)
                }.padding(.horizontal)
                
                Button(action: {
                    storedName = name
                    storedEmail = email
                    authManager.isAuthenticated = true
                }) {
                    Text("Sign Up")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(LinearGradient(gradient: Gradient(colors: [Color.purple, Color.blue]), startPoint: .leading, endPoint: .trailing))
                        .cornerRadius(12)
                        .shadow(radius: 5)
                }.padding(.horizontal)
                
                Spacer()
                
                Button(action: { dismiss() }) {
                    Text("Already have an account? **Sign In**").foregroundColor(.primary)
                }.padding(.bottom, 20)
            }
        }
        .navigationBarHidden(true)
    }
}

// MARK: - Main Tab View
struct MainTabView: View {
    var body: some View {
        TabView {
            DashboardView()
                .tabItem { Label("Dashboard", systemImage: "house") }
            MyMedicationsView()
                .tabItem { Label("My Meds", systemImage: "pills") }
            HistoryView()
                .tabItem { Label("History", systemImage: "clock.fill") }
            StatsView()
                .tabItem { Label("Stats", systemImage: "chart.bar.fill") }
            SettingsView()
                .tabItem { Label("Settings", systemImage: "gear") }
        }
        .accentColor(.purple)
    }
}
