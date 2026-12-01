import Foundation
import Tools

final class Day01Solver: DaySolver {
	let dayNumber: Int = 1

	private var input: Input!

	struct Input {
		let ids: [Int]
	}

	func solvePart1(withInput input: Input) -> Int {
		var idCounts: [Int: Int] = [:]

		for id in input.ids {
			idCounts[id, default: 0] += 1
		}

		return idCounts.sorted(by: { $0.value > $1.value }).prefix(3).map(\.key).reduce(1, *)
	}

	func solvePart2(withInput input: Input) -> Int {
		var idCounts: [Int: Int] = [:]

		for id in input.ids {
			idCounts[id, default: 0] += 1
		}

		return idCounts.sorted(by: { $0.value < $1.value }).prefix(3).map(\.key).reduce(1, *)
	}

	func parseInput(rawString: String) -> Input {
		return .init(ids: rawString.allLines().compactMap(Int.init))
	}
}
