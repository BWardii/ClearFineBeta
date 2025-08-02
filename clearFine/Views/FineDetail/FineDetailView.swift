//
//  FineDetailView.swift
//  clearFine
//
//  Created by m1 on 24/06/2025.
//

import SwiftUI

struct FineDetailView: View {
    let fine: Fine
    @ObservedObject var dataService: DataService
    @Environment(\.dismiss) private var dismiss
    @State private var showingEditView = false
    @State private var showingImageViewer = false
    @State private var showingPaymentSheet = false
    @State private var showingDisputeSheet = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Header section
                    headerSection
                    
                    // Fine image
                    if let imageData = fine.fineImageData,
                       let image = UIImage(data: imageData) {
                        imageSection(image)
                    }
                    
                    // Status and amount section
                    statusAmountSection
                    
                    // Details sections
                    detailsSection
                    
                    // Payment section
                    if fine.statusEnum == .unpaid {
                        paymentSection
                    }
                    
                    // Action buttons
                    actionButtonsSection
                }
                .padding()
            }
            .navigationTitle("Fine Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Edit") {
                        showingEditView = true
                    }
                }
            }
            .sheet(isPresented: $showingEditView) {
                // Edit fine view would go here
                Text("Edit Fine View")
            }
            .sheet(isPresented: $showingImageViewer) {
                if let imageData = fine.fineImageData,
                   let image = UIImage(data: imageData) {
                    ImageViewer(image: image)
                }
            }
            .sheet(isPresented: $showingPaymentSheet) {
                PaymentOptionsView(fine: fine, dataService: dataService)
            }
            .sheet(isPresented: $showingDisputeSheet) {
                DisputeView(fine: fine, dataService: dataService)
            }
        }
    }
    
    private var headerSection: some View {
        VStack(spacing: 8) {
            Text(fine.referenceNumber)
                .font(.title2)
                .fontWeight(.bold)
            
            Text(fine.location)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            StatusBadge(status: fine.statusEnum)
        }
    }
    
    private func imageSection(_ image: UIImage) -> some View {
        Button(action: { showingImageViewer = true }) {
            Image(uiImage: image)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(maxHeight: 200)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                )
        }
    }
    
    private var statusAmountSection: some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Amount Due")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text("£\(String(format: "%.2f", fine.currentAmount))")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(fine.statusEnum == .overdue ? .red : .primary)
                }
                
                Spacer()
                
                if fine.hasEarlyPaymentDiscount && fine.statusEnum == .unpaid {
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("You Save")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Text("£\(String(format: "%.2f", fine.amount - fine.discountAmount))")
                            .font(.title3)
                            .fontWeight(.semibold)
                            .foregroundColor(.green)
                    }
                }
            }
            
            if fine.hasEarlyPaymentDiscount && fine.statusEnum == .unpaid,
               let discountExpiry = fine.discountExpiryDate {
                VStack(spacing: 4) {
                    Text("Early Payment Discount")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    Text("Expires: \(discountExpiry, formatter: DateFormatter.medium)")
                        .font(.caption)
                        .foregroundColor(discountExpiry < Date() ? .red : .secondary)
                }
                .padding()
                .background(Color.green.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 8))
            }
        }
    }
    
    private var detailsSection: some View {
        VStack(spacing: 16) {
            DetailCard(title: "Issue Information") {
                VStack(spacing: 8) {
                    DetailRow(label: "Issue Date", value: fine.issueDate, formatter: DateFormatter.medium)
                    DetailRow(label: "Due Date", value: fine.dueDate, formatter: DateFormatter.medium)
                    DetailRow(label: "Issuing Authority", value: fine.issuingAuthority)
                }
            }
            
            DetailCard(title: "Violation Details") {
                VStack(spacing: 8) {
                    DetailRow(label: "Vehicle Registration", value: fine.vehicleRegistration)
                    DetailRow(label: "Offense Type", value: fine.offenseType)
                    if !fine.offenseDescription.isEmpty {
                        DetailRow(label: "Description", value: fine.offenseDescription)
                    }
                }
            }
            
            if fine.statusEnum == .paid, let paymentDate = fine.paymentDate {
                DetailCard(title: "Payment Information") {
                    DetailRow(label: "Payment Date", value: paymentDate, formatter: DateFormatter.medium)
                }
            }
            
            if fine.isDisputed {
                DetailCard(title: "Dispute Status") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("This fine is currently under dispute")
                            .font(.subheadline)
                            .foregroundColor(.blue)
                        
                        if let notes = fine.notes, !notes.isEmpty {
                            Text("Notes: \(notes)")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
            
            if let notes = fine.notes, !notes.isEmpty && !fine.isDisputed {
                DetailCard(title: "Notes") {
                    Text(notes)
                        .font(.body)
                }
            }
        }
    }
    
    private var paymentSection: some View {
        VStack(spacing: 12) {
            Text("Payment Options")
                .font(.headline)
                .fontWeight(.semibold)
            
            VStack(spacing: 8) {
                PaymentOptionButton(
                    title: "Pay Online",
                    subtitle: "Official payment portal",
                    icon: "creditcard.fill",
                    color: .blue
                ) {
                    showingPaymentSheet = true
                }
                
                PaymentOptionButton(
                    title: "Mark as Paid",
                    subtitle: "Already paid elsewhere",
                    icon: "checkmark.circle.fill",
                    color: .green
                ) {
                    dataService.markAsPaid(fine)
                }
            }
        }
    }
    
    private var actionButtonsSection: some View {
        VStack(spacing: 12) {
            if fine.statusEnum == .unpaid {
                Button("Dispute This Fine") {
                    showingDisputeSheet = true
                }
                .buttonStyle(.bordered)
                .foregroundColor(.blue)
            }
            
            Button("Delete Fine") {
                dataService.deleteFine(fine)
                dismiss()
            }
            .buttonStyle(.bordered)
            .foregroundColor(.red)
        }
    }
}

struct DetailCard<Content: View>: View {
    let title: String
    let content: Content
    
    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)
                .fontWeight(.semibold)
            
            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct DetailRow: View {
    let label: String
    let value: String
    
    init(label: String, value: String) {
        self.label = label
        self.value = value
    }
    
    init(label: String, value: Date, formatter: DateFormatter) {
        self.label = label
        self.value = formatter.string(from: value)
    }
    
    var body: some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Spacer()
            
            Text(value)
                .font(.subheadline)
                .fontWeight(.medium)
        }
    }
}

