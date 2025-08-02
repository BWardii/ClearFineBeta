//
//  User.swift
//  clearFine
//
//  Created by m1 on 24/06/2025.
//

import Foundation
import CoreData

@objc(User)
public class User: NSManagedObject, Identifiable {
    
}

extension User {
    
    @nonobjc public class func fetchRequest() -> NSFetchRequest<User> {
        return NSFetchRequest<User>(entityName: "User")
    }
    
    @NSManaged public var id: UUID
    @NSManaged public var email: String
    @NSManaged public var firstName: String
    @NSManaged public var lastName: String
    @NSManaged public var phoneNumber: String?
    @NSManaged public var isAuthenticated: Bool
    @NSManaged public var createdDate: Date
    @NSManaged public var updatedDate: Date
    
    // Notification preferences
    @NSManaged public var enableNotifications: Bool
    @NSManaged public var notifyDayAfterEntry: Bool
    @NSManaged public var notifyDiscountExpiry: Bool
    @NSManaged public var notifyBeforeDue: Bool
    @NSManaged public var notifyOverdue: Bool
    @NSManaged public var reminderDaysBefore: Int16
    
    // Privacy settings
    @NSManaged public var enableCloudSync: Bool
    @NSManaged public var enableBiometricAuth: Bool
    
    var fullName: String {
        return "\(firstName) \(lastName)".trimmingCharacters(in: .whitespaces)
    }
} 