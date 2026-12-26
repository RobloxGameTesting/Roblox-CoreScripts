local GameInvite = script:FindFirstAncestor("GameInvite")
local parent = GameInvite.Parent

local SharedFlags = require(parent.SharedFlags)

return game:DefineFastFlag("GameInviteHidePresenceInOtherExperience", false)
	and SharedFlags.FFlagGameInviteEnableJoinForPioneer