struct PaymentOptionButton: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .foregroundColor(color)
                    .font(.title2)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.primary)
                    
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding()
            .background(Color(.systemGray6))
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct ImageViewer: View {
    let image: UIImage
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView([.horizontal, .vertical]) {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
            }
            .navigationTitle("Fine Image")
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

struct PaymentOptionsView: View {
    let fine: Fine
    @ObservedObject var dataService: DataService
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text("Payment Options")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("Choose how you'd like to pay your fine")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                
                VStack(spacing: 12) {
                    Button("Open Official Payment Portal") {
                        // Open payment URL
                        dismiss()
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    
                    Button("I've Already Paid") {
                        dataService.markAsPaid(fine)
                        dismiss()
                    }
                    .buttonStyle(.bordered)
                }
                
                Spacer()
            }
            .padding()
            .navigationTitle("Payment")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct DisputeView: View {
    let fine: Fine
    @ObservedObject var dataService: DataService
    @Environment(\.dismiss) private var dismiss
    @State private var disputeNotes = ""
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                VStack(spacing: 8) {
                    Text("Dispute Fine")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text("Provide details about why you're disputing this fine")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Dispute Reason")
                        .font(.headline)
                    
                    TextField("Enter your dispute reason...", text: $disputeNotes, axis: .vertical)
                        .textFieldStyle(.roundedBorder)
                        .lineLimit(5...10)
                }
                
                Button("Submit Dispute") {
                    dataService.markAsDisputed(fine, notes: disputeNotes)
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(disputeNotes.isEmpty)
                
                Spacer()
            }
            .padding()
            .navigationTitle("Dispute")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
}

extension DateFormatter {
    static let medium: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter
    }()
}

#Preview {
    let context = PersistenceController.preview.container.viewContext
    let dataService = DataService(context: context)
    
    // Create a sample fine for preview
    let sampleFine = Fine(context: context)
    sampleFine.id = UUID()
    sampleFine.referenceNumber = "PF123456789"
    sampleFine.issueDate = Date()
    sampleFine.dueDate = Calendar.current.date(byAdding: .day, value: 28, to: Date()) ?? Date()
    sampleFine.location = "Main Street, City Centre"
    sampleFine.amount = 120.00
    sampleFine.discountAmount = 60.00
    sampleFine.issuingAuthority = "City Council"
    sampleFine.vehicleRegistration = "ABC123"
    sampleFine.offenseType = "Parking Violation"
    sampleFine.offenseDescription = "Parking in disabled bay without permit"
    sampleFine.status = "unpaid"
    sampleFine.createdDate = Date()
    sampleFine.updatedDate = Date()
    
    return FineDetailView(fine: sampleFine, dataService: dataService)
} 