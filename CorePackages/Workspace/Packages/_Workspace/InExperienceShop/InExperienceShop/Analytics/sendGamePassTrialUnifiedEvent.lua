local HttpService = game:GetService("HttpService")

local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local AvatarExperienceAnalytics = require(parent.AvatarExperienceAnalytics)
local UnifiedEventLogEnums = AvatarExperienceAnalytics.UnifiedEventLogEnums
local MarketplaceUnifiedActionNumbers = UnifiedEventLogEnums.MarketplaceUnifiedActionNumbers
local MarketplaceUnifiedItemType = UnifiedEventLogEnums.MarketplaceUnifiedItemType
local sendPassthroughUnifiedEventLog = AvatarExperienceAnalytics.sendPassthroughUnifiedEventLog
local sendUnifiedEventLog = AvatarExperienceAnalytics.sendUnifiedEventLog

local getShopUnifiedLoggingSurface = require(script.Parent.getShopUnifiedLoggingSurface)

local function send(data)
	local state = {
		action = data.action,
		surface = getShopUnifiedLoggingSurface(data.shopPageType),
		itemId = data.itemId,
		itemType = MarketplaceUnifiedItemType.GAME_PASS,
		elementName = data.elementName,
		universeId = if data.universeId ~= nil then data.universeId else game.GameId,
	}
	if data.trialStatus ~= nil then
		state.trialStatus = data.trialStatus
	end
	if data.metadata ~= nil then
		state.elementMetadata = HttpService:JSONEncode(data.metadata)
	end

	if AvatarExperienceAnalytics.Flags.FFlagAXUnifiedEventStrictPayloads then
		sendPassthroughUnifiedEventLog(state)
	else
		sendUnifiedEventLog(state)
	end
end

return {
	send = send,
	clickAction = MarketplaceUnifiedActionNumbers.UI_ELEMENT_CLICK,
	impressionAction = MarketplaceUnifiedActionNumbers.UI_ELEMENT_IMPRESSION,
	successAction = MarketplaceUnifiedActionNumbers.SUCCESS,
	failureAction = MarketplaceUnifiedActionNumbers.FAILURE,
	trialElement = "GAME_PASS_TRIAL",
}