local parent = script.Parent
local parent2 = parent.Parent

local LuaSocialLibrariesDeps = require(parent2.LuaSocialLibrariesDeps)

local Players = game:GetService("Players")

return {
	Players = Players,
	llama = LuaSocialLibrariesDeps.llama,
	Rodux = require(parent2.Rodux),
}