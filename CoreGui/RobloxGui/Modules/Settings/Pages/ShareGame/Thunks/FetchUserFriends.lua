local CorePackages = game:GetService("CorePackages")

local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local ShareGame = RobloxGui.Modules.Settings.Pages.ShareGame

local retrievalStatus = require(CorePackages.Workspace.Packages.Http).Enum.RetrievalStatus
local ApiFetchUsersFriends = require(ShareGame.Thunks.ApiFetchUsersFriends)

local Constants = require(ShareGame.Constants)
local UserSorts = require(RobloxGui.Modules.Settings.Enum.UserSorts)

local GetFFlagInviteListRerank = require(CorePackages.Workspace.Packages.SharedFlags).GetFFlagInviteListRerank

return function(p, key)
	return function(object)
		local state = object:getState()

		local fetching = state.Friends.retrievalStatus[key]
		if fetching ~= retrievalStatus.Fetching then
			object:dispatch(ApiFetchUsersFriends(
				p,
				key,
				Constants.ThumbnailRequest.InviteToGame,
				if GetFFlagInviteListRerank() then UserSorts.StatusFrequents else nil
			))
		end
	end
end