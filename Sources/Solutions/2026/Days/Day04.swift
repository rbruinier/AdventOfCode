import Foundation
import Tools

final class Day04Solver: DaySolver {
	let dayNumber: Int = 4

	private var input: Input!

	enum Color: String, CaseIterable {
		case red = "r"
		case orange = "o"
		case yellow = "y"
		case green = "g"
		case blue = "b"
		case violet = "v"
		case unknown = "?"
	}
	
	struct Input {
		let barcodes: [[Color]]
	}
		
	private func instructionsFor(barcode: [Color]) -> [Color] {
		let length = barcode.count
		
		lengthLoop: for repeatLength in 1 ... length {
			var instructions: [Color] = .init(repeating: .unknown, count: repeatLength)
			
			for index in 0 ..< length where barcode[index] != .unknown {
				let instructionIndex = index % repeatLength
				
				if instructions[instructionIndex] == .unknown || instructions[instructionIndex] == barcode[index] {
					instructions[instructionIndex] = barcode[index]
					
					continue
				}
	
				continue lengthLoop
			}
			
			return instructions
		}
		
		preconditionFailure()
	}

	func solvePart1(withInput input: Input) -> Int {
		var result = 0
		
		for barcode in input.barcodes {
			let instructions = instructionsFor(barcode: barcode)
			
			result += instructions.count
		}
		
		return result
	}

	func solvePart2(withInput input: Input) -> Int {
		let instructions = instructionsFor(barcode: input.barcodes.flatMap { $0 })
		
		return instructions.count
	}

	func parseInput(rawString: String) -> Input {
		return .init(barcodes: rawString.allLines().map { $0.compactMap { Color(rawValue: String($0)) }})
	}
}
