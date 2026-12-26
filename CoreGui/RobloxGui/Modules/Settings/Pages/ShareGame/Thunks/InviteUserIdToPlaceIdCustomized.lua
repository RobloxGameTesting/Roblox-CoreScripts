local CorePackages = game:GetService("CorePackages")

local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local ShareGame = RobloxGui.Modules.Settings.Pages.ShareGame
local GameInviteEvents = require(CorePackages.Workspace.Packages.GameInvite).GameInviteEvents

local Promise = require(CorePackages.Packages.Promise)

local ReceivedUserInviteStatus = require(ShareGame.Actions.ReceivedUserInviteStatus)
local Constants = require(ShareGame.Constants)
local InviteStatus = Constants.InviteStatus

local PostSendExperienceInvite = require(CorePackages.Workspace.Packages.GameInvite).PostSendExperienceInvite

return function(p, key: string, kind: string, object, p2: string, p3: string?, p4: string?)
	return function(object2)
		if kind == "0" then
			warn("Game Invite failed to send. Cannot send invite to unpublished Place.")
			object2:dispatch(ReceivedUserInviteStatus(key, InviteStatus.Failed))
			return Promise.reject()
		end

		local state = object2:getState()

		return Promise.new(function(resolve, reject)
			if state.Invites[key] == InviteStatus.Pending then
				reject()
			else
				resolve()
			end
		end)
			:andThen(function()
				object2:dispatch(ReceivedUserInviteStatus(key, InviteStatus.Pending))
				return PostSendExperienceInvite(p, key, kind, p2, p3, p4)
			end)
			:andThen(function(p)
				object2:dispatch(ReceivedUserInviteStatus(key, InviteStatus.Success))
				return p
			end, function()
				object:sendEvent(p2, GameInviteEvents.ErrorShown)
				object2:dispatch(ReceivedUserInviteStatus(key, InviteStatus.Failed))
			end)
	end
end