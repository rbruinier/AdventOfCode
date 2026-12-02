import Foundation
import Tools

final class Day02Solver: DaySolver {
	let dayNumber: Int = 2

	private var input: Input!
	
	enum Color: String, CaseIterable {
		case red = "r"
		case orange = "o"
		case yellow = "y"
		case green = "g"
		case blue = "b"
		case violet = "v"
		
		var position: Int {
			Self.allCases.firstIndex(of: self)!
		}
		
		func distanceTo(_ b: Color) -> Int {
			let distance = b.position - self.position
			
			if distance == 0 {
				return Self.allCases.count
			} else {
				return mod(Self.allCases.count + distance, Self.allCases.count)
			}
		}
	}

	struct Input {
		let program: [Color]
	}

	func solvePart1(withInput input: Input) -> Int {
		var currentColor = Color.red
		
		var steps = 0
		
		for instruction in input.program {
			let distance = currentColor.distanceTo(instruction)
	
			steps += distance
			
			currentColor = instruction
		}
		
		return steps
	}

	func solvePart2(withInput input: Input) -> Int {
		var colorsCount: [Color: Int] = [:]
		
		// count occurences of each color
		for instruction in input.program {
			colorsCount[instruction, default: 0] += 1
		}
		
		var currentColor = Color.red
		
		var steps = 0
		
		while colorsCount.isNotEmpty {
			steps += colorsCount[currentColor, default: 0] * 6
			
			colorsCount.removeValue(forKey: currentColor)

			// find furthest next color
			guard let nextColor = colorsCount.sorted(by: { currentColor.distanceTo($0.key) > currentColor.distanceTo($1.key) }).first?.key else {
				break
			}
			
			steps += currentColor.distanceTo(nextColor)
			
			currentColor = nextColor
			
			colorsCount[currentColor] = max(0, colorsCount[currentColor]! - 1)
		}
	
		return steps
	}

	func parseInput(rawString: String) -> Input {
		return .init(program: rawString.allLines().first!.compactMap { Color(rawValue: String($0)) })
	}
}
