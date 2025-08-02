//
//  FineEntryView.swift
//  clearFine
//
//  Created by m1 on 24/06/2025.
//

import SwiftUI
import PhotosUI

struct FineEntryView: View {
    @StateObject var viewModel: FineEntryViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var selectedPhoto: PhotosPickerItem?
    
    init(fineEntryViewModel: FineEntryViewModel) {
        _viewModel = StateObject(wrappedValue: fineEntryViewModel)
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Image section
                    imageSection
                    
                    // Basic information
                    basicInfoSection
                    
                    // Financial details
                    financialSection
                    
                    // Violation details
                    violationSection
                    
                    // Additional information
                    additionalInfoSection
                }
                .padding()
            }
            .primaryBackground()
            .navigationTitle("Add Fine")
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
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(Color.textPrimary)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        if viewModel.saveFine() {
                            dismiss()
                        }
                    }
                    .fontWeight(.semibold)
                    .foregroundColor(Color.accentGreen)
                }
            }
            .alert("Validation Error", isPresented: $viewModel.showValidationAlert) {
                Button("OK") { }
            } message: {
                Text(viewModel.validationErrors.joined(separator: "\n"))
            }
            .photosPicker(
                isPresented: $viewModel.showImagePicker,
                selection: $selectedPhoto,
                matching: .images
            )
            .sheet(isPresented: $viewModel.showCamera) {
                CameraView { image in
                    viewModel.processImageWithOCR(image)
                }
            }
            .onChange(of: selectedPhoto) { photoItem in
                guard let photoItem = photoItem else { return }
                
                Task {
                    if let data = try? await photoItem.loadTransferable(type: Data.self),
                       let image = UIImage(data: data) {
                        await MainActor.run {
                            viewModel.processImageWithOCR(image)
                        }
                    }
                }
            }
        }
    }
    
    private var imageSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Fine Image")
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundColor(Color.accentGreen)
            
            VStack(spacing: 16) {
                if let image = viewModel.fineImage {
                    Image(uiImage: image)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(maxHeight: 200)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    
                    HStack {
                        Button("Retake") {
                            viewModel.showCamera = true
                        }
                        .buttonStyle(.bordered)
                        .tint(Color.accentGreen)
                        
                        Spacer()
                        
                        Button("Remove") {
                            viewModel.fineImage = nil
                        }
                        .foregroundColor(Color.errorRed)
                    }
                } else {
                    VStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(Color.accentGreen.opacity(0.1))
                                .frame(width: 80, height: 80)
                            
                            Image(systemName: "camera.fill")
                                .font(.system(size: 32))
                                .foregroundColor(Color.accentGreen)
                        }
                        
                        Text("Add a photo of your parking fine")
                            .font(.subheadline)
                            .foregroundColor(Color.textOnWhite.opacity(0.7))
                            .multilineTextAlignment(.center)
                        
                        HStack(spacing: 16) {
                            Button("Camera") {
                                viewModel.showCamera = true
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(Color.accentGreen)
                            
                            Button("Photos") {
                                viewModel.showImagePicker = true
                            }
                            .buttonStyle(.bordered)
                            .tint(Color.accentGreen)
                        }
                    }
                    .padding(.vertical, 20)
                    .frame(maxWidth: .infinity)
                }
                
                if viewModel.isProcessingOCR {
                    HStack {
                        ProgressView()
                            .scaleEffect(0.8)
                            .tint(Color.accentGreen)
                        Text("Processing image...")
                            .font(.caption)
                            .foregroundColor(Color.textOnWhite.opacity(0.7))
                    }
                    .padding(.top, 8)
                }
            }
            .padding()
            .cardBackground()
        }
    }
    
    private var basicInfoSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Basic Information")
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundColor(Color.accentGreen)
            
            VStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Reference Number")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(Color.textOnWhite)
                    TextField("Enter reference number", text: $viewModel.referenceNumber)
                        .textInputAutocapitalization(.characters)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Issue Date")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(Color.textOnWhite)
                    DatePicker("", selection: $viewModel.issueDate, displayedComponents: .date)
                        .datePickerStyle(CompactDatePickerStyle())
                        .accentColor(Color.accentGreen)
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Due Date")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(Color.textOnWhite)
                    DatePicker("", selection: $viewModel.dueDate, displayedComponents: .date)
                        .datePickerStyle(CompactDatePickerStyle())
                        .accentColor(Color.accentGreen)
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Location")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(Color.textOnWhite)
                    TextField("Enter location", text: $viewModel.location)
                        .textInputAutocapitalization(.words)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                }
            }
            .padding()
            .cardBackground()
        }
    }
    
    private var financialSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Financial Details")
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundColor(Color.accentGreen)
            
            VStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Fine Amount")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(Color.textOnWhite)
                    TextField("Enter amount", text: $viewModel.amount)
                        .keyboardType(.decimalPad)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                }
                
                Toggle("Early Payment Discount", isOn: $viewModel.hasEarlyPaymentDiscount)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(Color.textOnWhite)
                    .tint(Color.accentGreen)
                
                if viewModel.hasEarlyPaymentDiscount {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Discount Amount")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(Color.textOnWhite)
                        TextField("Enter discount amount", text: $viewModel.discountAmount)
                            .keyboardType(.decimalPad)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                    }
                    
                    if let discountExpiry = viewModel.discountExpiryDate {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Discount Expires")
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .foregroundColor(Color.textOnWhite)
                            DatePicker("", selection: Binding(
                                get: { discountExpiry },
                                set: { viewModel.discountExpiryDate = $0 }
                            ), displayedComponents: .date)
                            .datePickerStyle(CompactDatePickerStyle())
                            .accentColor(Color.accentGreen)
                        }
                    }
                }
            }
            .padding()
            .cardBackground()
        }
    }
    
    private var violationSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Violation Details")
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundColor(Color.accentGreen)
            
            VStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Issuing Authority")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(Color.textOnWhite)
                    TextField("Enter issuing authority", text: $viewModel.issuingAuthority)
                        .textInputAutocapitalization(.words)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Vehicle Registration")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(Color.textOnWhite)
                    TextField("Enter registration number", text: $viewModel.vehicleRegistration)
                        .textInputAutocapitalization(.characters)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Offense Type")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(Color.textOnWhite)
                    TextField("Enter offense type", text: $viewModel.offenseType)
                        .textInputAutocapitalization(.words)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Offense Description")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(Color.textOnWhite)
                    TextField("Enter description", text: $viewModel.offenseDescription, axis: .vertical)
                        .lineLimit(2...4)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                }
            }
            .padding()
            .cardBackground()
        }
    }
    
    private var additionalInfoSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Additional Notes")
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundColor(Color.accentGreen)
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Notes (Optional)")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(Color.textOnWhite)
                TextField("Add any additional notes...", text: $viewModel.notes, axis: .vertical)
                    .lineLimit(3...6)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
            }
            .padding()
            .cardBackground()
        }
    }
}

struct CameraView: UIViewControllerRepresentable {
    let onImageCaptured: (UIImage) -> Void
    @Environment(\.dismiss) private var dismiss
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate = context.coordinator
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: CameraView
        
        init(_ parent: CameraView) {
            self.parent = parent
        }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let image = info[.originalImage] as? UIImage {
                parent.onImageCaptured(image)
            }
            parent.dismiss()
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}

#Preview {
    let context = PersistenceController.preview.container.viewContext
    let dataService = DataService(context: context)
    let authService = AuthenticationService(context: context)
    let ocrService = OCRService()
    
    return FineEntryView(
        fineEntryViewModel: FineEntryViewModel(
            dataService: dataService,
            ocrService: ocrService,
            authService: authService
        )
    )
} 