local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local FFlagEnableBottomNavOnMarketplace = require(parent.SharedFlags).FFlagEnableBottomNavOnMarketplace
local FFlagAXEnableProfileTab = require(parent.SharedFlags).FFlagAXEnableProfileTab
local FFlagAppIaScopedScrollAway = require(parent.SharedFlags).FFlagAppIaScopedScrollAway

return FFlagAXEnableProfileTab
	and FFlagAppIaScopedScrollAway
	and FFlagEnableBottomNavOnMarketplace
	and game:DefineFastFlag("ProfilePlatformMeTabScrollAway", false)