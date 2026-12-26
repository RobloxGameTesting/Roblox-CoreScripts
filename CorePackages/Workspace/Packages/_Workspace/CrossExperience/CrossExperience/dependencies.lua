local CrossExperience = script:FindFirstAncestor("CrossExperience")
local parent = CrossExperience.Parent

local Promise = require(parent.Promise)
local Rodux = require(parent.Rodux)
local t = require(parent.t)
local Cryo = require(parent.Cryo)
local Lumberyak = require(parent.Lumberyak)
local SharedFlags = require(parent.SharedFlags)

return {
	Promise = Promise,
	Rodux = Rodux,
	t = t,
	Cryo = Cryo,
	Lumberyak = Lumberyak,
	SharedFlags = SharedFlags,
}