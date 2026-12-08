import Foundation
import Tools

/// Part 1 was straightforward. Part 2 I first tried to solve by rendering the positions of the resolved nodes to the console (scaled down) looking for an X shape.
///
/// Well that didn't work :)
///
/// Tried a ton of different reverse logic to find connecting paths starting at X but didn't manage. Looking around at what other people were doing it seemed the most
/// common  approach was plugging the equations into z3 which I did too, using python. Once the answer was correct I've asked claude to make use of a previously
/// added linear equation solver to solve it in code. I really dislike these kind of puzzles and solutions but every recent AoC year seems to have one of these.
final class Day07Solver: DaySolver {
	let dayNumber: Int = 7

	private var input: Input!

	enum Instruction {
		case at(point: Point2D)
		case delta(delta: Point2D, from: String)
		case between(a: String, b: String)
	}
	
	typealias NodeId = String
	
	struct Node {
		let id: NodeId
		let instruction: Instruction
	}
	
	struct Input {
		let nodes: [Node]
	}
	
	func solveNode(node: Node, nodesById: [NodeId: Node], solvedNodes: inout [NodeId: Point2D]) -> Point2D {
		if let solvedPoint = solvedNodes[node.id] {
			return solvedPoint
		}
		
		switch node.instruction {
		case .at:
			preconditionFailure() // should have been stored in solvedNodes already
			
		case .delta(let delta, let from):
			let fromPoint = solveNode(node: nodesById[from]!, nodesById: nodesById, solvedNodes: &solvedNodes)
			
			let point = fromPoint + delta
			
			solvedNodes[node.id] = point
			
			return point
			
		case .between(let a, let b):
			let pointA = solveNode(node: nodesById[a]!, nodesById: nodesById, solvedNodes: &solvedNodes)
			let pointB = solveNode(node: nodesById[b]!, nodesById: nodesById, solvedNodes: &solvedNodes)
			
			let point = Point2D(x: (pointA.x + pointB.x) / 2, y: (pointA.y + pointB.y) / 2)
			
			solvedNodes[node.id] = point
			
			return point
		}
	}

	func solvePart1(withInput input: Input) -> String {
		let nodes = input.nodes

		var solvedNodes: [NodeId: Point2D] = [:]
		var nodesById: [NodeId: Node] = [:]
		
		for node in nodes {
			nodesById[node.id] = node
			
			if case .at(let point) = node.instruction {
				solvedNodes[node.id] = point
			}
		}
		
		let result = solveNode(node: nodesById["SHOVEL"]!, nodesById: nodesById, solvedNodes: &solvedNodes)
		
		return "\(result.x),\(result.y)"
	}

	func solvePart2(withInput input: Input) -> String {
		let nodes = input.nodes

		// Every id gets a variable, also the ones that are only referenced (and thus unknown)
		var indexById: [NodeId: Int] = [:]

		func index(of id: NodeId) -> Int {
			if let index = indexById[id] {
				return index
			}

			indexById[id] = indexById.count

			return indexById.count - 1
		}

		var rows: [(coefficients: [(index: Int, value: Int)], target: Point2D)] = []

		for node in nodes {
			let nodeIndex = index(of: node.id)
			
			switch node.instruction {
			case .at(let point): // node = point
				rows.append(([(nodeIndex, 1)], point))
			case .delta(let delta, let from): // node - from = delta
				rows.append(([(nodeIndex, 1), (index(of: from), -1)], delta))
			case .between(let a, let b): // 2 * node - a - b = 0
				rows.append(([(nodeIndex, 2), (index(of: a), -1), (index(of: b), -1)], .zero))
			}
		}

		func solveAxis(_ component: (Point2D) -> Int) -> [Int?]? {
			var matrix = [[Int]](repeating: [Int](repeating: 0, count: indexById.count), count: rows.count)

			for (rowIndex, row) in rows.enumerated() {
				for coefficient in row.coefficients {
					matrix[rowIndex][coefficient.index] += coefficient.value
				}
			}

			return ILPSolver.solveDeterminedVariables(matrix: matrix, targets: rows.map { component($0.target) })
		}

		let index = index(of: "X")

		guard let x = solveAxis(\.x)?[index], let y = solveAxis(\.y)?[index] else {
			preconditionFailure()
		}

		return "\(x),\(y)"
	}

	func parseInput(rawString: String) -> Input {
		return .init(nodes: rawString.allLines().map {
			let rawIdAndInstruction = $0.components(separatedBy: " is ")
			let rawInstruction = rawIdAndInstruction[1]
			
			let instruction: Instruction
			
			if rawInstruction.hasPrefix("at") {
				instruction = .at(point: Point2D(commaSeparatedString: String(rawInstruction.suffix(rawInstruction.count - 3))))
			} else if rawInstruction.hasPrefix("between") {
				let rawAToB = rawInstruction.suffix(rawInstruction.count - 8).components(separatedBy: " and ")
				
				instruction = .between(a: rawAToB[0], b: rawAToB[1])
			} else {
				let rawBetween = rawInstruction.components(separatedBy: " from ")
				
				instruction = .delta(
					delta: Point2D(commaSeparatedString: rawBetween[0]),
					from: rawBetween[1]
				)
			}
			
			return Node(id: rawIdAndInstruction[0], instruction: instruction)
		})
	}
}
