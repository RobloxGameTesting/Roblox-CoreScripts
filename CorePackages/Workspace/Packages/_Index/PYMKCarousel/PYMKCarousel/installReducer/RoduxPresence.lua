local PYMKCarousel = script:FindFirstAncestor("PYMKCarousel")
local parent = PYMKCarousel.Parent

local RODUX_KEY = require(PYMKCarousel.Common.Constants).RODUX_KEY

local LuaSocialLibrariesDeps = require(parent.LuaSocialLibrariesDeps)
local config = LuaSocialLibrariesDeps.RoduxPresence.config({
	keyPath = RODUX_KEY .. ".Presence",
})

return config