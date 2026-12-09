import Collections
import Foundation

/// The threads of Swift's default concurrency pool only have a 512 KB stack, which deep recursion
/// overflows quickly (especially in debug builds, where stack frames are much larger). Use it with
/// `withTaskExecutorPreference(LargeStackTaskExecutor.shared) { ... }`; child tasks (task groups,
/// `async let`) inherit the preference, so they run on these threads too.
public final class LargeStackTaskExecutor: TaskExecutor, @unchecked Sendable {
	public static let shared = LargeStackTaskExecutor()

	private let condition = NSCondition()
	private var jobs: Deque<UnownedJob> = []

	/// - Parameters:
	///   - threadCount: number of worker threads; defaults to the number of active cores so task groups stay parallel.
	///   - stackSize: stack size per thread in bytes; only reserved address space, memory is committed on use.
	public init(
		threadCount: Int = ProcessInfo.processInfo.activeProcessorCount,
		stackSize: Int = 512 * 1024 * 1024
	) {
		for index in 0 ..< threadCount {
			let thread = Thread { [self] in
				runLoop()
			}

			thread.name = "LargeStackTaskExecutor-\(index)"
			thread.stackSize = stackSize
			thread.start()
		}
	}

	public func enqueue(_ job: consuming ExecutorJob) {
		let unownedJob = UnownedJob(job)

		condition.lock()
		jobs.append(unownedJob)
		condition.signal()
		condition.unlock()
	}

	private func runLoop() {
		while true {
			condition.lock()

			while jobs.isEmpty {
				condition.wait()
			}

			let job = jobs.removeFirst()

			condition.unlock()

			job.runSynchronously(on: asUnownedTaskExecutor())
		}
	}
}
