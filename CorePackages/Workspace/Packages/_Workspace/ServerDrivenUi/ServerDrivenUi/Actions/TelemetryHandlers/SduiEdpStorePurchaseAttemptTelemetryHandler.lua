local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local EdpStoreAnalytics = require(parent.EdpStoreAnalytics)
local EdpStoreAnalyticsLogger = EdpStoreAnalytics.EdpStoreAnalyticsLogger
local Constants = EdpStoreAnalytics.Constants
local StoreEnums = Constants.StoreEnums

local PurchasePromptLite = require(parent.PurchasePromptLite)
local ProductKind = PurchasePromptLite.Enums.ProductKind

local SduiCoreSystem = require(parent.SduiCoreSystem)
local getActionTelemetryFieldValue = SduiCoreSystem.getActionTelemetryFieldValue

local dict = {
	[ProductKind.Gamepass] = StoreEnums.ProductType.GamePasses,
	[ProductKind.DeveloperSubscription] = StoreEnums.ProductType.Subscriptions,
	[ProductKind.Product] = StoreEnums.ProductType.DeveloperProducts,
}

local function SduiEdpStorePurchaseAttemptTelemetryHandler(player, p, _)
	local actionTelemetryFieldValue = getActionTelemetryFieldValue(player, p, "kind")
	local v = actionTelemetryFieldValue and dict[actionTelemetryFieldValue]
	if v == nil then
		return
	end

	local actionTelemetryFieldValue2 = getActionTelemetryFieldValue(player, p, "edpLocationType")
	local actionTelemetryFieldValue3 = getActionTelemetryFieldValue(player, p, "universeId")
	local actionTelemetryFieldValue4 = getActionTelemetryFieldValue(player, p, "productId")

	EdpStoreAnalyticsLogger.logEvent(
		StoreEnums.ActionType.PurchaseAttemptClick,
		v,
		actionTelemetryFieldValue2,
		tonumber(actionTelemetryFieldValue3),
		tonumber(actionTelemetryFieldValue4),
		tostring(actionTelemetryFieldValue4)
	)
end

return SduiEdpStorePurchaseAttemptTelemetryHandler