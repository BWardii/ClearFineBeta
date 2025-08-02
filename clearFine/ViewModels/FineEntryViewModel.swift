//
//  FineEntryViewModel.swift
//  clearFine
//
//  Created by m1 on 24/06/2025.
//

import Foundation
import UIKit
import Combine

class FineEntryViewModel: ObservableObject {
    @Published var referenceNumber = ""
    @Published var issueDate = Date()
    @Published var dueDate = Calendar.current.date(byAdding: .day, value: 28, to: Date()) ?? Date()
    @Published var discountExpiryDate: Date?
    @Published var location = ""
    @Published var amount = ""
    @Published var discountAmount = ""
    @Published var issuingAuthority = ""
    @Published var vehicleRegistration = ""
    @Published var offenseType = ""
    @Published var offenseDescription = ""
    @Published var notes = ""
    @Published var fineImage: UIImage?
    
    @Published var hasEarlyPaymentDiscount = false
    @Published var isProcessingOCR = false
    @Published var showImagePicker = false
    @Published var showCamera = false
    @Published var validationErrors: [String] = []
    @Published var showValidationAlert = false
    
    private let dataService: DataService
    private let ocrService: OCRService
    private let authService: AuthenticationService
    private var cancellables = Set<AnyCancellable>()
    
    init(dataService: DataService, ocrService: OCRService, authService: AuthenticationService) {
        self.dataService = dataService
        self.ocrService = ocrService
        self.authService = authService
        
        setupBindings()
        setupDefaultValues()
    }
    
    private func setupBindings() {
        // Update discount expiry date when issue date changes
        $issueDate
            .sink { [weak self] newDate in
                if self?.hasEarlyPaymentDiscount == true {
                    self?.discountExpiryDate = Calendar.current.date(byAdding: .day, value: 14, to: newDate)
                }
            }
            .store(in: &cancellables)
        
        // Update due date when issue date changes
        $issueDate
            .sink { [weak self] newDate in
                self?.dueDate = Calendar.current.date(byAdding: .day, value: 28, to: newDate) ?? newDate
            }
            .store(in: &cancellables)
        
        // Handle early payment discount toggle
        $hasEarlyPaymentDiscount
            .sink { [weak self] hasDiscount in
                if hasDiscount {
                    self?.discountExpiryDate = Calendar.current.date(byAdding: .day, value: 14, to: self?.issueDate ?? Date())
                } else {
                    self?.discountExpiryDate = nil
                    self?.discountAmount = ""
                }
            }
            .store(in: &cancellables)
        
        // Monitor OCR processing
        ocrService.$isProcessing
            .assign(to: \.isProcessingOCR, on: self)
            .store(in: &cancellables)
    }
    
    private func setupDefaultValues() {
        // Set some common default values
        issuingAuthority = "City Council"
        offenseType = "Parking Violation"
    }
    
    func processImageWithOCR(_ image: UIImage) {
        fineImage = image
        
        ocrService.processImage(image) { [weak self] result in
            DispatchQueue.main.async {
                self?.handleOCRResult(result)
            }
        }
    }
    
    private func handleOCRResult(_ result: OCRResult?) {
        guard let result = result else { return }
        
        // Only populate empty fields to avoid overwriting user input
        if referenceNumber.isEmpty, let ref = result.referenceNumber {
            referenceNumber = ref
        }
        
        if let issueDate = result.issueDate {
            self.issueDate = issueDate
        }
        
        if let dueDate = result.dueDate {
            self.dueDate = dueDate
        }
        
        if location.isEmpty, let location = result.location {
            self.location = location
        }
        
        if amount.isEmpty, let amount = result.amount {
            self.amount = String(format: "%.2f", amount)
        }
        
        if discountAmount.isEmpty, let discountAmount = result.discountAmount {
            self.discountAmount = String(format: "%.2f", discountAmount)
            hasEarlyPaymentDiscount = true
        }
        
        if issuingAuthority.isEmpty || issuingAuthority == "City Council",
           let authority = result.issuingAuthority {
            issuingAuthority = authority
        }
        
        if vehicleRegistration.isEmpty, let registration = result.vehicleRegistration {
            vehicleRegistration = registration
        }
        
        if offenseType.isEmpty || offenseType == "Parking Violation",
           let type = result.offenseType {
            offenseType = type
        }
        
        if offenseDescription.isEmpty, let description = result.offenseDescription {
            offenseDescription = description
        }
    }
    
