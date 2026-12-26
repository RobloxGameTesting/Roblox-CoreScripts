local CorePackages = game:GetService("CorePackages")

local Modules = game:GetService("CoreGui").RobloxGui.Modules
local ShareGame = Modules.Settings.Pages.ShareGame

local Immutable = require(CorePackages.Workspace.Packages.AppCommonLib).Immutable
local ReceivedUserInviteStatus = require(ShareGame.Actions.ReceivedUserInviteStatus)
local StoppedToastTimer = require(ShareGame.Actions.StoppedToastTimer)

local Constants = require(ShareGame.Constants)
local InviteStatus = Constants.InviteStatus

return function(p, data)
	p = p or { failedInvites = {} }

	if data.type == ReceivedUserInviteStatus.name then
		local inviteStatus = data.inviteStatus

		if inviteStatus == InviteStatus.Moderated or inviteStatus == InviteStatus.Failed then
			local v = {
				timeStamp = tick(),
				userId = data.userId,
				status = inviteStatus,
			}

			p = Immutable.JoinDictionaries(p, {
				failedInvites = Immutable.JoinDictionaries(
					p.failedInvites,
					Immutable.Append(p.failedInvites, v)
				),
			})
		end
	elseif data.type == StoppedToastTimer.name then
		p = Immutable.JoinDictionaries(p, { failedInvites = {} })
	end

	return p
end