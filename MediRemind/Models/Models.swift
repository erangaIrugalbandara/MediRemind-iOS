import Foundation
import SwiftData

@Model
final class Medication {
    var id: UUID = UUID()
    var name: String
    var dosage: String
    var frequency: Int
    var reminderTimes: [Date]
    var createdAt: Date = Date()
    
    // Relationship to doses taken
    @Relationship(deleteRule: .cascade) var doseLogs: [DoseLog] = []
    
    init(name: String, dosage: String, frequency: Int, reminderTimes: [Date]) {
        self.name = name
        self.dosage = dosage
        self.frequency = frequency
        self.reminderTimes = reminderTimes
    }
}

@Model
final class DoseLog {
    var id: UUID = UUID()
    var takenAt: Date
    var medication: Medication?
    
    init(takenAt: Date, medication: Medication? = nil) {
        self.takenAt = takenAt
        self.medication = medication
    }
}
