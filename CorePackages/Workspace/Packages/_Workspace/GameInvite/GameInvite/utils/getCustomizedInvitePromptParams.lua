local GameInvite = script:FindFirstAncestor("GameInvite")
local parent = GameInvite.Parent
local getCustomizedInvitePromptUserId = require(script.Parent.getCustomizedInvitePromptUserId)
local gameInviteModalType = require(GameInvite.gameInviteModalType)

local FFlagFixPromptGameInviteUIMissingDisplayName = require(parent.SharedFlags).FFlagFixPromptGameInviteUIMissingDisplayName

return function(data, trigger, callback)
	local customizedInvitePromptUserId = getCustomizedInvitePromptUserId(data)

	local success, result = callback(trigger, customizedInvitePromptUserId)

	if not success then
		return nil
	end

	local v = { trigger = trigger }

	if FFlagFixPromptGameInviteUIMissingDisplayName and customizedInvitePromptUserId then
		v.inviteUserId = customizedInvitePromptUserId
	end

	if result and data then
		if data.InviteMessageId ~= "" then
			v.inviteMessageId = data.InviteMessageId
		end
		if customizedInvitePromptUserId then
			v.inviteUserId = customizedInvitePromptUserId
		end
		if data.PromptMessage ~= "" then
			v.promptMessage = data.PromptMessage
		end
		if data.LaunchData ~= "" then
			v.launchData = data.LaunchData
		end
	end
	return v
end