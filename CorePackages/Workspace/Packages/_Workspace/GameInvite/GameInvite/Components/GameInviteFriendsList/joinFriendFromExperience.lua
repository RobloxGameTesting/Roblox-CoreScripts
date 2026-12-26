local GameInvite = script:FindFirstAncestor("GameInvite")
local parent = GameInvite.Parent

local ExperienceService = require(parent.ExperienceService)
local isSubjectToDesktopPolicies = require(parent.SharedFlags).isSubjectToDesktopPolicies

local experienceService = ExperienceService.ExperienceService
local GameParams = ExperienceService.GameParams

local function joinFriendFromExperience(data)
	local placeId = if data.placeId ~= "" then data.placeId else data.rootPlaceId
	local gameParams = GameParams.fromParams({
		userId = data.userId,
		placeId = if placeId ~= "" then tonumber(placeId) else nil,
		referralPage = "GameInviteFriendsList",
	})

	if not isSubjectToDesktopPolicies() then
		game:Shutdown()
	end
	experienceService:LaunchExperience(gameParams, "GameInviteFriendsListFromInExp", nil)
end

return joinFriendFromExperience