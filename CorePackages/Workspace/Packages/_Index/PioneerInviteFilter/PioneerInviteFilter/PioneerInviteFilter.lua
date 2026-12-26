local pioneerInviteFilter = script:FindFirstAncestor("PioneerInviteFilter")
local parent = pioneerInviteFilter.Parent

local HttpRequest = require(parent.HttpRequest)
local FFlagPioneerHideOtherGameInvites = require(parent.SharedFlags).FFlagPioneerHideOtherGameInvites
local PioneerUtils = if FFlagPioneerHideOtherGameInvites then require(parent.PioneerUtils) else nil
local PostResolveShareLink = require(pioneerInviteFilter.Requests.PostResolveShareLink)

local pioneerLaunch = if FFlagPioneerHideOtherGameInvites then PioneerUtils.isPioneerLaunch() else false

local function isActive()
	return pioneerLaunch
end

local function isForCurrentGame(experienceInviteData, p): boolean
	local id = if p then p.universeId else game.GameId
	local placeId = if p then p.placeId else game.PlaceId

	local universeId = tonumber(experienceInviteData.universeId)
	if universeId ~= nil and universeId > 0 and id > 0 then
		return universeId == id
	end

	local placeId2 = tonumber(experienceInviteData.placeId)
	if placeId2 == nil or placeId2 <= 0 then
		return false
	end
	return placeId2 == placeId or placeId2 == PioneerUtils.PioneerInfo.getPioneerRootPlaceId()
end

local function isShareLinkForCurrentGame(text: string, callback)
	local result = string.match(text, "[?&]code=([^&#]+)")
	local result2 = string.match(text, "[?&]type=([^&#]+)")
	if not result or not result2 then
		return false
	end

	local success, result3, v = pcall(function()
		local v = callback or HttpRequest.config({
			requestFunction = HttpRequest.requestFunctions.HttpRbxApi,
			maxRetryCount = 0,
		})
		return PostResolveShareLink(v, result, result2):await()
	end)
	if not (success and result3 and v and v.responseBody) then
		return false
	end

	local experienceInviteData = v.responseBody.experienceInviteData or v.responseBody.notificationExperienceInviteData
	return experienceInviteData ~= nil and isForCurrentGame(experienceInviteData)
end

return {
	isActive = isActive,
	isForCurrentGame = isForCurrentGame,
	isShareLinkForCurrentGame = isShareLinkForCurrentGame,
}