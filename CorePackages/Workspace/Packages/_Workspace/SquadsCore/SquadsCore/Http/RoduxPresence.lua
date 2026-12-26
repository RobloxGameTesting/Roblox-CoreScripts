local SquadsCore = script:FindFirstAncestor("SquadsCore")
local parent = SquadsCore.Parent

local RODUX_KEY = require(SquadsCore.Common.Constants).RODUX_KEY

local LuaSocialLibrariesDeps = require(parent.LuaSocialLibrariesDeps)

local config = LuaSocialLibrariesDeps.RoduxPresence.config({
	keyPath = RODUX_KEY .. ".Presence",
})

return config