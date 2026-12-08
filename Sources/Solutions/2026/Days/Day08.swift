import Foundation
import Tools

final class Day08Solver: DaySolver {
	let dayNumber: Int = 8

	private var input: Input!

	struct Input {
		let seed: String
		let start: Int
		let length: Int
	}

	/// As every new chunk is based on a previously generated chunk we can also reverse the process till we arrive at the seed.
	/// The added chunks get one character longer each time so it follows a pyramid shape: https://en.wikipedia.org/wiki/Triangular_number
	private func characterAtPosition(_ position: Int, seed: String) -> String {
		var position = position

		while position >= seed.count {
			// index inside the pyramid
			let p = position - seed.count

			// which row p falls in
			let row = Int((sqrt(1 + 8 * Double(p)) - 1) / 2)

			// where this row starts inside the pyramid
			let rowStart = row * (row + 1) / 2

			// how far into that row
			let offset = p - rowStart

			// this row copied the chunk at string indices row...2*row (seed included)
			let chunkEnd = 2 * row

			// the row is that chunk reversed, so walk back from the end
			position = chunkEnd - offset
		}

		return seed[position]
	}

	/// naive solution for part 1
	func solvePart1(withInput input: Input) -> String {
		var result = input.seed

		let finalMinimumLength = input.start + input.length

		var copyLength = 1
		while result.count < finalMinimumLength {
			let startIndex = copyLength - 1
			let endIndex = startIndex + copyLength

			let section = String(String(result[startIndex ..< endIndex]).reversed())

			result += section

			copyLength += 1
		}

		let startIndex = input.start - 1
		let endIndex = startIndex + input.length

		return String(result[startIndex ..< endIndex])
	}

	func solvePart2(withInput input: Input) -> String {
		var result = ""

		let startIndex = input.start + 100000000000000
		let endIndex = startIndex + input.length

		for position in startIndex ..< endIndex {
			result += characterAtPosition(position - 1, seed: input.seed)
		}

		return result
	}

	func parseInput(rawString: String) -> Input {
		let lines = rawString.allLines().map { String($0.components(separatedBy: ": ")[1]) }

		return .init(seed: lines[0], start: Int(lines[1])!, length: Int(lines[2])!)
	}
}
