local GameInvite = script:FindFirstAncestor("GameInvite")
local GameInviteConstants = require(GameInvite.GameInviteConstants)
local gameInviteModalType = require(GameInvite.gameInviteModalType)

local triggerSet = { [GameInviteConstants.Triggers.GameMenu] = true }

local function shouldShowJoinCta(p): boolean
	return triggerSet[p.trigger] == true
end

return shouldShowJoinCta