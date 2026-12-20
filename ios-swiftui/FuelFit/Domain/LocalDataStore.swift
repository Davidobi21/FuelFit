import CryptoKit
import Foundation
import Security

final class LocalDataStore {
    private let fileURL: URL
    private let keychainAccount = "FuelFit.LocalData.EncryptionKey"

    init(fileManager: FileManager = .default) {
        let support = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first ?? fileManager.temporaryDirectory
        fileURL = support.appendingPathComponent("FuelFitLocalData.v1.enc")
        try? fileManager.createDirectory(at: support, withIntermediateDirectories: true)
    }

    func load() -> FuelFitLocalSnapshot {
        guard let data = try? Data(contentsOf: fileURL) else {
            return seededSnapshot()
        }

        do {
            let sealedBox = try AES.GCM.SealedBox(combined: data)
            let decrypted = try AES.GCM.open(sealedBox, using: symmetricKey())
            return try JSONDecoder.fuelFit.decode(FuelFitLocalSnapshot.self, from: decrypted)
        } catch {
            return seededSnapshot()
        }
    }

    func save(_ snapshot: FuelFitLocalSnapshot) {
        do {
            let data = try JSONEncoder.fuelFit.encode(snapshot)
            let sealedBox = try AES.GCM.seal(data, using: symmetricKey())
            guard let combined = sealedBox.combined else { return }
            try combined.write(to: fileURL, options: [.atomic, .completeFileProtection])
        } catch {
            return
        }
    }

    private func seededSnapshot() -> FuelFitLocalSnapshot {
        var snapshot = FuelFitLocalSnapshot()
        let breakfast = FuelFitMeal.quick(name: "Oatmeal with banana", calories: 430, protein: 14, carbs: 68, fat: 11)
        let lunch = FuelFitMeal.quick(name: "Jollof rice and chicken", calories: 610, protein: 34, carbs: 72, fat: 18)
        snapshot.intakes = [
            IntakeRecord(id: UUID(), unit: "g", amount: 100, type: .breakfast, meal: breakfast, dateTime: Date.now.addingTimeInterval(-14400)),
            IntakeRecord(id: UUID(), unit: "g", amount: 100, type: .lunch, meal: lunch, dateTime: Date.now.addingTimeInterval(-7200)),
        ]
        snapshot.waterIntakes = [
            WaterIntakeRecord(id: UUID(), userId: "local", amountFlOz: 16, loggedAt: .now, loggedDate: Date.now.startOfDay),
            WaterIntakeRecord(id: UUID(), userId: "local", amountFlOz: 12, loggedAt: Date.now.addingTimeInterval(-3600), loggedDate: Date.now.startOfDay),
        ]
        return snapshot
    }

    private func symmetricKey() throws -> SymmetricKey {
        if let data = readKeyData() {
            return SymmetricKey(data: data)
        }
        let key = SymmetricKey(size: .bits256)
        let data = key.withUnsafeBytes { Data($0) }
        try saveKeyData(data)
        return key
    }

    private func readKeyData() -> Data? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: Bundle.main.bundleIdentifier ?? "com.davidobi.fuelfit",
            kSecAttrAccount as String: keychainAccount,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne,
        ]
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        guard status == errSecSuccess else { return nil }
        return result as? Data
    }

    private func saveKeyData(_ data: Data) throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: Bundle.main.bundleIdentifier ?? "com.davidobi.fuelfit",
            kSecAttrAccount as String: keychainAccount,
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly,
        ]
        SecItemDelete(query as CFDictionary)
        let status = SecItemAdd(query as CFDictionary, nil)
        if status != errSecSuccess {
            throw CocoaError(.fileWriteUnknown)
        }
    }
}

private extension JSONEncoder {
    static var fuelFit: JSONEncoder {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.sortedKeys]
        return encoder
    }
}

private extension JSONDecoder {
    static var fuelFit: JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }
}
