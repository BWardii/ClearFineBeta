//
//  Fine.swift
//  clearFine
//
//  Created by m1 on 24/06/2025.
//

import Foundation
import CoreData

@objc(Fine)
public class Fine: NSManagedObject, Identifiable {
    
}

extension Fine {
    
    @nonobjc public class func fetchRequest() -> NSFetchRequest<Fine> {
        return NSFetchRequest<Fine>(entityName: "Fine")
    }
    
    @NSManaged public var id: UUID
    @NSManaged public var referenceNumber: String
    @NSManaged public var issueDate: Date
    @NSManaged public var dueDate: Date
    @NSManaged public var discountExpiryDate: Date?
    @NSManaged public var location: String
    @NSManaged public var amount: Double
    @NSManaged public var discountAmount: Double
    @NSManaged public var issuingAuthority: String
    @NSManaged public var vehicleRegistration: String
    @NSManaged public var offenseType: String
    @NSManaged public var offenseDescription: String
    @NSManaged public var status: String // "unpaid", "paid", "disputed", "overdue"
    @NSManaged public var paymentDate: Date?
    @NSManaged public var isDisputed: Bool
    @NSManaged public var fineImageData: Data?
    @NSManaged public var notes: String?
    @NSManaged public var createdDate: Date
    @NSManaged public var updatedDate: Date
    
    var statusEnum: FineStatus {
        get { FineStatus(rawValue: status) ?? .unpaid }
        set { status = newValue.rawValue }
    }
    
    var currentAmount: Double {
        if let discountExpiry = discountExpiryDate,
           discountExpiry > Date(),
           discountAmount > 0 {
            return discountAmount
        }
        return amount
    }
    
    var isOverdue: Bool {
        return Date() > dueDate && statusEnum == .unpaid
    }
    
    var hasEarlyPaymentDiscount: Bool {
        guard let discountExpiry = discountExpiryDate else { return false }
        return discountExpiry > Date() && discountAmount > 0 && discountAmount < amount
    }
}

enum FineStatus: String, CaseIterable {
    case unpaid = "unpaid"
    case paid = "paid"
    case disputed = "disputed"
    case overdue = "overdue"
    
    var displayName: String {
        switch self {
        case .unpaid: return "Unpaid"
        case .paid: return "Paid"
        case .disputed: return "Disputed"
        case .overdue: return "Overdue"
        }
    }
    
    var color: String {
        switch self {
        case .unpaid: return "orange"
        case .paid: return "green"
        case .disputed: return "blue"
        case .overdue: return "red"
        }
    }
} 