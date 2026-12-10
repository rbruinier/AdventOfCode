import Collections
import Foundation

/// Basic generic AStarSolver. For an example see Day 10 of 2026.
public enum AStarSolver {
	public protocol StateType<Payload>: Comparable {
		associatedtype Payload: Hashable
		
		var payload: Payload { get }
		
		var actualCost: Int { get } // g
		var estimatedTotalCost: Int { get } // f
		
		init(payload: Payload, actualCost: Int, estimatedTotalCost: Int)
	}
	
	@inlinable
	public static func solve<State: StateType>(
		for type: State.Type,
		startPayload: State.Payload,
		desiredPayload: State.Payload,
		enumerateNextPayloads: (_ state: State) -> [(payload: State.Payload, cost: Int)],
		estimateRemainingCosts: (_ payload: State.Payload) -> Int // h
	) -> Int? {
		var heap: Heap<State> = [State(payload: startPayload, actualCost: 0, estimatedTotalCost: estimateRemainingCosts(startPayload))]
	
		var lowestCostPerState: [State.Payload: Int] = [startPayload: 0]

		while let state = heap.popMin() {
			guard state.actualCost <= lowestCostPerState[state.payload]! else {
				continue
			}
		
			if state.payload == desiredPayload {
				return state.actualCost
			}
		
			for (nextPayload, cost) in enumerateNextPayloads(state) {
				let nextCost = state.actualCost + cost
			
				if let knownLowestCost = lowestCostPerState[nextPayload], knownLowestCost <= nextCost {
					continue
				}
						
				lowestCostPerState[nextPayload] = nextCost
			
				heap.insert(State(
					payload: nextPayload,
					actualCost: nextCost,
					estimatedTotalCost: nextCost + estimateRemainingCosts(nextPayload)
				))
			}
		}
	
		return nil
	}
}

public extension AStarSolver.StateType {
	@inlinable
	static func < (_ lhs: Self, _ rhs: Self) -> Bool {
		if lhs.estimatedTotalCost < rhs.estimatedTotalCost {
			return true
		} else if lhs.estimatedTotalCost > rhs.estimatedTotalCost {
			return false
		} else {
			// when equal we prefer the one with more cost as that should be closer by
			return lhs.actualCost > rhs.actualCost
		}
	}
}
