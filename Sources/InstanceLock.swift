import Foundation
import Darwin

// Keep the descriptor open for the lifetime of the app. The kernel releases
// the lock on exit, even after a crash. Never unlink a lock another copy uses.
final class InstanceLock {
    private let descriptor: Int32

    static func location(for identifier: String) throws -> URL {
        let files = FileManager.default
        let support = try files.url(for: .applicationSupportDirectory, in: .userDomainMask,
                                    appropriateFor: nil, create: true)
        let directory = support.appendingPathComponent(identifier, isDirectory: true)
        try files.createDirectory(at: directory, withIntermediateDirectories: true)
        return directory.appendingPathComponent("instance.lock")
    }

    init?(at url: URL) throws {
        let fd = open(url.path, O_CREAT | O_RDWR | O_CLOEXEC | O_NOFOLLOW | O_EXLOCK | O_NONBLOCK, 0o600)
        guard fd >= 0 else {
            let code = errno
            if code == EWOULDBLOCK { return nil }
            throw NSError(domain: NSPOSIXErrorDomain, code: Int(code))
        }
        descriptor = fd
    }

    deinit { close(descriptor) }
}

struct LaunchPeer {
    let pid: pid_t
    let ready: Bool
}

// Only the lock holder waits for unfinished peers. Other contenders exit,
// allowing the holder to distinguish them from a legacy app still starting.
func acquireForLaunch(at url: URL, peers: () -> [LaunchPeer],
                      reopen: (pid_t) -> Bool, fallback: (pid_t) -> Void,
                      refresh: () -> Void) throws -> InstanceLock? {
    var lock = try InstanceLock(at: url)
    for _ in 0..<40 {
        let others = peers()
        if let target = others.first(where: { $0.ready }) {
            let handled = reopen(target.pid)
            refresh()
            if peers().contains(where: { $0.pid == target.pid }) {
                if !handled {
                    fallback(target.pid)
                    refresh()
                    if !peers().contains(where: { $0.pid == target.pid }) { continue }
                }
                return nil
            }
            // The target quit during handoff. Recheck ownership before starting.
            continue
        }
        if lock == nil { lock = try InstanceLock(at: url) }
        if lock != nil && others.isEmpty { return lock }
        if lock == nil && !others.isEmpty { return nil }
        refresh()
    }
    // A slow legacy launch may still start handling gestures. Defer to it.
    return nil
}
