//
//  NotificationService.swift
//  clearFine
//
//  Created by m1 on 24/06/2025.
//

import Foundation
import UserNotifications
import CoreData

class NotificationService: ObservableObject {
    static let shared = NotificationService()
    
    private let notificationCenter = UNUserNotificationCenter.current()
    
    private init() {}
    
    /// Schedule all notifications for a fine
    func scheduleNotificationsForFine(_ fine: Fine, user: User) {
        guard user.enableNotifications else { return }
        
        let fineId = fine.id.uuidString
        
        // Remove existing notifications for this fine
        cancelNotificationsForFine(fineId)
        
        // Schedule initial reminder (day after entry) if enabled
        if user.notifyDayAfterEntry {
            scheduleInitialReminder(for: fine, user: user)
        }
        
        // Schedule discount expiry reminder if applicable
        if user.notifyDiscountExpiry, let discountExpiry = fine.discountExpiryDate {
            scheduleDiscountExpiryReminder(for: fine, discountExpiry: discountExpiry, user: user)
        }
        
        // Schedule due date reminder
        if user.notifyBeforeDue {
            scheduleDueDateReminder(for: fine, user: user)
        }
        
        // Schedule overdue reminder
        if user.notifyOverdue {
            scheduleOverdueReminder(for: fine, user: user)
        }
    }
    
    /// Cancel all notifications for a specific fine
    func cancelNotificationsForFine(_ fineId: String) {
        let identifiers = [
            "\(fineId)_initial",
            "\(fineId)_discount",
            "\(fineId)_due",
            "\(fineId)_overdue"
        ]
        
        notificationCenter.removePendingNotificationRequests(withIdentifiers: identifiers)
    }
    
    /// Update overdue status and send notifications
    func checkAndUpdateOverdueFines(context: NSManagedObjectContext) {
        let fetchRequest: NSFetchRequest<Fine> = Fine.fetchRequest()
        let currentDate = Date() as NSDate
        fetchRequest.predicate = NSPredicate(format: "status == %@ AND dueDate < %@", "unpaid", currentDate)
        
        do {
            let overdueFines = try context.fetch(fetchRequest)
            for fine in overdueFines {
                fine.status = "overdue"
                sendOverdueNotification(for: fine)
            }
            try context.save()
        } catch {
            print("Failed to update overdue fines: \(error)")
        }
    }
    
    // MARK: - Private Methods
    
    private func scheduleInitialReminder(for fine: Fine, user: User) {
        let identifier = "\(fine.id.uuidString)_initial"
        let title = "Fine Added Reminder"
        let body = "Don't forget about your parking fine: \(fine.referenceNumber). Amount: £\(String(format: "%.2f", fine.currentAmount))"
        
        let triggerDate = Calendar.current.date(byAdding: .day, value: 1, to: fine.createdDate) ?? Date()
        scheduleNotification(identifier: identifier, title: title, body: body, date: triggerDate)
    }
    
    private func scheduleDiscountExpiryReminder(for fine: Fine, discountExpiry: Date, user: User) {
        let identifier = "\(fine.id.uuidString)_discount"
        let title = "Early Payment Discount Expiring"
        let discountAmount = fine.amount - fine.discountAmount
        let body = "Save £\(String(format: "%.2f", discountAmount)) on fine \(fine.referenceNumber). Discount expires soon!"
        
        let reminderDate = Calendar.current.date(byAdding: .day, value: -1, to: discountExpiry) ?? discountExpiry
        scheduleNotification(identifier: identifier, title: title, body: body, date: reminderDate)
    }
    
    private func scheduleDueDateReminder(for fine: Fine, user: User) {
        let identifier = "\(fine.id.uuidString)_due"
        let title = "Payment Due Soon"
        let body = "Fine \(fine.referenceNumber) is due in \(user.reminderDaysBefore) days. Amount: £\(String(format: "%.2f", fine.currentAmount))"
        
        let reminderDate = Calendar.current.date(byAdding: .day, value: -Int(user.reminderDaysBefore), to: fine.dueDate) ?? fine.dueDate
        scheduleNotification(identifier: identifier, title: title, body: body, date: reminderDate)
    }
    
    private func scheduleOverdueReminder(for fine: Fine, user: User) {
        let identifier = "\(fine.id.uuidString)_overdue"
        let title = "Payment Overdue"
        let body = "Fine \(fine.referenceNumber) is now overdue. Pay immediately to avoid additional penalties."
        
        let overdueDate = Calendar.current.date(byAdding: .day, value: 1, to: fine.dueDate) ?? fine.dueDate
        scheduleNotification(identifier: identifier, title: title, body: body, date: overdueDate)
    }
    
    private func sendOverdueNotification(for fine: Fine) {
        let identifier = "\(fine.id.uuidString)_overdue_immediate"
        let title = "Fine Overdue"
        let body = "Fine \(fine.referenceNumber) is overdue. Take immediate action to avoid penalties."
        
        scheduleNotification(identifier: identifier, title: title, body: body, date: Date())
    }
    
    private func scheduleNotification(identifier: String, title: String, body: String, date: Date) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        content.badge = 1
        
        let triggerDate = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: date)
        let trigger = UNCalendarNotificationTrigger(dateMatching: triggerDate, repeats: false)
        
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        
        notificationCenter.add(request) { error in
            if let error = error {
                print("Error scheduling notification: \(error)")
            }
        }
    }
} 