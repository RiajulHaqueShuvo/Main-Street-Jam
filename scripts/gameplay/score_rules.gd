class_name ScoreRules
extends RefCounted
## Stars, coins and hint price, in one place so they are easy to change.

const COINS_FIRST_FINISH: int = 10
const COINS_FIRST_THREE_STARS: int = 5
const HINT_PRICE: int = 20


static func stars_for(moves: int, optimal_moves: int) -> int:
	if moves <= optimal_moves + maxi(1, floori(optimal_moves * 0.1)):
		return 3
	if moves <= maxi(optimal_moves + 3, ceili(optimal_moves * 1.5)):
		return 2
	return 1
