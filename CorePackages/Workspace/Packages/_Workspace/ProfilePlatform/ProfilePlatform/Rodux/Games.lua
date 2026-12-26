local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local LuaSocialLibrariesDeps = require(parent.LuaSocialLibrariesDeps)
local Constants = require(ProfilePlatform.Common.Constants)
local RODUX_KEY = Constants.RODUX_KEY

local config = LuaSocialLibrariesDeps.RoduxGames.config({
	keyPath = RODUX_KEY .. ".Games",
})

return config