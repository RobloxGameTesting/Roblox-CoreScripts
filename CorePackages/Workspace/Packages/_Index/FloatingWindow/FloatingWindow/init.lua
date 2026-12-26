local Behaviors = require(script.Behaviors)
local Corner = require(script.Corner)
local Edge = require(script.Edge)
local PlacementKind = require(script.PlacementKind)
local Types = require(script.Types)
local Window = require(script.Window)

return {
	Behaviors = Behaviors,
	Corner = Corner,
	Edge = Edge,
	PlacementKind = PlacementKind,
	Window = Window,
	["jest.config"] = script["jest.config"],
}