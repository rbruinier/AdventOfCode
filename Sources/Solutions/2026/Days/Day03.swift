import Foundation
import Tools

final class Day03Solver: DaySolver {
	let dayNumber: Int = 3

	private var input: Input!

	enum Tile: String {
		case ground = "."
		case tree = "#"
	}
	
	struct Input {
		let map: Grid2D<Tile>
	}

	func solvePart1(withInput input: Input) -> Int {
		let map = input.map
		
		var squares = 0
		
		for startRow in 0 ..< map.dimensions.height {
			for startColumn in 0 ..< map.dimensions.width {
				let p1 = Point2D(x: startColumn, y: startRow)
				
				guard map[safe: p1] == .tree else {
					continue
				}
				
				let maxSize = min(map.dimensions.width - startColumn, map.dimensions.height - startRow)
				
				for squareSize in 1 ... maxSize {
					let p2 = p1.moved(to: .east, steps: squareSize)
					let p3 = p1.moved(to: .south, steps: squareSize)
					let p4 = p2.moved(to: .south, steps: squareSize)
					
					guard map[safe: p2] == .tree, map[safe: p3] == .tree, map[safe: p4] == .tree else {
						continue
					}
					
					squares += 1
				}
			}
		}
		
		return squares
	}

	func solvePart2(withInput input: Input) -> Int {
		let map = input.map
		
		var squares = 0
		
		for startRow in 0 ..< map.dimensions.height {
			for startColumn in 0 ..< map.dimensions.width {
				let p1 = Point2D(x: startColumn, y: startRow)
				
				guard map[p1] == .tree else {
					continue
				}
				
				let maxSize = map.dimensions.width
				
				for squareSize in 1 ... maxSize {
					let p2 = p1.moved(to: .east, steps: squareSize)
					let p3 = p1.moved(to: .south, steps: squareSize)
					let p4 = p2.moved(to: .south, steps: squareSize)
					
					guard p3.y < map.dimensions.height else {
						continue
					}
					
					for rotation in 0 ..< squareSize {
						let rp2 = p2.moved(to: .south, steps: rotation).moved(to: .west, steps: rotation)
						let rp3 = p3.moved(to: .north, steps: rotation).moved(to: .west, steps: rotation)
						let rp4 = p4.moved(to: .west, steps: rotation * 2)

						guard map[safe: rp2] == .tree, map[safe: rp3] == .tree, map[safe: rp4] == .tree else {
							continue
						}
						
						squares += 1
					}
				}
			}
		}
		
		return squares
	}

	func parseInput(rawString: String) -> Input {
		return .init(map: rawString.parseGrid2D())
	}
}
