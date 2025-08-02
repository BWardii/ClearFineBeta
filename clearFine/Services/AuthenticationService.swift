//
//  AuthenticationService.swift
//  clearFine
//
//  Created by m1 on 24/06/2025.
//

import Foundation
import LocalAuthentication
import CoreData
import Combine

class AuthenticationService: ObservableObject {
    @Published var isAuthenticated = false
    @Published var currentUser: User?
    @Published var authenticationError: String?
    
    private var context: NSManagedObjectContext
    private var cancellables = Set<AnyCancellable>()
    
    init(context: NSManagedObjectContext) {
        self.context = context
        checkAuthenticationStatus()
    }
    
    func signUp(email: String, password: String, firstName: String, lastName: String, phoneNumber: String? = nil) {
        // In a real app, you would validate with a backend service
        // For this demo, we'll create a local user
        guard !email.isEmpty, !password.isEmpty, !firstName.isEmpty, !lastName.isEmpty else {
            authenticationError = "Please fill in all required fields"
            return
        }
        
        guard isValidEmail(email) else {
            authenticationError = "Please enter a valid email address"
            return
        }
        
        guard isValidPassword(password) else {
            authenticationError = "Password must be at least 8 characters with uppercase, lowercase, and number"
            return
        }
        
        // Check if user already exists
        let fetchRequest: NSFetchRequest<User> = User.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "email == %@", email)
        
        do {
            let existingUsers = try context.fetch(fetchRequest)
            if !existingUsers.isEmpty {
                authenticationError = "User with this email already exists"
                return
            }
        } catch {
            authenticationError = "Failed to check existing users"
            return
        }
        
        // Create new user
        let newUser = User(context: context)
        newUser.id = UUID()
        newUser.email = email
        newUser.firstName = firstName
        newUser.lastName = lastName
        newUser.phoneNumber = phoneNumber
        newUser.isAuthenticated = true
        newUser.createdDate = Date()
        newUser.updatedDate = Date()
        
        // Set default notification preferences
        newUser.enableNotifications = true
        newUser.notifyDayAfterEntry = true
        newUser.notifyDiscountExpiry = true
        newUser.notifyBeforeDue = true
        newUser.notifyOverdue = true
        newUser.reminderDaysBefore = 2
        
        // Set default privacy settings
        newUser.enableCloudSync = false
        newUser.enableBiometricAuth = false
        
        do {
            try context.save()
            self.currentUser = newUser
            self.isAuthenticated = true
            self.authenticationError = nil
        } catch {
            authenticationError = "Failed to create user account"
        }
    }
    
    func signIn(email: String, password: String) {
        guard !email.isEmpty, !password.isEmpty else {
            authenticationError = "Please enter email and password"
            return
        }
        
        let fetchRequest: NSFetchRequest<User> = User.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "email == %@", email)
        
        do {
            let users = try context.fetch(fetchRequest)
            if let user = users.first {
                // In a real app, you would verify password with backend
                user.isAuthenticated = true
                user.updatedDate = Date()
                try context.save()
                
                self.currentUser = user
                self.isAuthenticated = true
                self.authenticationError = nil
            } else {
                authenticationError = "Invalid email or password"
            }
        } catch {
            authenticationError = "Failed to sign in"
        }
    }
    
    func signOut() {
        currentUser?.isAuthenticated = false
        try? context.save()
        currentUser = nil
        isAuthenticated = false
    }
    
    func authenticateWithBiometrics() {
        let context = LAContext()
        var error: NSError?
        
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            authenticationError = "Biometric authentication not available"
            return
        }
        
        let reason = "Authenticate to access ClearFine"
        
        context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason) { [weak self] success, authenticationError in
            DispatchQueue.main.async {
                if success {
                    self?.checkAuthenticationStatus()
                } else {
                    self?.authenticationError = "Biometric authentication failed"
                }
            }
        }
    }
    
    private func checkAuthenticationStatus() {
        let fetchRequest: NSFetchRequest<User> = User.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "isAuthenticated == %@", NSNumber(value: true))
        
        do {
            let users = try context.fetch(fetchRequest)
            if let user = users.first {
                self.currentUser = user
                self.isAuthenticated = true
            }
        } catch {
            print("Failed to check authentication status: \(error)")
        }
    }
    
    private func isValidEmail(_ email: String) -> Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}"
        let emailPred = NSPredicate(format:"SELF MATCHES %@", emailRegex)
        return emailPred.evaluate(with: email)
    }
    
    private func isValidPassword(_ password: String) -> Bool {
        let minLength = 8
        let hasUppercase = password.range(of: "[A-Z]", options: .regularExpression) != nil
        let hasLowercase = password.range(of: "[a-z]", options: .regularExpression) != nil
        let hasNumbers = password.range(of: "[0-9]", options: .regularExpression) != nil
        
        return password.count >= minLength && hasUppercase && hasLowercase && hasNumbers
    }
} 