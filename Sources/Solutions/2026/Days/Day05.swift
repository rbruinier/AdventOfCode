import Collections
import Foundation
import Tools

final class Day05Solver: DaySolver {
	let dayNumber: Int = 5

	private var input: Input!

	enum Button: Hashable {
		case append(digit: Int)
		case multiply(number: Int)
		case divide(number: Int)
		case replace(digitA: Int, digitB: Int)
		case toOct
		case backspace
		
		func hash(into hasher: inout Hasher) {
			switch self {
			case .append: hasher.combine(0)
			case .multiply: hasher.combine(1)
			case .divide: hasher.combine(2)
			case .replace: hasher.combine(3)
			case .toOct: hasher.combine(4)
			case .backspace: hasher.combine(5)
			}
		}
	}
	
	struct Input {
		let buttons: [Button]
	}
	
	private func performOperation(on number: Int, button: Button) -> Int {
		switch button {
		case .append(let digit):
			return (number * 10) + digit
		case .multiply(let b):
			return number * b
		case .divide(let b):
			return number / b
		case .replace(let digitA, let digitB):
			let asString = String(number)
		
			var result = ""
			
			for digitCharacter in asString {
				if String(digitCharacter) == String(digitA) {
					result += String(digitB)
				} else {
					result += String(digitCharacter)
				}
			}
			
			return Int(result)!
		case .toOct:
			return Int(String(number, radix: 8))!
		case .backspace:
			return number / 10
		}
	}
	
	private func performAllButtonCombinations(on number: Int, buttons: [Button], buttonsPressed: Int, maxButtonPresses: Int, resultLimit: Int) -> Set<Int> {
		var results: Set<Int> = []
		
		struct QueueItem {
			let number: Int
			let buttonsPressed: Int
		}
		
		var queue: Deque<QueueItem> = [QueueItem(number: number, buttonsPressed: 0)]
		
		while let item = queue.popFirst() {
			results.insert(item.number)
			
			if item.buttonsPressed >= maxButtonPresses {
				continue
			}
			
			for button in buttons {
				let result = performOperation(on: item.number, button: button)
				
				if result > resultLimit || results.contains(result) {
					continue
				}
				
				queue.append(QueueItem(number: result, buttonsPressed: item.buttonsPressed + 1))
			}
		}
		
		return results
	}

	func solvePart1(withInput input: Input) -> Int {
		let results = performAllButtonCombinations(on: 0, buttons: input.buttons, buttonsPressed: 0, maxButtonPresses: 3, resultLimit: 9999)

		return results.reduce(0, +)
	}

	func solvePart2(withInput input: Input) -> Int {
		let results = performAllButtonCombinations(on: 0, buttons: input.buttons, buttonsPressed: 0, maxButtonPresses: 100, resultLimit: 9999)

		return results.reduce(0, +)
	}
	
	func parseInput(rawString: String) -> Input {
		let rawButtons = rawString.allLines().first!.components(separatedBy: " ")
		
		var buttons: [Button] = []
		
		for rawButton in rawButtons {
			let clippedRawButton = rawButton[1 ..< rawButton.count - 1]
			
			if let digit = Int(clippedRawButton) {
				buttons.append(.append(digit: digit))
			} else if clippedRawButton.starts(with: "*") {
				buttons.append(.multiply(number: Int(clippedRawButton[1])!))
			} else if clippedRawButton.starts(with: "/") {
				buttons.append(.divide(number: Int(clippedRawButton[1])!))
			} else if clippedRawButton == "oct" {
				buttons.append(.toOct)
			} else if clippedRawButton == "bksp" {
				buttons.append(.backspace)
			} else {
				buttons.append(.replace(digitA: Int(clippedRawButton[0])!, digitB: Int(clippedRawButton[3])!))
			}
		}
		
		return .init(buttons: buttons)
	}
}
