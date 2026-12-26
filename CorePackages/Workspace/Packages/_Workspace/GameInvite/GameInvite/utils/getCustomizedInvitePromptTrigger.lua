local GameInvite = script:FindFirstAncestor("GameInvite")
local GameInviteConstants = require(GameInvite.GameInviteConstants)
local gameInviteModalType = require(GameInvite.gameInviteModalType)

local getCustomizedInvitePromptUserId = require(script.Parent.getCustomizedInvitePromptUserId)

return function(p)
	local customizedInvitePromptUserId = getCustomizedInvitePromptUserId(p)

	return customizedInvitePromptUserId and GameInviteConstants.Triggers.DeveloperSingle
		or GameInviteConstants.Triggers.DeveloperMultiple
end