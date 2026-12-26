local GameJoinCard = script:FindFirstAncestor("GameJoinCard")
local parent = GameJoinCard.Parent
local HttpService = game:GetService("HttpService")

local DiscoveryAnalytics = require(parent.DiscoveryAnalytics)
local gamePlayIntent = DiscoveryAnalytics.Events.gamePlayIntent
local PeopleListInHomePage = DiscoveryAnalytics.Constants.Context.PeopleListInHomePage

local Types = require(script.Parent.Types)

local function logGamePlayIntent(data)
	local userId = data.userId
	if userId == "" then
		return
	end
	local presence = data.presence
	local placeId = presence.placeId
	local rootPlaceId = presence.rootPlaceId
	local placeId2 = if placeId ~= nil and tostring(placeId) ~= "" then tostring(placeId) else ""
	local rootPlaceId2 = tonumber(rootPlaceId)
	if placeId2 == "" or rootPlaceId2 == nil then
		return
	end
	gamePlayIntent(data.eventIngest, PeopleListInHomePage, {
		placeId = placeId2,
		rootPlaceId = rootPlaceId2,
		friendId = userId,
		joinAttemptId = HttpService:GenerateGUID(false),
	})
end

return logGamePlayIntent