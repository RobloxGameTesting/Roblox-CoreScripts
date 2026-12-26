local CorePackages = game:GetService("CorePackages")

local Modules = game:GetService("CoreGui").RobloxGui.Modules
local ShareGame = Modules.Settings.Pages.ShareGame

local Immutable = require(CorePackages.Workspace.Packages.AppCommonLib).Immutable
local ReceivedUserInviteStatus = require(ShareGame.Actions.ReceivedUserInviteStatus)

return function(options, data)
	options = options or {}

	if data.type == ReceivedUserInviteStatus.name then
		options = Immutable.Set(options, data.userId, data.inviteStatus)
	end

	return options
end