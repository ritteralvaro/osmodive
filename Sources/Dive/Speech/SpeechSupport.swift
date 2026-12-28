import DiveCore
import Foundation

struct DiveError: LocalizedError, Equatable, CodedError {
    let message: String
    /// A fixed word for usage data, picked at the throw site. Never built from the message. See `Analytics.errorCodes`.
    let code: String
    var errorDescription: String? { message }
    init(_ message: String, code: String = "dive_other") { self.message = message; self.code = code }
}

extension String {
    var trimmed: String { trimmingCharacters(in: .whitespacesAndNewlines) }
    var searchKey: String {
        folding(options: [.diacriticInsensitive, .caseInsensitive], locale: Locale(identifier: "en_US"))
            .components(separatedBy: .punctuationCharacters.union(.whitespacesAndNewlines))
            .filter { !$0.isEmpty }.joined(separator: " ")
    }
}

func sleepMS(_ milliseconds: Int) async throws {
    try await Task.sleep(nanoseconds: UInt64(max(0, milliseconds)) * 1_000_000)
}
