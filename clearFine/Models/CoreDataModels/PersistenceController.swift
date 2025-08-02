//
//  PersistenceController.swift
//  clearFine
//
//  Created by m1 on 24/06/2025.
//

import CoreData
import Foundation

struct PersistenceController {
    static let shared = PersistenceController()
    
    static var preview: PersistenceController = {
        let result = PersistenceController(inMemory: true)
        let viewContext = result.container.viewContext
        
        // Add sample data for previews
        let sampleFine = Fine(context: viewContext)
        sampleFine.id = UUID()
        sampleFine.referenceNumber = "PF123456789"
        sampleFine.issueDate = Date()
        sampleFine.dueDate = Calendar.current.date(byAdding: .day, value: 28, to: Date()) ?? Date()
        sampleFine.discountExpiryDate = Calendar.current.date(byAdding: .day, value: 14, to: Date())
        sampleFine.location = "Main Street, City Centre"
        sampleFine.amount = 120.00
        sampleFine.discountAmount = 60.00
        sampleFine.issuingAuthority = "City Council"
        sampleFine.vehicleRegistration = "ABC123"
        sampleFine.offenseType = "Parking Violation"
        sampleFine.offenseDescription = "Parking in disabled bay without permit"
        sampleFine.status = "unpaid"
        sampleFine.isDisputed = false
        sampleFine.createdDate = Date()
        sampleFine.updatedDate = Date()
        
        do {
            try viewContext.save()
        } catch {
            let nsError = error as NSError
            fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
        }
        return result
    }()
    
    let container: NSPersistentContainer
    
    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "DataModel")
        if inMemory {
            container.persistentStoreDescriptions.first!.url = URL(fileURLWithPath: "/dev/null")
        }
        
        // Enable persistent history tracking
        container.persistentStoreDescriptions.forEach { storeDescription in
            storeDescription.setOption(true as NSNumber, forKey: NSPersistentHistoryTrackingKey)
            storeDescription.setOption(true as NSNumber, forKey: NSPersistentStoreRemoteChangeNotificationPostOptionKey)
        }
        
        container.loadPersistentStores(completionHandler: { (storeDescription, error) in
            if let error = error as NSError? {
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        })
        
        container.viewContext.automaticallyMergesChangesFromParent = true
    }
}

extension PersistenceController {
    func save() {
        let context = container.viewContext
        
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                let nsError = error as NSError
                fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
            }
        }
    }
} 