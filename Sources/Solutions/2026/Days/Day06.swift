import Foundation
import Tools

final class Day06Solver: DaySolver {
	let dayNumber: Int = 6

	private var input: Input!

	typealias Node = Int

	/// global so we can reuse it in part 2
	private var grid: [[Node]]!

	struct Connection {
		let a: Node
		let b: Node
	}
	
	struct Input {
		let connections: [Connection]
	}

	private func findWallNodeConnectedTo(node: Node, wallNodes: [Node], connectionsByNode: [Int: [Node]], placedNodes: Set<Node>) -> Node {
		for connectedNode in connectionsByNode[node]! {
			guard wallNodes.contains(connectedNode), !placedNodes.contains(connectedNode) else {
				continue
			}
			
			return connectedNode
		}
		
		preconditionFailure()
	}
	
	private func findInnerNodeConnectedTo(nodes: [Node], innerNodes: [Node], connectionsByNode: [Int: [Node]], placedNodes: Set<Node>) -> Node {
		for innerNode in innerNodes where !placedNodes.contains(innerNode) {
			if connectionsByNode[innerNode]!.filter({ nodes.contains($0) }).count == nodes.count {
				return innerNode
			}
		}
		
		preconditionFailure()
	}
		
	private func findCoordinatesOf(node: Node, in gridToScan: [[Node]]) -> Point2D {
		for y in 0 ..< gridToScan.count {
			for x in 0 ..< gridToScan.count {
				if gridToScan[y][x] == node {
					return Point2D(x: x, y: y)
				}
			}
		}
		
		preconditionFailure()
	}

	private func rotate180Degrees(gridToFlip: [[Node]]) -> [[Node]] {
		var newGrid: [[Node]] = Array(repeating: Array(repeating: -1, count: gridToFlip.count), count: gridToFlip.count)
		
		for y in 0 ..< gridToFlip.count {
			for x in 0 ..< gridToFlip.count {
				newGrid[y][x] = gridToFlip[gridToFlip.count - 1 - y][gridToFlip.count - 1 - x]
			}
		}
		
		return newGrid
	}

	func solvePart1(withInput input: Input) -> Int {
		var connectionsByNode: [Node: [Node]] = [:]
		
		for connection in input.connections {
			connectionsByNode[connection.a, default: []].append(connection.b)
			connectionsByNode[connection.b, default: []].append(connection.a)
		}
		
		// grid is square, lets calculate size of grid
		let nrOfNodes = connectionsByNode.keys.count
		
		let gridSize = Int(Float(nrOfNodes).squareRoot())
		
		// find corner nodes, wall nodes and inner nodes
		let cornerNodes: [Node] = Array(connectionsByNode.filter { $0.value.count == 2 }.keys).sorted()
		let wallNodes: [Node] = Array(connectionsByNode.filter { $0.value.count == 3 }.keys)
		let innerNodes: [Node] = Array(connectionsByNode.filter { $0.value.count == 4 }.keys)

		// grid -> coordinates = [y][x]
		grid = Array(repeating: Array(repeating: -1, count: gridSize), count: gridSize)
		
		// lets start with a corner, we use corner 3 because that allows solving part 2 with only one grid operation
		let firstCornerNode = cornerNodes[3]
		
		grid[0][0] = firstCornerNode

		// we keep track of placed nodes, so we don't have to scan the grid to check what is already placed
		var placedNodes: Set<Node> = [firstCornerNode]
		
		let gridEdge = gridSize - 1
		
		// top wall
		for y in 0 ..< gridSize {
			for x in 0 ..< gridSize where grid[y][x] == -1 {
				let placedNode: Node
				
				if y == 0, x == gridEdge { // top right corner
					placedNode = cornerNodes.first(where: { connectionsByNode[$0]!.contains(grid[y][x - 1]) && !placedNodes.contains($0) })!
				} else if y == gridEdge && (x == 0 || x == gridEdge) { // bottom left and right corner
					placedNode = cornerNodes.first(where: { connectionsByNode[$0]!.contains(grid[y - 1][x]) && !placedNodes.contains($0) })!
				} else if y == 0 || y == gridEdge { // top or bottom wall
					placedNode = findWallNodeConnectedTo(node: grid[y][x - 1], wallNodes: wallNodes, connectionsByNode: connectionsByNode, placedNodes: placedNodes)
				} else if x == 0 || x == gridEdge { // left or right wall
					placedNode = findWallNodeConnectedTo(node: grid[y - 1][x], wallNodes: wallNodes, connectionsByNode: connectionsByNode, placedNodes: placedNodes)
				} else { // or an inner piece
					placedNode = findInnerNodeConnectedTo(
						nodes: [grid[y - 1][x], grid[y][x - 1]],
						innerNodes: innerNodes,
						connectionsByNode: connectionsByNode,
						placedNodes: placedNodes
					)
				}
				
				grid[y][x] = placedNode
				placedNodes.insert(placedNode)
			}
		}
				
		return grid[gridSize / 2][gridSize / 2]
	}

	func solvePart2(withInput input: Input) -> String {
		let lights: [Point2D] = [Point2D(x: 47, y: 30), Point2D(x: 29, y: 59), Point2D(x: 56, y: 35)]
	
		let lightDeltas: [Point2D] = [
			lights[1] - lights[0],
			lights[2] - lights[1]
		]

		// the right transformation was deduced from looking at the deltas of given light coordinates. just
		// shuffling some things around came to the right transformation (rotate 180 degrees, given we use the 4 corner as
		// a first corner in part 1
		
		let flippedGrid: [[Node]] = rotate180Degrees(gridToFlip: grid)

		let p1 = findCoordinatesOf(node: 1, in: flippedGrid)
		let p2 = findCoordinatesOf(node: 2, in: flippedGrid)
		let p3 = findCoordinatesOf(node: 3, in: flippedGrid)

		guard (p2 - p1) == lightDeltas[0], (p3 - p2) == lightDeltas[1] else {
			preconditionFailure()
		}
		
		let p4 = findCoordinatesOf(node: 2026, in: flippedGrid)

		let translationVector = lights[0] - p1
		
		let translatedP4 = p4 + translationVector

		return "\(translatedP4.x),\(translatedP4.y)"
	}

	func parseInput(rawString: String) -> Input {
		var connections: [Connection] = []
		
		for line in rawString.allLines() {
			let rawComponents = line.components(separatedBy: "-")
			
			let a = Int(rawComponents[0])!
			
			let bs = rawComponents[1].parseCommaSeparatedInts()
			
			for b in bs {
				connections.append(Connection(a: a, b: b))
			}
		}
		
		return .init(connections: connections)
	}
}
