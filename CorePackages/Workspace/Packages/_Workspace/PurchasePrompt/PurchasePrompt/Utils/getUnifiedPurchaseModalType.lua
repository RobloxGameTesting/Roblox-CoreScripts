local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent
local SharedFlags = require(parent.SharedFlags)
local IAPExperience = require(parent.IAPExperience)
local UnifiedPurchaseModalTypeEnum = IAPExperience.Enums.UnifiedPurchaseModalTypeEnum
local isMultiItemPurchase = require(PurchasePrompt.Utils.isMultiItemPurchase)
local RequestType = require(PurchasePrompt.Enums.RequestType)

local FFlagEnableUnifiedPurchaseFlowForDevSubs = require(PurchasePrompt.Parent.SharedFlags).FFlagEnableUnifiedPurchaseFlowForDevSubs
local FFlagAXMISWithBlackbird = SharedFlags.FFlagAXMISWithBlackbird
local FFlagLuaAppsEnablePromptVIPServerPurchase = SharedFlags.FFlagLuaAppsEnablePromptVIPServerPurchase

local function getUnifiedPurchaseModalType(player)
	if player == RequestType.Experience then
		return UnifiedPurchaseModalTypeEnum.Experience
	elseif FFlagAXMISWithBlackbird and player == RequestType.RobuxUpsell then
		return UnifiedPurchaseModalTypeEnum.MultiItem
	elseif isMultiItemPurchase(player) then
		return UnifiedPurchaseModalTypeEnum.MultiItem
	elseif FFlagEnableUnifiedPurchaseFlowForDevSubs and player == RequestType.DeveloperSubscription then
		return UnifiedPurchaseModalTypeEnum.DeveloperSubscription
	elseif FFlagLuaAppsEnablePromptVIPServerPurchase and player == RequestType.VIPServer then
		return UnifiedPurchaseModalTypeEnum.VIPServer
	end
	return UnifiedPurchaseModalTypeEnum.SingleItem
end

return getUnifiedPurchaseModalType