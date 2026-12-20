import SwiftUI
import UIKit

struct PDFExportView: View {
    let profile: ProfileStore
    @State private var startDate = Calendar.current.date(byAdding: .month, value: -1, to: .now) ?? .now
    @State private var endDate = Date.now
    @State private var email = ""
    @State private var shareURL: URL?
    @State private var isGenerating = false

    var body: some View {
        Form {
            Section {
                Label("Get your PDF summary report", systemImage: "doc.richtext")
                    .font(.title3.bold())
                Text("Your report includes the profile goal, macro targets, nutrition records, and weight progress saved on this device for the selected period.")
                    .foregroundStyle(.secondary)
            }
            Section("Date range") {
                DatePicker("From", selection: $startDate, in: ...endDate, displayedComponents: .date)
                DatePicker("To", selection: $endDate, in: startDate...Date.now, displayedComponents: .date)
            }
            Section("Email") {
                TextField("Email address", text: $email)
                    .textContentType(.emailAddress)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                Text("The report is created on this device. You can then save or send it using the iOS share sheet.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            Section {
                Button { generate() } label: {
                    HStack {
                        Spacer()
                        if isGenerating {
                            ProgressView()
                        } else {
                            Label("Create PDF report", systemImage: "arrow.down.doc")
                        }
                        Spacer()
                    }
                }
                .disabled(isGenerating || email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
        .navigationTitle("Export PDF")
        .sheet(item: $shareURL) { url in
            URLShareSheet(url: url)
        }
    }

    private func generate() {
        isGenerating = true
        let reportData = profile.entries(in: startDate...endDate)
        let request = PDFReportRequest(startDate: startDate, endDate: endDate, email: email, reportData: reportData)
        Task {
            let url = PDFReportGenerator.make(request: request)
            await MainActor.run {
                if let url { shareURL = url }
                isGenerating = false
            }
        }
    }
}

private struct PDFReportRequest {
    let startDate: Date
    let endDate: Date
    let email: String
    let reportData: ProfileReportData
}

private enum PDFReportGenerator {
    static func make(request: PDFReportRequest) -> URL? {
        let renderer = UIGraphicsPDFRenderer(bounds: CGRect(x: 0, y: 0, width: 612, height: 792))
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        let data = renderer.pdfData { context in
            var y: CGFloat = 52
            context.beginPage()
            drawTitle("FuelFit Summary Report", y: &y)
            drawBody("Period: \(formatter.string(from: request.startDate)) to \(formatter.string(from: request.endDate))\nPrepared for: \(request.email)", y: &y, context: context)
            y += 18

            drawSection("Profile", y: &y, context: context)
            drawBody("\(request.reportData.profileName)\nGoal: \(request.reportData.goal)\nActivity: \(request.reportData.activityLevel)", y: &y, context: context)

            drawSection("Daily nutrition goals", y: &y, context: context)
            let goals = request.reportData.nutritionGoals
            drawBody("\(goals.calories) kcal  |  Protein \(goals.proteinGrams)g  |  Carbs \(goals.carbsGrams)g  |  Fat \(goals.fatGrams)g", y: &y, context: context)

            drawSection("Nutrition records", y: &y, context: context)
            if request.reportData.nutritionEntries.isEmpty {
                drawBody("No nutrition records were saved in this date range.", y: &y, context: context)
            } else {
                for entry in request.reportData.nutritionEntries {
                    drawBody("\(formatter.string(from: entry.date)): \(entry.calories) kcal, P \(entry.proteinGrams)g, C \(entry.carbsGrams)g, F \(entry.fatGrams)g\(entry.note.isEmpty ? "" : " - \(entry.note)")", y: &y, context: context)
                }
            }

            drawSection("Weight progress", y: &y, context: context)
            if request.reportData.weightEntries.isEmpty {
                drawBody("No weight entries were saved in this date range.", y: &y, context: context)
            } else {
                for entry in request.reportData.weightEntries {
                    drawBody("\(formatter.string(from: entry.date)): \(entry.kilograms.formatted(.number.precision(.fractionLength(1)))) kg\(entry.note.isEmpty ? "" : " - \(entry.note)")", y: &y, context: context)
                }
            }

            drawFooter(formatter: formatter)
        }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("FuelFit-Summary-\(UUID().uuidString).pdf")
        do {
            try data.write(to: url)
            return url
        } catch {
            return nil
        }
    }

    private static func drawTitle(_ text: String, y: inout CGFloat) {
        text.draw(at: CGPoint(x: 48, y: y), withAttributes: [.font: UIFont.systemFont(ofSize: 28, weight: .bold), .foregroundColor: UIColor.black])
        y += 44
    }

    private static func drawSection(_ text: String, y: inout CGFloat, context: UIGraphicsPDFRendererContext) {
        ensureSpace(40, y: &y, context: context)
        text.draw(at: CGPoint(x: 48, y: y), withAttributes: [.font: UIFont.systemFont(ofSize: 18, weight: .semibold), .foregroundColor: UIColor.black])
        y += 26
    }

    private static func drawBody(_ text: String, y: inout CGFloat, context: UIGraphicsPDFRendererContext) {
        ensureSpace(68, y: &y, context: context)
        text.draw(in: CGRect(x: 48, y: y, width: 510, height: 62), withAttributes: [.font: UIFont.systemFont(ofSize: 13), .foregroundColor: UIColor.darkGray])
        y += 58
    }

    private static func ensureSpace(_ height: CGFloat, y: inout CGFloat, context: UIGraphicsPDFRendererContext) {
        if y + height > 730 {
            context.beginPage()
            y = 52
        }
    }

    private static func drawFooter(formatter: DateFormatter) {
        "FuelFit - Generated on \(formatter.string(from: .now))".draw(at: CGPoint(x: 48, y: 744), withAttributes: [.font: UIFont.systemFont(ofSize: 11), .foregroundColor: UIColor.gray])
    }
}

private struct URLShareSheet: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: [url], applicationActivities: nil)
    }

    func updateUIViewController(_ controller: UIActivityViewController, context: Context) { }
}

extension URL: Identifiable {
    public var id: String { absoluteString }
}
