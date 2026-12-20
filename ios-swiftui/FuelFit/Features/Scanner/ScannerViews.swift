import AVFoundation
import SwiftUI
import UIKit
import Vision

enum ScanMode: String, CaseIterable, Identifiable {
    case food = "Scan Food"
    case label = "Nutrition Label"
    case barcode = "Barcode"

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .food: return "camera"
        case .label: return "text.viewfinder"
        case .barcode: return "barcode.viewfinder"
        }
    }

    var tutorial: String {
        switch self {
        case .food: return "AI food recognition will live here. For now, capture the meal to keep the scanner flow ready."
        case .label: return "Fill the scanner window with the nutrition label so text is sharp."
        case .barcode: return "Align the barcode within the frame. Lookup starts automatically."
        }
    }
}

struct FoodScanView: View {
    @Environment(AppModel.self) private var appModel
    @Environment(\.dismiss) private var dismiss
    let mealType: IntakeType
    let day: Date
    var initialMode: ScanMode = .barcode

    @StateObject private var camera = ScannerCameraModel()
    @State private var mode: ScanMode
    @State private var lookupState: FoodScanningLookupState = .idle
    @State private var foundMeal: FuelFitMeal?
    @State private var ocrText = ""
    @State private var resultWasLogged = false

    private let scanningService = FoodScanningService()

    init(mealType: IntakeType, day: Date, initialMode: ScanMode = .barcode) {
        self.mealType = mealType
        self.day = day
        self.initialMode = initialMode
        _mode = State(initialValue: initialMode)
    }

