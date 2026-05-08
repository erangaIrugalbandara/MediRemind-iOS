import Foundation
import HealthKit
import LocalAuthentication
import UserNotifications

// MARK: - HealthKit Manager
class HealthKitManager {
    static let shared = HealthKitManager()
    let healthStore = HKHealthStore()
    
    func requestAuthorization(completion: @escaping (Bool) -> Void) {
        guard HKHealthStore.isHealthDataAvailable() else {
            completion(false)
            return
        }
        
        // Using a generic health data type as an example for medication logging.
        // In a real app, you'd use appropriate HKCategoryType or clinical types.
        guard let mindfulType = HKObjectType.categoryType(forIdentifier: .mindfulSession) else {
            completion(false)
            return
        }
        
        healthStore.requestAuthorization(toShare: [mindfulType], read: [mindfulType]) { success, error in
            completion(success)
        }
    }
}

// MARK: - Auth Manager (Biometrics)
class AuthManager: ObservableObject {
    @Published var isAuthenticated = false
    
    func authenticate() {
        let context = LAContext()
        var error: NSError?
        
        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: "Unlock your medication data") { success, error in
                DispatchQueue.main.async {
                    self.isAuthenticated = success
                }
            }
        } else {
            // No biometrics available, default to authenticated for testing
            isAuthenticated = true
        }
    }
}

// MARK: - Notification Manager
class NotificationManager {
    static let shared = NotificationManager()
    
    func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { success, error in
            if success {
                print("Notification permission granted.")
            }
        }
    }
    
    func scheduleReminder(for medication: Medication) {
        let content = UNMutableNotificationContent()
        content.title = "Time for your medication"
        content.body = "Please take \(medication.dosage) of \(medication.name)."
        content.sound = .default
        
        for time in medication.reminderTimes {
            let components = Calendar.current.dateComponents([.hour, .minute], from: time)
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
            
            // Unique ID per med and time
            let request = UNNotificationRequest(identifier: "\(medication.id)-\(time.description)", content: content, trigger: trigger)
            UNUserNotificationCenter.current().add(request)
        }
    }
    
    func removeReminders(for medication: Medication) {
        let identifiers = medication.reminderTimes.map { "\(medication.id)-\($0.description)" }
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: identifiers)
    }
}
