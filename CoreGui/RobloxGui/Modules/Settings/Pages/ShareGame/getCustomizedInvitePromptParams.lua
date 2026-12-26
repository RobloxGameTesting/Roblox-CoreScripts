local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")
local Modules = CoreGui.RobloxGui.Modules
local Constants = require(Modules.Settings.Pages.ShareGame.Constants)

local FFlagFixPromptGameInviteUIMissingDisplayName = require(CorePackages.Workspace.Packages.SharedFlags).FFlagFixPromptGameInviteUIMissingDisplayName

return function(data, callback)
	local inviteUser = if data and data.InviteUser ~= 0 then data.InviteUser else nil

	local v = if inviteUser then Constants.Triggers.DeveloperSingle else Constants.Triggers.DeveloperMultiple

	local success, result = callback(v, inviteUser)

	if not success then
		return nil
	end

	local v2 = {}
	if FFlagFixPromptGameInviteUIMissingDisplayName and inviteUser then
		v2.inviteUserId = inviteUser
	end

	if result and data then
		if data.InviteMessageId ~= "" then
			v2.inviteMessageId = data.InviteMessageId
		end
		if data.InviteUser ~= 0 then
			v2.inviteUserId = data.InviteUser
		end
		if data.PromptMessage ~= "" then
			v2.promptMessage = data.PromptMessage
		end
		if data.LaunchData ~= "" then
			v2.launchData = data.LaunchData
		end
	end
	return v2
end