    var body: some View {
        ZStack {
            scannerSurface
            scannerOverlay
        }
        .background(.black)
        .navigationTitle("Scan Food")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Close") { dismiss() }
                    .foregroundStyle(.white)
            }
        }
        .task {
            await camera.requestAccessAndStart(mode: mode)
        }
        .onDisappear {
            camera.stop()
        }
        .onChange(of: mode) { _, newMode in
            camera.updateMode(newMode)
        }
        .onReceive(camera.$detectedBarcode.compactMap { $0 }) { barcode in
            guard case .lookingUp = lookupState else {
                Task { await lookupBarcode(barcode) }
                return
            }
        }
        .sheet(item: $foundMeal, onDismiss: {
            if resultWasLogged {
                resultWasLogged = false
                dismiss()
            }
        }) { meal in
            ScanResultSheet(meal: meal, mealType: mealType, day: day) {
                resultWasLogged = true
                foundMeal = nil
            }
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
            .presentationCornerRadius(30)
        }
    }

    @ViewBuilder private var scannerSurface: some View {
        switch camera.permission {
        case .unknown:
            ProgressView("Preparing camera...")
                .tint(.white)
                .foregroundStyle(.white)
        case .denied:
            permissionView
        case .authorized:
            CameraPreview(session: camera.session)
                .ignoresSafeArea()
        case .unavailable:
            ContentUnavailableView("Camera unavailable", systemImage: "camera.fill", description: Text("This device cannot open a capture session."))
                .foregroundStyle(.white)
        }
    }

    private var scannerOverlay: some View {
        VStack(spacing: 16) {
            Picker("Scan mode", selection: $mode) {
                ForEach(ScanMode.allCases) { scanMode in
                    Label(scanMode.rawValue, systemImage: scanMode.symbol).tag(scanMode)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 16)
            .padding(.top, 12)

            Spacer()
            scannerWindow
            statusPanel
            controls
        }
        .padding(.bottom, 20)
    }

    private var scannerWindow: some View {
        RoundedRectangle(cornerRadius: 28, style: .continuous)
            .stroke(.white.opacity(0.92), lineWidth: 3)
            .frame(width: mode == .barcode ? 290 : 315, height: mode == .barcode ? 146 : 315)
            .overlay(alignment: .topLeading) {
                Image(systemName: mode.symbol)
                    .foregroundStyle(.white)
                    .padding(14)
            }
            .shadow(color: .black.opacity(0.4), radius: 20)
    }

    private var statusPanel: some View {
        VStack(spacing: 8) {
            Text(mode.tutorial)
                .font(.subheadline.weight(.semibold))
                .multilineTextAlignment(.center)
                .foregroundStyle(.white)
            switch lookupState {
            case .idle:
                if !ocrText.isEmpty {
                    Text("Detected label text: \(ocrText)")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.8))
                        .lineLimit(2)
                }
            case .lookingUp(let barcode):
                HStack {
                    ProgressView().tint(.white)
                    Text("Looking up barcode \(barcode)...")
                }
                .font(.footnote)
                .foregroundStyle(.white)
            case .found(let meal):
                Text("Found \(meal.name ?? "food").")
                    .font(.footnote.bold())
                    .foregroundStyle(.white)
            case .notFound(let barcode):
                Text("Barcode \(barcode) was not found. Try again or add manually.")
                    .font(.footnote)
                    .foregroundStyle(.white)
            case .failed(let message):
                Text(message)
                    .font(.footnote)
                    .foregroundStyle(.white)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .background(.black.opacity(0.50), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .padding(.horizontal, 16)
    }

    private var controls: some View {
        HStack(spacing: 14) {
            scannerButton(camera.isTorchOn ? "Torch Off" : "Torch", symbol: camera.isTorchOn ? "flashlight.off.fill" : "flashlight.on.fill") {
                camera.toggleTorch()
            }
            scannerButton("Switch", symbol: "arrow.triangle.2.circlepath.camera") {
                camera.switchCamera()
            }
            if mode == .barcode {
                scannerButton("Retry", symbol: "arrow.clockwise") {
                    lookupState = .idle
                    camera.detectedBarcode = nil
                }
            } else {
                scannerButton("Capture", symbol: "camera.circle.fill", prominent: true) {
                    camera.capturePhoto { image in
                        Task { await recognizeText(from: image) }
                    }
                }
            }
        }
        .padding(.horizontal, 16)
    }

    private func scannerButton(_ title: String, symbol: String, prominent: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: symbol)
                .font(.caption.weight(.semibold))
                .frame(maxWidth: .infinity, minHeight: 50)
        }
        .buttonStyle(.borderedProminent)
        .tint(prominent ? .white : .white.opacity(0.22))
        .foregroundStyle(prominent ? .black : .white)
        .clipShape(Capsule())
    }

    private var permissionView: some View {
        ContentUnavailableView {
            Label("Camera permission needed", systemImage: "camera")
        } description: {
            Text("Allow camera access in Settings to scan food, labels, and barcodes.")
        } actions: {
            Button("Open Settings") {
                guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
                UIApplication.shared.open(url)
            }
        }
        .foregroundStyle(.white)
    }

    private func lookupBarcode(_ barcode: String) async {
        lookupState = .lookingUp(barcode)
        if let meal = await scanningService.lookupFoodByBarcode(barcode) {
            lookupState = .found(meal)
            foundMeal = meal
            FuelFitHaptics.success()
        } else {
            lookupState = .notFound(barcode)
            FuelFitHaptics.error()
        }
    }

    private func recognizeText(from image: UIImage?) async {
        guard let cgImage = image?.cgImage else {
            lookupState = .failed("Capture failed. Please try again.")
            return
        }
        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = true
        let handler = VNImageRequestHandler(cgImage: cgImage)
        do {
            try handler.perform([request])
            let lines = request.results?
                .compactMap { $0.topCandidates(1).first?.string } ?? []
            let text = lines.prefix(6).joined(separator: " · ")
            ocrText = text
            if let meal = nutritionLabelMeal(from: lines) {
                lookupState = .found(meal)
                foundMeal = meal
                FuelFitHaptics.success()
            } else {
                lookupState = .failed(
                    text.isEmpty
                        ? "No nutrition text detected. Try a closer, brighter capture."
                        : "The label was captured, but calories and macros could not be read clearly. Try again with the full label inside the frame."
                )
            }
        } catch {
            lookupState = .failed("Nutrition label scan failed. Try again.")
        }
    }

    private func nutritionLabelMeal(from lines: [String]) -> FuelFitMeal? {
        guard let calories = nutritionValue(in: lines, labels: ["calories", "energy"]) else {
            return nil
        }
        let protein = nutritionValue(in: lines, labels: ["protein"]) ?? 0
        let carbs = nutritionValue(in: lines, labels: ["total carbohydrate", "carbohydrate", "carbs"]) ?? 0
        let fat = nutritionValue(in: lines, labels: ["total fat", "fat"]) ?? 0

        return FuelFitMeal(
            id: UUID(),
            code: nil,
            name: "Scanned nutrition label",
            mealQuantity: "1",
            mealUnit: "serving",
            servingQuantity: 1,
            servingUnit: "serving",
            servingSize: "1 serving",
            source: .custom,
            nutriments: MealNutriments(
                energyKcal100: calories * 100,
                carbohydrates100: carbs * 100,
                fat100: fat * 100,
                proteins100: protein * 100
            )
        )
    }

    private func nutritionValue(in lines: [String], labels: [String]) -> Double? {
        for label in labels {
            for line in lines {
                guard line.lowercased().contains(label) else { continue }
                guard let range = line.range(of: #"\d+(?:\.\d+)?"#, options: .regularExpression) else {
                    continue
                }
                if let value = Double(String(line[range])) {
                    return value
                }
            }
        }
        return nil
    }
}

