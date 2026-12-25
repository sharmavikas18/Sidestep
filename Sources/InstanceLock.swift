import Foundation
import Darwin

// Keep the descriptor open for the lifetime of the app. The kernel releases
// the lock on exit, even after a crash. Never unlink a lock another copy uses.
final class InstanceLock {
    private let descriptor: Int32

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
