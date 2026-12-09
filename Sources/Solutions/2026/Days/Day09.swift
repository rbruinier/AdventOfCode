import Collections
import Foundation
import Tools


final class Day09Solver: DaySolver {
	let dayNumber: Int = 9

	private var input: Input!

	struct Directions: OptionSet {
		let rawValue: Int
		
		static let north = Directions(rawValue: 1 << 0)
		static let south = Directions(rawValue: 1 << 1)
		static let west = Directions(rawValue: 1 << 2)
		static let east = Directions(rawValue: 1 << 3)
		
		static let allCases: [Directions] = [.north, .south, .west, .east]
		
		var direction: Direction {
			switch self {
			case .north: .north
			case .south: .south
			case .west: .west
			case .east: .east
			default: preconditionFailure()
			}
		}
		
		var opposite: Directions {
			switch self {
			case .north: .south
			case .south: .north
			case .west: .east
			case .east: .west
			default: preconditionFailure()
			}
		}
	}
	
	enum Tile: String, Hashable, CustomStringConvertible {
		case obstruction = "#"
		case damaged = "."
		case vertical = "|"
		case horizontal = "-"
		case cornerTopLeft = "F"
		case cornerTopRight = "7"
		case cornerBottomLeft = "L"
		case cornerBottomRight = "J"
		
		var description: String {
			rawValue
		}
		
		var microseconds: Int? {
			switch self {
			case .obstruction: nil
			case .damaged: nil
			case .vertical: 2
			case .horizontal: 3
			case .cornerTopLeft: 5
			case .cornerTopRight: 7
			case .cornerBottomLeft: 11
			case .cornerBottomRight: 13
			}
		}
		
		var connections: Directions {
			switch self {
			case .obstruction: []
			case .damaged: [.north, .south, .west, .east]
			case .vertical: [.north, .south]
			case .horizontal: [.west, .east]
			case .cornerTopLeft: [.south, .east]
			case .cornerTopRight: [.south, .west]
			case .cornerBottomLeft: [.north, .east]
			case .cornerBottomRight: [.north, .west]
			}
		}
		
		var disconnections: Directions {
			switch self {
			case .obstruction: [.north, .south, .west, .east]
			case .damaged: []
			case .vertical: [.west, .east]
			case .horizontal: [.north, .south]
			case .cornerTopLeft: [.north, .west]
			case .cornerTopRight: [.north, .east]
			case .cornerBottomLeft: [.south, .west]
			case .cornerBottomRight: [.south, .east]
			}
		}
	}
	
	typealias Grid = Grid2D<Tile>
	
	struct Input {
		let grid: Grid
	}
	
	@inline(__always)
	private func possibleTiles(for point: Point2D, in grid: Grid) -> [Tile] {
		guard grid[point.y, point.x] == .damaged else {
			return []
		}
		
		var tiles: [Tile] = []
		
		tileLoop: for tile in [Tile.horizontal, .vertical, .cornerTopLeft, .cornerTopRight, .cornerBottomLeft, .cornerBottomRight] {
			for direction in Directions.allCases where tile.connections.contains(direction) {
//			for direction in tile.connections {
				let nextPoint = point.moved(to: direction.direction)
				
				guard let nextTile = grid[safe: nextPoint], nextTile.connections.contains(direction.opposite) else {
					continue tileLoop
				}
			}
			
			for nonConnectingDirection in Directions.allCases where tile.disconnections.contains(nonConnectingDirection) {
				let nextPoint = point.moved(to: nonConnectingDirection.direction)
				
				guard let nextTile = grid[safe: nextPoint], nextTile != .damaged else {
					continue
				}

				guard !nextTile.connections.contains(nonConnectingDirection.opposite) else {
					continue tileLoop
				}
			}
			
			tiles.append(tile)
		}
		
		return tiles
	}
	
