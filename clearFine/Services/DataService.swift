//
//  DataService.swift
//  clearFine
//
//  Created by m1 on 24/06/2025.
//

import Foundation
import CoreData
import Combine

class DataService: ObservableObject {
    private var context: NSManagedObjectContext
    private var cancellables = Set<AnyCancellable>()
    
    @Published var fines: [Fine] = []
    @Published var filteredFines: [Fine] = []
    @Published var searchText = ""
    @Published var selectedStatus: FineStatus?
    
    init(context: NSManagedObjectContext) {
        self.context = context
        fetchFines()
        setupSearchAndFilter()
    }
    
    // MARK: - Fine Management
    
    func createFine(
        referenceNumber: String,
        issueDate: Date,
        dueDate: Date,
        discountExpiryDate: Date?,
        location: String,
        amount: Double,
        discountAmount: Double,
        issuingAuthority: String,
        vehicleRegistration: String,
        offenseType: String,
        offenseDescription: String,
        imageData: Data?,
        notes: String?
    ) -> Fine {
        let fine = Fine(context: context)
        fine.id = UUID()
        fine.referenceNumber = referenceNumber
        fine.issueDate = issueDate
        fine.dueDate = dueDate
        fine.discountExpiryDate = discountExpiryDate
        fine.location = location
        fine.amount = amount
        fine.discountAmount = discountAmount > 0 ? discountAmount : amount
        fine.issuingAuthority = issuingAuthority
        fine.vehicleRegistration = vehicleRegistration
        fine.offenseType = offenseType
        fine.offenseDescription = offenseDescription
        fine.status = FineStatus.unpaid.rawValue
        fine.paymentDate = nil
        fine.isDisputed = false
        fine.fineImageData = imageData
        fine.notes = notes
        fine.createdDate = Date()
        fine.updatedDate = Date()
        
        saveContext()
        fetchFines()
        
        return fine
    }
    
    func updateFine(_ fine: Fine) {
        fine.updatedDate = Date()
        saveContext()
        fetchFines()
    }
    
    func deleteFine(_ fine: Fine) {
        // Cancel any pending notifications
        NotificationService.shared.cancelNotificationsForFine(fine.id.uuidString)
        
        context.delete(fine)
        saveContext()
        fetchFines()
    }
    
    func markAsPaid(_ fine: Fine, paymentDate: Date = Date()) {
        fine.statusEnum = .paid
        fine.paymentDate = paymentDate
        fine.updatedDate = Date()
        
        // Cancel pending notifications
        NotificationService.shared.cancelNotificationsForFine(fine.id.uuidString)
        
        saveContext()
        fetchFines()
    }
    
    func markAsDisputed(_ fine: Fine, notes: String? = nil) {
        fine.statusEnum = .disputed
        fine.isDisputed = true
        if let notes = notes {
            fine.notes = notes
        }
        fine.updatedDate = Date()
        
        saveContext()
        fetchFines()
    }
    
    // MARK: - Data Fetching and Filtering
    
    func fetchFines() {
        let request: NSFetchRequest<Fine> = Fine.fetchRequest()
        request.sortDescriptors = [
            NSSortDescriptor(keyPath: \Fine.issueDate, ascending: false)
        ]
        
        do {
            fines = try context.fetch(request)
            applyFilters()
        } catch {
            print("Error fetching fines: \(error)")
        }
    }
    
    private func setupSearchAndFilter() {
        Publishers.CombineLatest($searchText, $selectedStatus)
            .debounce(for: .milliseconds(300), scheduler: RunLoop.main)
            .sink { [weak self] _, _ in
                self?.applyFilters()
            }
            .store(in: &cancellables)
    }
    
    private func applyFilters() {
        var filtered = fines
        
        // Apply status filter
        if let status = selectedStatus {
            filtered = filtered.filter { $0.statusEnum == status }
        }
        
        // Apply search filter
        if !searchText.isEmpty {
            filtered = filtered.filter { fine in
                fine.referenceNumber.localizedCaseInsensitiveContains(searchText) ||
                fine.location.localizedCaseInsensitiveContains(searchText) ||
                fine.issuingAuthority.localizedCaseInsensitiveContains(searchText) ||
                fine.vehicleRegistration.localizedCaseInsensitiveContains(searchText) ||
                fine.offenseType.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        filteredFines = filtered
    }
    
    // MARK: - Analytics
    
    func getTotalUnpaidAmount() -> Double {
        return fines.filter { $0.statusEnum == .unpaid || $0.statusEnum == .overdue }
                   .reduce(0) { $0 + $1.currentAmount }
    }
    
    func getTotalPaidAmount() -> Double {
        return fines.filter { $0.statusEnum == .paid }
                   .reduce(0) { $0 + $1.amount }
    }
    
    func getFineCountByStatus() -> [FineStatus: Int] {
        var counts: [FineStatus: Int] = [:]
        
        for status in FineStatus.allCases {
            counts[status] = fines.filter { $0.statusEnum == status }.count
        }
        
        return counts
    }
    
    func getMonthlySpending() -> [String: Double] {
        let calendar = Calendar.current
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "MMM yyyy"
        
        var monthlySpending: [String: Double] = [:]
        
        let paidFines = fines.filter { $0.statusEnum == .paid && $0.paymentDate != nil }
        
        for fine in paidFines {
            let monthKey = dateFormatter.string(from: fine.paymentDate!)
            monthlySpending[monthKey, default: 0] += fine.amount
        }
        
        return monthlySpending
    }
    
    func getMostCommonLocations() -> [(location: String, count: Int)] {
        let locationCounts = Dictionary(grouping: fines, by: { $0.location })
            .mapValues { $0.count }
        
        return locationCounts.sorted { $0.value > $1.value }
            .prefix(5)
            .map { (location: $0.key, count: $0.value) }
    }
    
    func getAverageFineMonthlyCost() -> Double {
        let calendar = Calendar.current
        let now = Date()
        
        guard let yearAgo = calendar.date(byAdding: .year, value: -1, to: now) else { return 0 }
        
        let recentFines = fines.filter { $0.createdDate >= yearAgo }
        let totalAmount = recentFines.reduce(0) { $0 + $1.amount }
        
        return recentFines.isEmpty ? 0 : totalAmount / 12.0
    }
    
    // MARK: - Export Functions
    
    func exportToCSV() -> String {
        var csvString = "Reference Number,Issue Date,Due Date,Location,Amount,Status,Vehicle Registration,Offense Type\n"
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .short
        
        for fine in fines {
            let row = [
                fine.referenceNumber,
                dateFormatter.string(from: fine.issueDate),
                dateFormatter.string(from: fine.dueDate),
                fine.location,
                String(format: "%.2f", fine.amount),
                fine.statusEnum.displayName,
                fine.vehicleRegistration,
                fine.offenseType
            ].joined(separator: ",")
            
            csvString += row + "\n"
        }
        
        return csvString
    }
    
    // MARK: - Private Methods
    
    private func saveContext() {
        do {
            try context.save()
        } catch {
            print("Error saving context: \(error)")
        }
    }
} 