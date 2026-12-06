class_name Powerups
extends RefCounted

const BASE_TICK_SECONDS := 0.15


class ShrimpRush:
	func multiplier(_tile: String, effect: String) -> float:
		if effect == "shrimp":
			return 0.6
		return 1.0


class OctopusInk:
	func multiplier(_tile: String, effect: String) -> float:
		if effect == "octopus":
			return 1.7
		return 1.0


class WaterBoost:
	func multiplier(tile: String, _effect: String) -> float:
		if tile == "water":
			return 0.08 / BASE_TICK_SECONDS
		return 1.0


# Pickup keys also name their meshes in the art kit.
var pickups := {
	"shrimp": {"label": "Shrimp Rush", "rule": ShrimpRush.new()},
	"octopus": {"label": "Octopus Ink", "rule": OctopusInk.new()},
}
var terrain := [WaterBoost.new()]


func tick_seconds(tile: String, effect: String) -> float:
	var seconds := BASE_TICK_SECONDS
	for pickup in pickups.values():
		seconds *= pickup.rule.multiplier(tile, effect)
	for rule in terrain:
		seconds *= rule.multiplier(tile, effect)
	return seconds
