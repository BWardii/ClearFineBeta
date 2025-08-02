//
//  OCRService.swift
//  clearFine
//
//  Created by m1 on 24/06/2025.
//

import Foundation
import Vision
import UIKit
import Combine

struct OCRResult {
    var referenceNumber: String?
    var issueDate: Date?
    var dueDate: Date?
    var location: String?
    var amount: Double?
    var discountAmount: Double?
    var issuingAuthority: String?
    var vehicleRegistration: String?
    var offenseType: String?
    var offenseDescription: String?
    var confidence: Float
}

class OCRService: ObservableObject {
    @Published var isProcessing = false
    @Published var ocrResult: OCRResult?
    @Published var ocrError: String?
    
    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter
    }()
    
    func processImage(_ image: UIImage, completion: @escaping (OCRResult?) -> Void) {
        guard let cgImage = image.cgImage else {
            DispatchQueue.main.async {
                self.ocrError = "Failed to process image"
                completion(nil)
            }
            return
        }
        
        isProcessing = true
        ocrError = nil
        
        let requestHandler = VNImageRequestHandler(cgImage: cgImage, options: [:])
        let request = VNRecognizeTextRequest { [weak self] request, error in
            self?.handleTextRecognition(request: request, error: error, completion: completion)
        }
        
        // Configure for better accuracy with fine documents
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = true
        
        do {
            try requestHandler.perform([request])
        } catch {
            DispatchQueue.main.async {
                self.isProcessing = false
                self.ocrError = "Failed to perform text recognition"
                completion(nil)
            }
        }
    }
    
    private func handleTextRecognition(request: VNRequest, error: Error?, completion: @escaping (OCRResult?) -> Void) {
        DispatchQueue.main.async {
            self.isProcessing = false
            
            guard let observations = request.results as? [VNRecognizedTextObservation] else {
                self.ocrError = "No text found in image"
                completion(nil)
                return
            }
            
            let recognizedStrings = observations.compactMap { observation in
                return observation.topCandidates(1).first?.string
            }
            
            if recognizedStrings.isEmpty {
                self.ocrError = "No text could be recognized"
                completion(nil)
                return
            }
            
            let result = self.extractFineInformation(from: recognizedStrings)
            self.ocrResult = result
            completion(result)
        }
    }
    
    private func extractFineInformation(from textLines: [String]) -> OCRResult {
        var result = OCRResult(confidence: 0.0)
        var totalConfidence: Float = 0.0
        var matchCount = 0
        
        let allText = textLines.joined(separator: " ")
        
        // Extract reference number (common patterns: PF123456, PN123456, REF123456, etc.)
        if let refNumber = extractReferenceNumber(from: allText) {
            result.referenceNumber = refNumber
            totalConfidence += 0.9
            matchCount += 1
        }
        
        // Extract dates
        let dates = extractDates(from: textLines)
        if dates.count >= 1 {
            result.issueDate = dates[0]
            totalConfidence += 0.8
            matchCount += 1
        }
        if dates.count >= 2 {
            result.dueDate = dates[1]
            totalConfidence += 0.8
            matchCount += 1
        }
        
        // Extract amounts (look for currency symbols and numbers)
        let amounts = extractAmounts(from: allText)
        if amounts.count >= 1 {
            result.amount = amounts[0]
            totalConfidence += 0.9
            matchCount += 1
        }
        if amounts.count >= 2 {
            result.discountAmount = amounts[1]
            totalConfidence += 0.7
            matchCount += 1
        }
        
        // Extract location
        if let location = extractLocation(from: textLines) {
            result.location = location
            totalConfidence += 0.6
            matchCount += 1
        }
        
        // Extract vehicle registration
        if let registration = extractVehicleRegistration(from: allText) {
            result.vehicleRegistration = registration
            totalConfidence += 0.8
            matchCount += 1
        }
        
        // Extract issuing authority
        if let authority = extractIssuingAuthority(from: textLines) {
            result.issuingAuthority = authority
            totalConfidence += 0.7
            matchCount += 1
        }
        
        // Extract offense information
        if let offense = extractOffenseInformation(from: textLines) {
            result.offenseType = offense.type
            result.offenseDescription = offense.description
            totalConfidence += 0.6
            matchCount += 1
        }
        
        // Calculate overall confidence
        result.confidence = matchCount > 0 ? totalConfidence / Float(matchCount) : 0.0
        
        return result
    }
    
    private func extractReferenceNumber(from text: String) -> String? {
        let patterns = [
            #"(?:REF|REFERENCE|FINE|TICKET|PN|PF)[\s#:]*([A-Z0-9]{6,12})"#,
            #"\b([A-Z]{2}\d{6,10})\b"#,
            #"\b(PF\d{6,10})\b"#,
            #"\b(PN\d{6,10})\b"#
        ]
        
        for pattern in patterns {
            if let match = text.range(of: pattern, options: .regularExpression) {
                let matchedText = String(text[match])
                // Extract just the alphanumeric part
                let alphanumeric = matchedText.replacingOccurrences(of: #"[^A-Z0-9]"#, with: "", options: .regularExpression)
                if alphanumeric.count >= 6 {
                    return alphanumeric
                }
            }
        }
        return nil
    }
    
    private func extractDates(from textLines: [String]) -> [Date] {
        var dates: [Date] = []
        let datePatterns = [
            DateFormatter.dateFormat(fromTemplate: "ddMMyyyy", options: 0, locale: Locale.current),
            "dd/MM/yyyy",
            "MM/dd/yyyy",
            "dd-MM-yyyy",
            "yyyy-MM-dd"
        ]
        
        for line in textLines {
            for pattern in datePatterns {
                let formatter = DateFormatter()
                formatter.dateFormat = pattern
                
                let words = line.components(separatedBy: .whitespaces)
                for word in words {
                    if let date = formatter.date(from: word) {
                        dates.append(date)
                    }
                }
            }
        }
        
        return Array(Set(dates)).sorted()
    }
    
    private func extractAmounts(from text: String) -> [Double] {
        var amounts: [Double] = []
        
        // Look for currency patterns (UK focused)
        let patterns = [
            #"£(\d+\.?\d*)"#,
            #"(\d+\.\d{2})"#,
            #"GBP\s*(\d+\.?\d*)"#
        ]
        
        for pattern in patterns {
            let regex = try? NSRegularExpression(pattern: pattern)
            let range = NSRange(text.startIndex..<text.endIndex, in: text)
            
            regex?.enumerateMatches(in: text, range: range) { match, _, _ in
                if let match = match,
                   let range = Range(match.range(at: 1), in: text) {
                    let amountString = String(text[range])
                    if let amount = Double(amountString), amount > 0 {
                        amounts.append(amount)
                    }
                }
            }
        }
        
        return Array(Set(amounts)).sorted(by: >)
    }
    
    private func extractLocation(from textLines: [String]) -> String? {
        let locationKeywords = ["street", "road", "avenue", "lane", "place", "drive", "way", "court"]
        
        for line in textLines {
            let lowercaseLine = line.lowercased()
            if locationKeywords.contains(where: lowercaseLine.contains) {
                return line.trimmingCharacters(in: .whitespacesAndNewlines)
            }
        }
        return nil
    }
    
    private func extractVehicleRegistration(from text: String) -> String? {
        // Common registration patterns (adapt for different countries)
        let patterns = [
            #"\b([A-Z]{1,3}\d{1,4}[A-Z]{0,3})\b"#,
            #"\b(\d{3}[A-Z]{3})\b"#,
            #"\b([A-Z]{3}\d{3})\b"#
        ]
        
        for pattern in patterns {
            if let match = text.range(of: pattern, options: .regularExpression) {
                let registration = String(text[match])
                if registration.count >= 3 && registration.count <= 8 {
                    return registration
                }
            }
        }
        return nil
    }
    
    private func extractIssuingAuthority(from textLines: [String]) -> String? {
        let authorityKeywords = ["council", "authority", "department", "police", "parking", "enforcement"]
        
        for line in textLines {
            let lowercaseLine = line.lowercased()
            if authorityKeywords.contains(where: lowercaseLine.contains) {
                return line.trimmingCharacters(in: .whitespacesAndNewlines)
            }
        }
        return nil
    }
    
    private func extractOffenseInformation(from textLines: [String]) -> (type: String, description: String)? {
        let offenseKeywords = ["violation", "offense", "infringement", "breach", "parking", "speeding", "disabled", "expired"]
        
        for line in textLines {
            let lowercaseLine = line.lowercased()
            if offenseKeywords.contains(where: lowercaseLine.contains) {
                let type = offenseKeywords.first { lowercaseLine.contains($0) }?.capitalized ?? "Parking Violation"
                return (type: type, description: line.trimmingCharacters(in: .whitespacesAndNewlines))
            }
        }
        return nil
    }
} 