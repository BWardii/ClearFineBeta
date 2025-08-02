//
//  FineListView.swift
//  clearFine
//
//  Created by m1 on 24/06/2025.
//

import SwiftUI

struct FineListView: View {
    @ObservedObject var dataService: DataService
    @State private var showingFineDetail: Fine?
    @State private var showingFilterSheet = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Search and filter bar
                searchAndFilterBar
                
                // Fine list
                if dataService.filteredFines.isEmpty {
                    emptyStateView
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(dataService.filteredFines, id: \.id) { fine in
                                FineRowView(fine: fine, dataService: dataService)
                                    .onTapGesture {
                                        showingFineDetail = fine
                                    }
                            }
                        }
                        .padding()
                    }
                }
            }
            .primaryBackground()
            .navigationTitle("My Fines")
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
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingFilterSheet = true }) {
                        Image(systemName: "line.3.horizontal.decrease.circle")
                            .foregroundColor(Color.textPrimary)
                    }
                }
            }
            .sheet(item: $showingFineDetail) { fine in
                FineDetailView(fine: fine, dataService: dataService)
            }
            .sheet(isPresented: $showingFilterSheet) {
                FilterSheetView(dataService: dataService)
            }
            .refreshable {
                dataService.fetchFines()
            }
        }
    }
    
    private var searchAndFilterBar: some View {
        VStack(spacing: 16) {
            // Search bar
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(Color.accentGreen.opacity(0.1))
                        .frame(width: 32, height: 32)
                    
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(Color.accentGreen)
                        .font(.system(size: 14, weight: .semibold))
                }
                
                TextField("Search fines...", text: $dataService.searchText)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                
                if !dataService.searchText.isEmpty {
                    Button("Clear") {
                        dataService.searchText = ""
                    }
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(Color.accentGreen)
                }
            }
            
            // Status filter chips
            if dataService.selectedStatus != nil {
                HStack {
                    FilterChip(
                        title: dataService.selectedStatus?.displayName ?? "",
                        isSelected: true
                    ) {
                        dataService.selectedStatus = nil
                    }
                    
                    Spacer()
                }
            }
        }
        .padding()
        .cardBackground()
        .padding(.horizontal)
        .padding(.bottom, 8)
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 24) {
            ZStack {
                Circle()
                    .fill(Color.accentGreen.opacity(0.1))
                    .frame(width: 120, height: 120)
                
                Image(systemName: dataService.fines.isEmpty ? "doc.badge.plus" : "magnifyingglass")
                    .font(.system(size: 48))
                    .foregroundColor(Color.accentGreen)
            }
            
            VStack(spacing: 12) {
                Text(dataService.fines.isEmpty ? "No Fines Yet" : "No Results")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(Color.textPrimary)
                
                Text(dataService.fines.isEmpty ? "Add your first parking fine to get started" : "Try adjusting your search or filters")
                    .font(.subheadline)
                    .foregroundColor(Color.textPrimary.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
            
            Button(dataService.fines.isEmpty ? "Add Fine" : "Clear Filters") {
                if dataService.fines.isEmpty {
                    // Navigate to add fine
                } else {
                    clearFilters()
                }
            }
            .buttonStyle(.borderedProminent)
            .tint(Color.accentGreen)
            .controlSize(.large)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
    
    private func deleteFines(offsets: IndexSet) {
        for index in offsets {
            let fine = dataService.filteredFines[index]
            dataService.deleteFine(fine)
        }
    }
    
    private func clearFilters() {
        dataService.searchText = ""
        dataService.selectedStatus = nil
    }
}

struct FineRowView: View {
    let fine: Fine
    @ObservedObject var dataService: DataService
    @State private var showingActionSheet = false
    
    var body: some View {
        HStack(spacing: 16) {
            // Status indicator
            RoundedRectangle(cornerRadius: 4)
                .fill(statusColor)
                .frame(width: 6, height: 70)
            
            VStack(alignment: .leading, spacing: 6) {
                // Header with reference and status
                HStack {
                    Text(fine.referenceNumber)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(Color.textOnWhite)
                    
                    Spacer()
                    
                    StatusBadge(status: fine.statusEnum)
                }
                
                // Location and date
                Text(fine.location)
                    .font(.caption)
                    .foregroundColor(Color.textOnWhite.opacity(0.7))
                    .lineLimit(1)
                
                Text("Due: \(fine.dueDate, formatter: DateFormatter.short)")
                    .font(.caption)
                    .foregroundColor(fine.isOverdue ? Color.errorRed : Color.textOnWhite.opacity(0.7))
                
                // Amount
                HStack {
                    Text("£\(String(format: "%.2f", fine.currentAmount))")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(Color.textOnWhite)
                    
                    if fine.hasEarlyPaymentDiscount {
                        Text("(Save £\(String(format: "%.2f", fine.amount - fine.discountAmount)))")
                            .font(.caption)
                            .foregroundColor(Color.accentGreen)
                    }
                    
                    Spacer()
                }
            }
            
            // Action button
            Button(action: { showingActionSheet = true }) {
                ZStack {
                    Circle()
                        .fill(Color.textOnWhite.opacity(0.1))
                        .frame(width: 32, height: 32)
                    
                    Image(systemName: "ellipsis")
                        .foregroundColor(Color.textOnWhite.opacity(0.7))
                        .font(.system(size: 14, weight: .medium))
                }
            }
        }
        .padding()
        .cardBackground()
        .confirmationDialog("Fine Actions", isPresented: $showingActionSheet) {
            if fine.statusEnum == .unpaid {
                Button("Mark as Paid") {
                    dataService.markAsPaid(fine)
                }
                
                Button("Mark as Disputed") {
                    dataService.markAsDisputed(fine)
                }
            }
            
            Button("Delete", role: .destructive) {
                dataService.deleteFine(fine)
            }
            
            Button("Cancel", role: .cancel) { }
        }
    }
    
    private var statusColor: Color {
        switch fine.statusEnum {
        case .unpaid: return Color.warningOrange
        case .paid: return Color.accentGreen
        case .disputed: return Color.brightBlue
        case .overdue: return Color.errorRed
        }
    }
}

struct StatusBadge: View {
    let status: FineStatus
    
    var body: some View {
        Text(status.displayName)
            .font(.caption2)
            .fontWeight(.semibold)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(backgroundColor)
            .foregroundColor(foregroundColor)
            .clipShape(Capsule())
    }
    
    private var backgroundColor: Color {
        switch status {
        case .unpaid: return Color.warningOrange.opacity(0.15)
        case .paid: return Color.accentGreen.opacity(0.15)
        case .disputed: return Color.brightBlue.opacity(0.15)
        case .overdue: return Color.errorRed.opacity(0.15)
        }
    }
    
    private var foregroundColor: Color {
        switch status {
        case .unpaid: return Color.warningOrange
        case .paid: return Color.accentGreen
        case .disputed: return Color.brightBlue
        case .overdue: return Color.errorRed
        }
    }
}

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Text(title)
                    .font(.caption)
                    .fontWeight(.semibold)
                
                if isSelected {
                    Image(systemName: "xmark")
                        .font(.system(size: 10, weight: .bold))
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(isSelected ? Color.accentGreen : Color.textOnWhite.opacity(0.1))
            .foregroundColor(isSelected ? .white : Color.textOnWhite)
            .clipShape(Capsule())
        }
    }
}