	private func deduceNextStage(of grid: Grid) -> Grid {
		var newGrid = grid
		
		for y in 0 ..< grid.dimensions.height {
			for x in 0 ..< grid.dimensions.width {
				guard grid[y, x] == .damaged else {
					continue
				}
				
				let point = Point2D(x: x, y: y)
				
				let possibleTiles = possibleTiles(for: point, in: grid)
				
				if possibleTiles.count == 1 {
					newGrid[point] = possibleTiles[0]
				}
			}
		}
		
		return newGrid
	}
	
	private func scoreGrid(_ grid: Grid) -> Int {
		var result = 0
		
		for y in 0 ..< grid.dimensions.height {
			for x in 0 ..< grid.dimensions.width {
				guard let microseconds = grid[y, x].microseconds else {
					continue
				}
				
				let positionFactor = 1 + y + (x * 1000)
				
				result += microseconds * positionFactor
			}
		}
		
		return result
	}
	
	private func loopLength(in grid: Grid, at startPoint: Point2D) -> Int {
		var point = startPoint
		
		var direction: Direction = switch grid[point] {
		case .damaged: preconditionFailure()
		case .obstruction: preconditionFailure()
		case .horizontal: .east
		case .vertical, .cornerTopLeft, .cornerTopRight: .south
		case .cornerBottomLeft, .cornerBottomRight: .north
		}

		var length = 1

		while true {
			point.move(to: direction)
			
			if point == startPoint {
				return length
			}
			
			length += 1
			
			switch (grid[point], direction) {
			case (.horizontal, _): continue
			case (.vertical, _): continue
			case (.cornerTopLeft, .north): direction = .east
			case (.cornerTopLeft, .west): direction = .south
			case (.cornerTopRight, .north): direction = .west
			case (.cornerTopRight, .east): direction = .south
			case (.cornerBottomLeft, .south): direction = .east
			case (.cornerBottomLeft, .west): direction = .north
			case (.cornerBottomRight, .south): direction = .west
			case (.cornerBottomRight, .east): direction = .north
			default: return 0
			}
		}
	}
	
	private func findFirstDamagedPoint(in grid: Grid, startPoint: Point2D) -> Point2D? {
		for y in startPoint.y ..< grid.dimensions.height {
			for x in 0 ..< grid.dimensions.width {
				if grid[y, x] == .damaged {
					return Point2D(x: x, y: y)
				}
			}
		}
		
		return nil
	}
	
	private func solve(grid: inout Grid, startPoint: Point2D, desiredLoopLength: Int) -> Bool {
		guard let point = findFirstDamagedPoint(in: grid, startPoint: startPoint) else {
			return false
		}
		
		for newTile in possibleTiles(for: point, in: grid) {
			grid[point] = newTile

			let loopLength = loopLength(in: grid, at: point)

			if loopLength == desiredLoopLength {
				return true
			}

			if loopLength == 0 {
				if solve(grid: &grid, startPoint: point, desiredLoopLength: desiredLoopLength) {
					return true
				}
			}

			grid[point] = .damaged
		}
		
		return false
	}
	
	private var part1Grid: Grid!
	
	func solvePart1(withInput input: Input) -> Int {
		var deducedGrid = input.grid
		
		while true {
			let newDeducedGrid = deduceNextStage(of: deducedGrid)
			
			// no more deducing means we are done
			if newDeducedGrid.hashValue == deducedGrid.hashValue {
				break
			}
			
			deducedGrid = newDeducedGrid
		}
		
		part1Grid = deducedGrid
		
		return scoreGrid(deducedGrid)
	}
		
	func solvePart2(withInput input: Input) -> Int {
		var grid = part1Grid!
		
		let numberOfObstructions = grid.countOccurrences(of: .obstruction)
		let expectedPathLength = (grid.dimensions.width * grid.dimensions.height) - numberOfObstructions
		
		guard solve(grid: &grid, startPoint: .zero, desiredLoopLength: expectedPathLength) else {
			preconditionFailure()
		}
		
		return scoreGrid(grid)
	}

	func parseInput(rawString: String) -> Input {
		return .init(grid: rawString.parseGrid2D())
	}
}
