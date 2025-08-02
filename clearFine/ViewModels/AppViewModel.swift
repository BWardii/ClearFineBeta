//
//  AppViewModel.swift
//  clearFine
//
//  Created by m1 on 24/06/2025.
//

import Foundation
import CoreData
import Combine

class AppViewModel: ObservableObject {
    @Published var showOnboarding = false
    @Published var selectedTab = 0
    @Published var isGuestMode = false
    @Published var showAuthentication = false
    
    let authService: AuthenticationService
    let dataService: DataService
    let ocrService = OCRService()
    let notificationService = NotificationService.shared
    
    private var cancellables = Set<AnyCancellable>()
    private let context: NSManagedObjectContext
    
    init(context: NSManagedObjectContext) {
        self.context = context
        self.authService = AuthenticationService(context: context)
        self.dataService = DataService(context: context)
        
        setupBindings()
        checkIfFirstLaunch()
    }
    
    private func setupBindings() {
        // Check authentication status
        authService.$isAuthenticated
            .sink { [weak self] isAuthenticated in
                if !isAuthenticated {
                    self?.selectedTab = 0
                }
            }
            .store(in: &cancellables)
        
        // Schedule notifications for new fines
        dataService.$fines
            .sink { [weak self] fines in
                self?.scheduleNotificationsForAllFines(fines)
            }
            .store(in: &cancellables)
    }
    
    private func checkIfFirstLaunch() {
        let hasLaunchedBefore = UserDefaults.standard.bool(forKey: "hasLaunchedBefore")
        if !hasLaunchedBefore {
            showOnboarding = true
            UserDefaults.standard.set(true, forKey: "hasLaunchedBefore")
        }
    }
    
    private func scheduleNotificationsForAllFines(_ fines: [Fine]) {
        guard let currentUser = authService.currentUser else { return }
        
        for fine in fines where fine.statusEnum == .unpaid {
            notificationService.scheduleNotificationsForFine(fine, user: currentUser)
        }
    }
    
    func completeOnboarding() {
        showOnboarding = false
    }
    
    func continueAsGuest() {
        isGuestMode = true
        showOnboarding = false
        showAuthentication = false
    }
    
    func showAuthenticationView() {
        showAuthentication = true
    }
    
    func hideAuthenticationView() {
        showAuthentication = false
    }
} 