import Collections
import Foundation
import Tools

final class Day10Solver: DaySolver {
	let dayNumber: Int = 10

	private var input: Input!
	
	enum Tile: String {
		case empty = "."
		case crystal = "#"
		case robot = "@"
		case shelter = "S"
	}

	typealias Grid = Grid2D<Tile>
	
	struct Input {
		let regions: [Grid]
	}
	
	struct Robot {
		var position: Point2D
	}
	
	/// Precalc a bunch of things for each robot so we no longer have to mess around with the grid directly.
	private struct RobotData {
		let startPoint: Point2D
		let shelterPoint: Point2D
		let distanceToShelterFromEachPoint: [Point2D: Int] // the distance from each reachable point to shelter (shortest path)
		let possibleNextPointsForEachPoint: [Point2D: [Point2D]] // mapped next points for the 4 directions from each point (Direction.allStraight)
	}

	/// Cached static robot data calculated in part 1 and reused in part 2
	private var robotDatasPerRegion: [[RobotData]] = []

	/// We collect the static robot data for a region in part 1. This data will also be used in part 2
	private func prepareRobotDatas(with regions: [Grid]) {
		for grid in regions {
			let robots = collectRobots(in: grid)

			var robotDatas: [RobotData] = []
			
			for robot in robots {
				let (reachablePointsByPoint, shelterPoint) = reachablePointsAndStepsForRobot(robot, in: grid)
				
				robotDatas.append(RobotData(
					startPoint: robot.position,
					shelterPoint: shelterPoint,
					distanceToShelterFromEachPoint: allDistancesFrom(shelterPoint: shelterPoint, reachablePointsByPoint: reachablePointsByPoint),
					possibleNextPointsForEachPoint: reachablePointsByPoint
				))
			}
			
			robotDatasPerRegion.append(robotDatas)
		}
	}
	
	/// Find all robots in the grid
	private func collectRobots(in grid: Grid) -> [Robot] {
		var robots: [Robot] = []
		
		for y in 0 ..< grid.dimensions.height {
			for x in 0 ..< grid.dimensions.width {
				if grid[y, x] == .robot {
					robots.append(Robot(position: Point2D(x: x, y: y)))
				}
			}
		}
		
		return robots
	}

	/// Find all unique points that a robot can reach
	private func reachablePointsAndStepsForRobot(_ robot: Robot, in grid: Grid) -> (
		reachablePointsByPoint: [Point2D: [Point2D]],
		shelterPoint: Point2D
	) {
		var allPossiblePositions: Set<Point2D> = [robot.position]
		var reachablePointsByPoint: [Point2D: [Point2D]] = [:]
		var shelterPoint: Point2D?
		
		var queue: Deque<Point2D> = [robot.position]
		
		// flood fill to collect all reachable points for the robot
		while let point = queue.popFirst() {
			var reachablePoints: [Point2D] = Array(repeating: point, count: 4)
			
			for (index, direction) in Direction.allStraight.enumerated() {
				let nextPoint = point.moved(to: direction)
												
				switch grid[nextPoint] {
				case .shelter:
					shelterPoint = nextPoint
					fallthrough
				case .empty, .robot:
					reachablePoints[index] = nextPoint
					
					guard allPossiblePositions.contains(nextPoint) == false else {
						continue
					}
					
					allPossiblePositions.insert(nextPoint)
					queue.append(nextPoint)
				case .crystal:
					continue
				}
			}
			
			reachablePointsByPoint[point] = reachablePoints
		}
		
		return (reachablePointsByPoint: reachablePointsByPoint, shelterPoint: shelterPoint!)
	}
	
	/// Calculate the shortest distance from each point to the shelter
	private func allDistancesFrom(shelterPoint: Point2D, reachablePointsByPoint: [Point2D: [Point2D]]) -> [Point2D: Int] {
		var distances: [Point2D: Int] = [shelterPoint: 0]
		
		var queue: Deque<Point2D> = [shelterPoint]
		
		while let point = queue.popFirst() {
			for nextPoint in reachablePointsByPoint[point]! where point != nextPoint {
				guard distances.keys.contains(nextPoint) == false else {
					continue
				}
				
				distances[nextPoint] = distances[point]! + 1
				
				queue.append(nextPoint)
			}
		}
		
		return distances
	}

	/// Figures out the shortest number of directions to put all robots in their shelter following the movement rules.
	private func findSheltersWithCombinedShortestPath(robotDatas: [RobotData]) -> Int? {
		struct State: AStarSolver.StateType {
			let payload: [Point2D]
			let actualCost: Int
			let estimatedTotalCost: Int
		}
		
		func estimateRemainingSteps(positions: [Point2D]) -> Int {
			var maxDistance = 0
			
			for (index, position) in positions.enumerated() {
				maxDistance = max(maxDistance, robotDatas[index].distanceToShelterFromEachPoint[position]!)
			}
			
			return maxDistance
		}
		
		let startPositions: [Point2D] = robotDatas.map(\.startPoint)
		let endPositions: [Point2D] = robotDatas.map(\.shelterPoint)
		
		let numberOfRobots = robotDatas.count

		return AStarSolver.solve(
			for: State.self,
			startPayload: startPositions,
			desiredPayload: endPositions,
			enumerateNextPayloads: { state in
				var nextPayloads: [(payload: [Point2D], cost: Int)] = []
				
				for directionIndex in 0 ..< 4 { // the 4 Direction.allStraight directions
					var nextPositions: [Point2D] = Array(repeating: .zero, count: numberOfRobots)
					
					for robotIndex in 0 ..< numberOfRobots {
						let position = state.payload[robotIndex]
						
						nextPositions[robotIndex] = robotDatas[robotIndex].possibleNextPointsForEachPoint[position]![directionIndex]
					}
					
					// nobody moved, useless direction
					if state.payload == nextPositions {
						continue
					}
					
					nextPayloads.append((payload: nextPositions, cost: 1))
				}
				
				return nextPayloads
			},
			estimateRemainingCosts: { payload in
				estimateRemainingSteps(positions: payload)
			}
		)
	}
		
	func solvePart1(withInput input: Input) -> Int {
		prepareRobotDatas(with: input.regions)

		var sum = 1
		for robotDatas in robotDatasPerRegion {
			var robotSteps = 0
			
			for robotData in robotDatas {
				robotSteps += robotData.distanceToShelterFromEachPoint[robotData.startPoint]!
			}
			
			sum *= robotSteps
		}
		
		return sum
	}

	func solvePart2(withInput input: Input) -> Int {
		var sum = 1
	
		for robotDatas in robotDatasPerRegion {
			guard let robotSteps = findSheltersWithCombinedShortestPath(robotDatas: robotDatas) else {
				preconditionFailure()
			}
			
			sum *= robotSteps
		}
		
		return sum
	}

	func parseInput(rawString: String) -> Input {
		var regions: [Grid] = []
		
		var chunk = ""
		for line in rawString.allLines(includeEmpty: true) {
			if line.isNotEmpty {
				chunk += line + "\n"
			} else {
				regions.append(chunk.parseGrid2D())
				chunk = ""
			}
		}
		
		return .init(regions: regions)
	}
}
