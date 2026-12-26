local ProfileQRCode = script:FindFirstAncestor("ProfileQRCode")
local parent = ProfileQRCode.Parent
local LuaSocialLibrariesDeps = require(parent.LuaSocialLibrariesDeps)
local RODUX_KEY = require(ProfileQRCode.Common.Constants).RODUX_KEY

return LuaSocialLibrariesDeps.RoduxUsers.config({
	keyPath = RODUX_KEY .. ".Users",
})