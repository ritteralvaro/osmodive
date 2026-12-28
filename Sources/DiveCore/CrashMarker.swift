import Darwin
import Foundation

/// The file that tells the next start whether this run ended the normal way. It holds the process id of the run that wrote it.
/// A start that finds the file of a run that is still alive (a second copy) is not a crash, and leaves the file to its owner.
public struct CrashMarker: Sendable {
    public enum Start: Equatable {
        /// No file: the last run quit normally, or this is the first run.
        case clean
        /// A file from a run that is gone. Nothing removed it, so that run was killed or crashed.
        case unclean
        /// A file from a run that is still alive. That run owns it; this one writes nothing.
        case otherRunning
    }

    public let url: URL
    private let pid: Int32
    private let alive: @Sendable (Int32) -> Bool

    public init(url: URL, pid: Int32 = getpid(), alive: @escaping @Sendable (Int32) -> Bool = CrashMarker.sameAppRunning) {
        self.url = url; self.pid = pid; self.alive = alive
    }

    /// Reads the old file, then writes this run's. Call once, after the folder exists.
    public func begin() -> Start {
        var result = Start.clean
        if let text = try? String(contentsOf: url, encoding: .utf8) {
            // An empty file comes from a build before process ids were written. Its owner cannot be told, so it counts as gone.
            let owner = Int32(text.trimmingCharacters(in: .whitespacesAndNewlines))
            result = owner.map { $0 != pid && alive($0) } == true ? .otherRunning : .unclean
        } else if FileManager.default.fileExists(atPath: url.path) {
            result = .unclean
        }
        if result != .otherRunning { try? "\(pid)\n".write(to: url, atomically: true, encoding: .utf8) }
        return result
    }

    /// The normal end. Removes the file only when it is this run's.
    public func end() {
        if let text = try? String(contentsOf: url, encoding: .utf8),
           let owner = Int32(text.trimmingCharacters(in: .whitespacesAndNewlines)), owner != pid { return }
        try? FileManager.default.removeItem(at: url)
    }

    /// Drops the file whoever wrote it: the owner turned sharing off, so no marker may wait.
    public func discard() { try? FileManager.default.removeItem(at: url) }

    /// True when a process with this id runs the same program as this one. A reused id for another program does not count.
    public static func sameAppRunning(_ other: Int32) -> Bool {
        guard other > 0, kill(other, 0) == 0 || errno == EPERM else { return false }
        func name(_ id: Int32) -> String? {
            var buffer = [CChar](repeating: 0, count: 4096)
            let n = proc_pidpath(id, &buffer, UInt32(buffer.count))
            return n > 0 ? URL(fileURLWithPath: String(cString: buffer)).lastPathComponent : nil
        }
        return name(other) != nil && name(other) == name(getpid())
    }
}