private struct ScanResultSheet: View {
    @Environment(AppModel.self) private var appModel
    @Environment(\.dismiss) private var dismiss

    let meal: FuelFitMeal
    let mealType: IntakeType
    let day: Date
    let onLogged: () -> Void

    @State private var amount: Double

    init(meal: FuelFitMeal, mealType: IntakeType, day: Date, onLogged: @escaping () -> Void) {
        self.meal = meal
        self.mealType = mealType
        self.day = day
        self.onLogged = onLogged
        _amount = State(initialValue: meal.servingQuantity ?? 100)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    resultImage

                    VStack(spacing: 5) {
                        Text(meal.name ?? "Scanned food")
                            .font(.title2.weight(.bold))
                            .multilineTextAlignment(.center)
                        Text("\(Int(calories.rounded())) calories")
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(FuelFitTheme.accent)
                    }

                    HStack(spacing: 10) {
                        resultMacro("Protein", value: meal.nutriments.proteinsPerUnit * amount)
                        resultMacro("Carbs", value: meal.nutriments.carbohydratesPerUnit * amount)
                        resultMacro("Fat", value: meal.nutriments.fatPerUnit * amount)
                    }

                    HStack(spacing: 14) {
                        Button {
                            amount = max(meal.servingUnit == "serving" ? 1 : 25, amount - servingStep)
                        } label: {
                            Image(systemName: "minus")
                                .frame(width: 44, height: 44)
                        }
                        .buttonStyle(.bordered)

                        Text("\(amount.formatted(.number.precision(.fractionLength(amount.rounded() == amount ? 0 : 1)))) \(unit)")
                            .font(.headline)
                            .frame(maxWidth: .infinity)

                        Button {
                            amount += servingStep
                        } label: {
                            Image(systemName: "plus")
                                .frame(width: 44, height: 44)
                        }
                        .buttonStyle(.bordered)
                    }

                    Button {
                        appModel.logMeal(meal, type: mealType, amount: amount, unit: unit, date: day)
                        FuelFitHaptics.success()
                        onLogged()
                        dismiss()
                    } label: {
                        Text("Log to \(mealType.displayTitle)")
                            .font(.headline)
                            .frame(maxWidth: .infinity, minHeight: 56)
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.black)
                    .background(FuelFitTheme.accent, in: Capsule())
                }
                .padding(18)
            }
            .scrollIndicators(.hidden)
            .background(FuelFitTheme.flutterCanvas)
            .navigationTitle("Scan result")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }

    @ViewBuilder private var resultImage: some View {
        if let urlString = meal.thumbnailImageUrl ?? meal.mainImageUrl,
           let url = URL(string: urlString) {
            AsyncImage(url: url) { image in
                image.resizable().scaledToFill()
            } placeholder: {
                ProgressView()
            }
            .frame(width: 116, height: 116)
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        } else {
            Image(systemName: "barcode.viewfinder")
                .font(.system(size: 42, weight: .medium))
                .foregroundStyle(FuelFitTheme.accent)
                .frame(width: 106, height: 106)
                .background(FuelFitTheme.accent.opacity(0.12), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
    }

    private func resultMacro(_ title: String, value: Double) -> some View {
        VStack(spacing: 4) {
            Text("\(Int(value.rounded()))g")
                .font(.headline.monospacedDigit())
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, minHeight: 68)
        .background(FuelFitTheme.surface, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var calories: Double {
        meal.nutriments.energyPerUnit * amount
    }

    private var unit: String {
        meal.servingUnit ?? meal.mealUnit ?? "g"
    }

    private var servingStep: Double {
        unit == "serving" ? 1 : 25
    }
}

enum CameraPermissionState {
    case unknown
    case authorized
    case denied
    case unavailable
}

@MainActor
final class ScannerCameraModel: NSObject, ObservableObject, AVCaptureMetadataOutputObjectsDelegate, AVCapturePhotoCaptureDelegate {
    @Published var permission: CameraPermissionState = .unknown
    @Published var detectedBarcode: String?
    @Published var isTorchOn = false

    let session = AVCaptureSession()
    private let metadataOutput = AVCaptureMetadataOutput()
    private let photoOutput = AVCapturePhotoOutput()
    private let queue = DispatchQueue(label: "FuelFit.ScannerCamera")
    private var currentInput: AVCaptureDeviceInput?
    private var completion: ((UIImage?) -> Void)?
    private var position: AVCaptureDevice.Position = .back
    private var activeMode: ScanMode = .barcode

    func requestAccessAndStart(mode: ScanMode) async {
        activeMode = mode
        guard AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: position) != nil else {
            permission = .unavailable
            return
        }
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            permission = .authorized
            configure(position: position, mode: mode)
        case .notDetermined:
            let granted = await AVCaptureDevice.requestAccess(for: .video)
            permission = granted ? .authorized : .denied
            if granted { configure(position: position, mode: mode) }
        case .denied, .restricted:
            permission = .denied
        @unknown default:
            permission = .unavailable
        }
    }

    func updateMode(_ mode: ScanMode) {
        activeMode = mode
        guard permission == .authorized else { return }
        configure(position: position, mode: mode)
    }

    func stop() {
        queue.async { [session] in
            if session.isRunning { session.stopRunning() }
        }
    }

    func toggleTorch() {
        guard let device = currentInput?.device, device.hasTorch else { return }
        do {
            try device.lockForConfiguration()
            device.torchMode = device.torchMode == .on ? .off : .on
            let torchOn = device.torchMode == .on
            device.unlockForConfiguration()
            DispatchQueue.main.async { self.isTorchOn = torchOn }
        } catch { }
    }

    func switchCamera() {
        position = position == .back ? .front : .back
        configure(position: position, mode: activeMode)
    }

    func capturePhoto(completion: @escaping (UIImage?) -> Void) {
        guard permission == .authorized, session.isRunning, photoOutput.connection(with: .video) != nil else {
            completion(nil)
            return
        }
        self.completion = completion
        let settings = AVCapturePhotoSettings()
        photoOutput.capturePhoto(with: settings, delegate: self)
    }

    nonisolated func metadataOutput(_ output: AVCaptureMetadataOutput, didOutput metadataObjects: [AVMetadataObject], from connection: AVCaptureConnection) {
        let barcode = metadataObjects
            .compactMap { $0 as? AVMetadataMachineReadableCodeObject }
            .first(where: { $0.stringValue?.isEmpty == false })?
            .stringValue
        DispatchQueue.main.async {
            guard self.detectedBarcode == nil else { return }
            guard let barcode else { return }
            self.detectedBarcode = barcode
        }
    }

    nonisolated func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        let image = (error == nil) ? photo.fileDataRepresentation().flatMap(UIImage.init(data:)) : nil
        Task {
            await MainActor.run {
                self.completion?(image)
            }
        }
    }

    private func configure(position: AVCaptureDevice.Position, mode: ScanMode) {
        queue.async {
            self.session.beginConfiguration()
            self.session.sessionPreset = .photo
            self.session.inputs.forEach { self.session.removeInput($0) }
            self.session.outputs.forEach { self.session.removeOutput($0) }

            guard
                let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: position),
                let input = try? AVCaptureDeviceInput(device: device),
                self.session.canAddInput(input)
            else {
                DispatchQueue.main.async { self.permission = .unavailable }
                self.session.commitConfiguration()
                return
            }

            self.session.addInput(input)
            self.currentInput = input

            if self.session.canAddOutput(self.photoOutput) {
                self.session.addOutput(self.photoOutput)
            }

            if self.session.canAddOutput(self.metadataOutput) {
                self.session.addOutput(self.metadataOutput)
                self.metadataOutput.setMetadataObjectsDelegate(self, queue: DispatchQueue.main)
                let desiredTypes: [AVMetadataObject.ObjectType] = [.ean8, .ean13, .upce, .code128, .qr]
                let supportedTypes = desiredTypes.filter(self.metadataOutput.availableMetadataObjectTypes.contains)
                if !supportedTypes.isEmpty {
                    self.metadataOutput.metadataObjectTypes = supportedTypes
                }
            }

            self.session.commitConfiguration()
            if !self.session.isRunning { self.session.startRunning() }
        }
    }
}

struct CameraPreview: UIViewRepresentable {
    let session: AVCaptureSession

    func makeUIView(context: Context) -> PreviewView {
        let view = PreviewView()
        view.videoPreviewLayer.session = session
        view.videoPreviewLayer.videoGravity = .resizeAspectFill
        return view
    }

    func updateUIView(_ uiView: PreviewView, context: Context) {
        uiView.videoPreviewLayer.session = session
    }
}

final class PreviewView: UIView {
    override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
    var videoPreviewLayer: AVCaptureVideoPreviewLayer { layer as! AVCaptureVideoPreviewLayer }
}