    func saveFine() -> Bool {
        guard validateForm() else {
            showValidationAlert = true
            return false
        }
        
        let imageData = fineImage?.jpegData(compressionQuality: 0.8)
        
        let fine = dataService.createFine(
            referenceNumber: referenceNumber.trimmingCharacters(in: .whitespacesAndNewlines),
            issueDate: issueDate,
            dueDate: dueDate,
            discountExpiryDate: hasEarlyPaymentDiscount ? discountExpiryDate : nil,
            location: location.trimmingCharacters(in: .whitespacesAndNewlines),
            amount: Double(amount) ?? 0.0,
            discountAmount: hasEarlyPaymentDiscount ? (Double(discountAmount) ?? 0.0) : 0.0,
            issuingAuthority: issuingAuthority.trimmingCharacters(in: .whitespacesAndNewlines),
            vehicleRegistration: vehicleRegistration.trimmingCharacters(in: .whitespacesAndNewlines),
            offenseType: offenseType.trimmingCharacters(in: .whitespacesAndNewlines),
            offenseDescription: offenseDescription.trimmingCharacters(in: .whitespacesAndNewlines),
            imageData: imageData,
            notes: notes.isEmpty ? nil : notes.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        
        // Schedule notifications
        if let currentUser = authService.currentUser {
            NotificationService.shared.scheduleNotificationsForFine(fine, user: currentUser)
        }
        
        resetForm()
        return true
    }
    
    private func validateForm() -> Bool {
        validationErrors.removeAll()
        
        if referenceNumber.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            validationErrors.append("Reference number is required")
        }
        
        if location.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            validationErrors.append("Location is required")
        }
        
        if amount.isEmpty || Double(amount) == nil || Double(amount)! <= 0 {
            validationErrors.append("Valid fine amount is required")
        }
        
        if hasEarlyPaymentDiscount {
            if discountAmount.isEmpty || Double(discountAmount) == nil || Double(discountAmount)! <= 0 {
                validationErrors.append("Valid discount amount is required")
            } else if let originalAmount = Double(amount),
                      let discount = Double(discountAmount),
                      discount >= originalAmount {
                validationErrors.append("Discount amount must be less than fine amount")
            }
        }
        
        if issuingAuthority.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            validationErrors.append("Issuing authority is required")
        }
        
        if vehicleRegistration.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            validationErrors.append("Vehicle registration is required")
        }
        
        if offenseType.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            validationErrors.append("Offense type is required")
        }
        
        if dueDate <= issueDate {
            validationErrors.append("Due date must be after issue date")
        }
        
        if hasEarlyPaymentDiscount,
           let discountExpiry = discountExpiryDate,
           discountExpiry <= issueDate || discountExpiry >= dueDate {
            validationErrors.append("Discount expiry date must be between issue date and due date")
        }
        
        return validationErrors.isEmpty
    }
    
    func resetForm() {
        referenceNumber = ""
        issueDate = Date()
        dueDate = Calendar.current.date(byAdding: .day, value: 28, to: Date()) ?? Date()
        discountExpiryDate = nil
        location = ""
        amount = ""
        discountAmount = ""
        issuingAuthority = "City Council"
        vehicleRegistration = ""
        offenseType = "Parking Violation"
        offenseDescription = ""
        notes = ""
        fineImage = nil
        hasEarlyPaymentDiscount = false
        validationErrors.removeAll()
    }
} 