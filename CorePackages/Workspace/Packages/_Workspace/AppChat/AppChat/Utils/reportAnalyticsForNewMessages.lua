local Players = game:GetService("Players")
local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Analytics = require(parent.Analytics).Analytics
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")

local RoactChatAnalytics = require(AppChat.LegacyAnalytics.RoactChatAnalytics)
local filterForLinksWithPolicy = require(AppChat.Components.ChatConversation.Utils.filterForLinksWithPolicy)
local EnumMessageTypes = require(AppChat.Components.ChatConversation.EnumMessageTypes)

return function(p, p2, p3)
	local v

	if p3 then
		v = p3
	else
		local analytics = Analytics.new(RbxAnalyticsService)
		local localPlayer = Players.LocalPlayer
		local userId = tostring(localPlayer.UserId)
		v = RoactChatAnalytics.new(analytics, userId)
	end

	if p.messageType == EnumMessageTypes.PlainText then
		for _, v2 in pairs(filterForLinksWithPolicy(p)) do
			if v2.messageType == EnumMessageTypes.Link then
				v:loadGameLinkCardInChat(p2, v2.placeId)
			end
		end
	elseif p.messageType == EnumMessageTypes.Link then
		v:loadGameLinkCardInChat(p2, p.gameLink.universeId)
	end
end