struct FilterSheetView: View {
    @ObservedObject var dataService: DataService
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Filter by Status")
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundColor(Color.textPrimary)
                    
                    VStack(spacing: 12) {
                        ForEach(FineStatus.allCases, id: \.self) { status in
                            HStack {
                                StatusBadge(status: status)
                                
                                Text(status.displayName)
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                    .foregroundColor(Color.textOnWhite)
                                
                                Spacer()
                                
                                if dataService.selectedStatus == status {
                                    ZStack {
                                        Circle()
                                            .fill(Color.accentGreen)
                                            .frame(width: 20, height: 20)
                                        
                                        Image(systemName: "checkmark")
                                            .foregroundColor(.white)
                                            .font(.system(size: 10, weight: .bold))
                                    }
                                }
                            }
                            .padding(.vertical, 4)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                dataService.selectedStatus = dataService.selectedStatus == status ? nil : status
                            }
                        }
                    }
                    .padding()
                    .cardBackground()
                }
                
                Spacer()
            }
            .padding()
            .primaryBackground()
            .navigationTitle("Filter Fines")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(Color.accentGreen)
                }
            }
        }
    }
}

extension DateFormatter {
    static let short: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        return formatter
    }()
}

#Preview {
    FineListView(dataService: DataService(context: PersistenceController.preview.container.viewContext))
} 