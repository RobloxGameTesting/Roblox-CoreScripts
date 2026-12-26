local SocialCommon = script:FindFirstAncestor("SocialCommon")
local parent = SocialCommon.Parent
local LuaSocialLibrariesDeps = require(parent.LuaSocialLibrariesDeps)
local config = LuaSocialLibrariesDeps.RoduxPresence.config({ keyPath = "SocialCommon.Presence" })

local presenceType = config.Enums.PresenceType

return function(p): string
	if p == presenceType.Online then
		return "Online"
	elseif p == presenceType.InStudio then
		return "InStudio"
	end
	return p == presenceType.InGame and "InGame" or "Offline"
end