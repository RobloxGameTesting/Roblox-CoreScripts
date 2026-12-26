local CorePackages = game:GetService("CorePackages")

local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local ShareGame = RobloxGui.Modules.Settings.Pages.ShareGame

local ApiSendGameInvite = require(ShareGame.Thunks.ApiSendGameInvite)
local apiFetchPlaceInfos = require(CorePackages.Workspace.Packages.PlaceInfoRodux).Thunks.ApiFetchPlaceInfos
local Promise = require(CorePackages.Packages.Promise)

local ReceivedUserInviteStatus = require(ShareGame.Actions.ReceivedUserInviteStatus)
local Constants = require(ShareGame.Constants)

local InviteStatus = Constants.InviteStatus

return function(p, p2: string, key: string)
	return function(object)
		if key == "0" then
			warn("Game Invite failed to send. Cannot send invite to unpublished Place.")
			object:dispatch(ReceivedUserInviteStatus(p2, InviteStatus.Failed))
			return Promise.reject()
		end

		local state = object:getState()

		return Promise.new(function(resolve, reject)
			if state.Invites[tostring(p2)] == InviteStatus.Pending then
				reject()
			else
				resolve()
			end
		end):andThen(function()
			local placeInfo = state.PlaceInfos[key]

			return Promise.new(function(resolve, reject)
				object:dispatch(ReceivedUserInviteStatus(p2, InviteStatus.Pending))

				if placeInfo then
					resolve(placeInfo)
				else
					object:dispatch(apiFetchPlaceInfos(p, { key })):andThen(function(list)
						if list[1] ~= nil then
							resolve(list[1])
						else
							reject()
						end
					end, function()
						reject()
					end)
				end
			end):andThen(function(p3)
				return object:dispatch(ApiSendGameInvite(p, p2, p3))
			end):andThen(function(p)
				object:dispatch(ReceivedUserInviteStatus(p2, p.resultType))
				return p
			end, function()
				object:dispatch(ReceivedUserInviteStatus(p2, InviteStatus.Failed))
			end)
		end)
	end
end