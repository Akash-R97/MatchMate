import Combine
import Foundation
import Network

@MainActor
final class NetworkMonitor: NetworkMonitoring {
    @Published private(set) var isConnected: Bool

    var connectionUpdates: AnyPublisher<Bool, Never> {
        $isConnected.eraseToAnyPublisher()
    }

    private let monitor: NWPathMonitor
    private let queue = DispatchQueue(label: "com.matchmate.network-monitor")

    init(monitor: NWPathMonitor = NWPathMonitor()) {
        self.monitor = monitor
        self.isConnected = monitor.currentPath.status == .satisfied
        self.monitor.pathUpdateHandler = { [weak self] path in
            DispatchQueue.main.async {
                self?.isConnected = path.status == .satisfied
            }
        }
        self.monitor.start(queue: queue)
    }

    deinit {
        monitor.cancel()
    }
}
