//
//  ProfileView.swift
//  clearFine
//
//  Created by m1 on 24/06/2025.
//

import SwiftUI

struct ProfileView: View {
    @ObservedObject var authService: AuthenticationService
    @ObservedObject var dataService: DataService
    @State private var showingEditProfile = false
    @State private var showingNotificationSettings = false
    @State private var showingAbout = false
    @State private var showingDeleteConfirmation = false
    
    var body: some View {
        NavigationView {
            Form {
                // User info section
                userInfoSection
                
                // Notification settings
                notificationSection
                
                // Privacy settings
                privacySection
                
                // App settings
                appSettingsSection
                
                // Data management
                dataManagementSection
                
                // Support and about
                supportSection
                
                // Sign out
                signOutSection
            }
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.large)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbarBackground(Color.primaryBlue, for: .navigationBar)
            .onAppear {
                // Set navigation title color to green
                let appearance = UINavigationBarAppearance()
                appearance.configureWithOpaqueBackground()
                appearance.backgroundColor = UIColor(Color.primaryBlue)
                appearance.largeTitleTextAttributes = [.foregroundColor: UIColor(Color.accentGreen)]
                appearance.titleTextAttributes = [.foregroundColor: UIColor(Color.accentGreen)]
                UINavigationBar.appearance().standardAppearance = appearance
                UINavigationBar.appearance().scrollEdgeAppearance = appearance
            }
            .sheet(isPresented: $showingEditProfile) {
                EditProfileView(authService: authService)
            }
            .sheet(isPresented: $showingNotificationSettings) {
                NotificationSettingsView(authService: authService)
            }
            .sheet(isPresented: $showingAbout) {
                AboutView()
            }
            .alert("Delete Account", isPresented: $showingDeleteConfirmation) {
                Button("Cancel", role: .cancel) { }
                Button("Delete", role: .destructive) {
                    deleteAccount()
                }
            } message: {
                Text("This will permanently delete your account and all fine data. This action cannot be undone.")
            }
        }
    }
    
    private var userInfoSection: some View {
        Section {
            HStack(spacing: 16) {
                // Profile image placeholder
                Circle()
                    .fill(Color.blue.opacity(0.2))
                    .frame(width: 60, height: 60)
                    .overlay(
                        Text(authService.currentUser?.firstName.prefix(1) ?? "U")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.blue)
                    )
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(authService.currentUser?.fullName ?? "User")
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    Text(authService.currentUser?.email ?? "")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    if let phone = authService.currentUser?.phoneNumber, !phone.isEmpty {
                        Text(phone)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                Spacer()
                
                Button("Edit") {
                    showingEditProfile = true
                }
                .font(.subheadline)
                .foregroundColor(.blue)
            }
            .padding(.vertical, 8)
        }
    }
    
    private var notificationSection: some View {
        Section("Notifications") {
            HStack {
                Image(systemName: "bell.fill")
                    .foregroundColor(.blue)
                    .frame(width: 24)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Notification Settings")
                        .font(.subheadline)
                    
                    Text(notificationStatusText)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .contentShape(Rectangle())
            .onTapGesture {
                showingNotificationSettings = true
            }
        }
    }
    
    private var privacySection: some View {
        Section("Privacy & Security") {
            Toggle(isOn: Binding(
                get: { authService.currentUser?.enableBiometricAuth ?? false },
                set: { newValue in
                    authService.currentUser?.enableBiometricAuth = newValue
                    try? authService.currentUser?.managedObjectContext?.save()
                }
            )) {
                HStack {
                    Image(systemName: "faceid")
                        .foregroundColor(.green)
                        .frame(width: 24)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Biometric Authentication")
                            .font(.subheadline)
                        
                        Text("Use Face ID or Touch ID to unlock")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            
            Toggle(isOn: Binding(
                get: { authService.currentUser?.enableCloudSync ?? false },
                set: { newValue in
                    authService.currentUser?.enableCloudSync = newValue
                    try? authService.currentUser?.managedObjectContext?.save()
                }
            )) {
                HStack {
                    Image(systemName: "icloud.fill")
                        .foregroundColor(.blue)
                        .frame(width: 24)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("iCloud Sync")
                            .font(.subheadline)
                        
                        Text("Sync data across your devices")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
    }
    
    private var appSettingsSection: some View {
        Section("App Settings") {
            // Dark mode toggle
            HStack {
                Image(systemName: "moon.fill")
                    .foregroundColor(.purple)
                    .frame(width: 24)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Appearance")
                        .font(.subheadline)
                    
                    Text("Follows system setting")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
    }
    
    private var dataManagementSection: some View {
        Section("Data Management") {
            Button(action: exportAllData) {
                HStack {
                    Image(systemName: "square.and.arrow.up.fill")
                        .foregroundColor(.blue)
                        .frame(width: 24)
                    
                    Text("Export All Data")
                        .foregroundColor(.primary)
                    
                    Spacer()
                }
            }
            
            Button(action: clearAllData) {
                HStack {
                    Image(systemName: "trash.fill")
                        .foregroundColor(.red)
                        .frame(width: 24)
                    
                    Text("Clear All Fines")
                        .foregroundColor(.red)
                    
                    Spacer()
                }
            }
        }
    }
    
    private var supportSection: some View {
        Section("Support & About") {
            Button(action: { showingAbout = true }) {
                HStack {
                    Image(systemName: "info.circle.fill")
                        .foregroundColor(.blue)
                        .frame(width: 24)
                    
                    Text("About ClearFine")
                        .foregroundColor(.primary)
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Button(action: contactSupport) {
                HStack {
                    Image(systemName: "envelope.fill")
                        .foregroundColor(.green)
                        .frame(width: 24)
                    
                    Text("Contact Support")
                        .foregroundColor(.primary)
                    
                    Spacer()
                }
            }
            
            Button(action: rateApp) {
                HStack {
                    Image(systemName: "star.fill")
                        .foregroundColor(.yellow)
                        .frame(width: 24)
                    
                    Text("Rate App")
                        .foregroundColor(.primary)
                    
                    Spacer()
                }
            }
        }
    }
    
    private var signOutSection: some View {
        Section {
            Button("Sign Out") {
                authService.signOut()
            }
            .foregroundColor(.red)
            .frame(maxWidth: .infinity)
            
            Button("Delete Account") {
                showingDeleteConfirmation = true
            }
            .foregroundColor(.red)
            .frame(maxWidth: .infinity)
        }
    }
    
    private var notificationStatusText: String {
        guard let user = authService.currentUser else { return "Not configured" }
        
        if !user.enableNotifications {
            return "Disabled"
        }
        
        let enabledCount = [
            user.notifyDayAfterEntry,
            user.notifyDiscountExpiry,
            user.notifyBeforeDue,
            user.notifyOverdue
        ].filter { $0 }.count
        
        return "\(enabledCount) of 4 enabled"
    }
    
    private func exportAllData() {
        let csvData = dataService.exportToCSV()
        let activityVC = UIActivityViewController(
            activityItems: [csvData],
            applicationActivities: nil
        )
        
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first {
            window.rootViewController?.present(activityVC, animated: true)
        }
    }
    
    private func clearAllData() {
        for fine in dataService.fines {
            dataService.deleteFine(fine)
        }
    }
    
    private func contactSupport() {
        if let url = URL(string: "mailto:support@clearfine.app") {
            UIApplication.shared.open(url)
        }
    }
    
    private func rateApp() {
        // In a real app, you would use the StoreKit framework
        if let url = URL(string: "https://apps.apple.com/app/clearfine") {
            UIApplication.shared.open(url)
        }
    }
    
    private func deleteAccount() {
        // Clear all data
        clearAllData()
        
        // Delete user
        if let user = authService.currentUser {
            user.managedObjectContext?.delete(user)
            try? user.managedObjectContext?.save()
        }
        
        // Sign out
        authService.signOut()
    }
}

struct EditProfileView: View {
    @ObservedObject var authService: AuthenticationService
    @Environment(\.dismiss) private var dismiss
    
    @State private var firstName: String = ""
    @State private var lastName: String = ""
    @State private var phoneNumber: String = ""
    @State private var showingAlert = false
    @State private var alertMessage = ""
    
    var body: some View {
        NavigationView {
            Form {
                Section("Personal Information") {
                    TextField("First Name", text: $firstName)
                    TextField("Last Name", text: $lastName)
                    TextField("Phone Number", text: $phoneNumber)
                        .keyboardType(.phonePad)
                }
            }
            .navigationTitle("Edit Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveProfile()
                    }
                    .fontWeight(.semibold)
                }
            }
            .alert("Profile Updated", isPresented: $showingAlert) {
                Button("OK") {
                    dismiss()
                }
            } message: {
                Text(alertMessage)
            }
            .onAppear {
                loadCurrentProfile()
            }
        }
    }
    
    private func loadCurrentProfile() {
        guard let user = authService.currentUser else { return }
        firstName = user.firstName
        lastName = user.lastName
        phoneNumber = user.phoneNumber ?? ""
    }
    
    private func saveProfile() {
        guard let user = authService.currentUser else { return }
        
        user.firstName = firstName
        user.lastName = lastName
        user.phoneNumber = phoneNumber.isEmpty ? nil : phoneNumber
        user.updatedDate = Date()
        
        do {
            try user.managedObjectContext?.save()
            alertMessage = "Your profile has been updated successfully."
            showingAlert = true
        } catch {
            alertMessage = "Failed to update profile. Please try again."
            showingAlert = true
        }
    }
}

struct NotificationSettingsView: View {
    @ObservedObject var authService: AuthenticationService
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            Form {
                Section("Notification Types") {
                    Toggle("Fine Added Reminder", isOn: Binding(
                        get: { authService.currentUser?.notifyDayAfterEntry ?? true },
                        set: { authService.currentUser?.notifyDayAfterEntry = $0; saveSettings() }
                    ))
                    
                    Toggle("Discount Expiry", isOn: Binding(
                        get: { authService.currentUser?.notifyDiscountExpiry ?? true },
                        set: { authService.currentUser?.notifyDiscountExpiry = $0; saveSettings() }
                    ))
                    
                    Toggle("Payment Due Soon", isOn: Binding(
                        get: { authService.currentUser?.notifyBeforeDue ?? true },
                        set: { authService.currentUser?.notifyBeforeDue = $0; saveSettings() }
                    ))
                    
                    Toggle("Overdue Notifications", isOn: Binding(
                        get: { authService.currentUser?.notifyOverdue ?? true },
                        set: { authService.currentUser?.notifyOverdue = $0; saveSettings() }
                    ))
                }
                
                Section("Timing") {
                    Stepper("Remind \(authService.currentUser?.reminderDaysBefore ?? 2) days before due date",
                            value: Binding(
                                get: { Int(authService.currentUser?.reminderDaysBefore ?? 2) },
                                set: { authService.currentUser?.reminderDaysBefore = Int16($0); saveSettings() }
                            ),
                            in: 1...7)
                }
            }
            .navigationTitle("Notifications")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func saveSettings() {
        try? authService.currentUser?.managedObjectContext?.save()
    }
}

struct AboutView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // App icon and info
                    VStack(spacing: 16) {
                        Image(systemName: "car.circle.fill")
                            .font(.system(size: 80))
                            .foregroundColor(.blue)
                        
                        Text("ClearFine")
                            .font(.title)
                            .fontWeight(.bold)
                        
                        Text("Version 1.0.0")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    // Description
                    VStack(alignment: .leading, spacing: 16) {
                        Text("About")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        Text("ClearFine is your smart parking fine manager. Never miss a payment deadline again with intelligent reminders, OCR scanning, and comprehensive fine tracking.")
                            .font(.body)
                            .foregroundColor(.secondary)
                    }
                    
                    // Features
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Features")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            FeatureRow(icon: "camera.fill", text: "OCR scanning for automatic data entry")
                            FeatureRow(icon: "bell.fill", text: "Smart payment reminders")
                            FeatureRow(icon: "chart.bar.fill", text: "Detailed analytics and insights")
                            FeatureRow(icon: "lock.shield.fill", text: "Privacy-first data protection")
                            FeatureRow(icon: "faceid", text: "Biometric authentication")
                        }
                    }
                    
                    // Legal
                    VStack(spacing: 12) {
                        Button("Privacy Policy") {
                            // Open privacy policy
                        }
                        .foregroundColor(.blue)
                        
                        Button("Terms of Service") {
                            // Open terms of service
                        }
                        .foregroundColor(.blue)
                    }
                }
                .padding()
            }
            .navigationTitle("About")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct FeatureRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.blue)
                .frame(width: 20)
            
            Text(text)
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Spacer()
        }
    }
}

#Preview {
    let context = PersistenceController.preview.container.viewContext
    let authService = AuthenticationService(context: context)
    let dataService = DataService(context: context)
    
    return ProfileView(authService: authService, dataService: dataService)
} 