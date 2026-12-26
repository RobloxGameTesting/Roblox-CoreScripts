local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")

local HttpService = game:GetService("HttpService")

local RobloxSubscriptionStore = require(RobloxSubscriptionPurchaseApp.Store.RobloxSubscriptionStore)
local FFlagEnablePlusReferralTelemetry = require(RobloxSubscriptionPurchaseApp.Flags.FFlagEnablePlusReferralTelemetry)
local parent = RobloxSubscriptionPurchaseApp.Parent

local FFlagEnablePlusReferralEntrypointTelemetry = require(parent.SharedFlags).FFlagEnablePlusReferralEntrypointTelemetry
local isRobloxSubscriptionProductFreeTrial = require(RobloxSubscriptionPurchaseApp.Utils.isRobloxSubscriptionProductFreeTrial)
local GetRobloxSubscriptionProductsModel = require(RobloxSubscriptionPurchaseApp.Models.GetRobloxSubscriptionProductsModel)
local RobloxPlusSheetKind = require(RobloxSubscriptionPurchaseApp.Enums.RobloxPlusSheetKind)
local FFlagTTOnboardingSheet = require(RobloxSubscriptionPurchaseApp.Flags.FFlagTTOnboardingSheet)
local FFlagPlusMembershipConfigChangeCheck = require(parent.SharedFlags).FFlagPlusMembershipConfigChangeCheck

local function buildSubscriptionPurchaseFlowPayload(event_name: string)
	local robloxSubscriptionStore = RobloxSubscriptionStore.get()
	local entryContext = robloxSubscriptionStore.getEntryContext()
	local robloxSubscriptionProduct = robloxSubscriptionStore.getRobloxSubscriptionProduct()
	local paymentSessionId = robloxSubscriptionStore.getPaymentSessionId()
	local purchaseUIOptions = if FFlagTTOnboardingSheet then robloxSubscriptionStore.getPurchaseUIOptions() else nil

	local id = ""
	local product_type = ""
	if robloxSubscriptionProduct and robloxSubscriptionProduct.ProductKey then
		id = robloxSubscriptionProduct.ProductKey.Id or ""
		product_type = robloxSubscriptionProduct.ProductKey.Type or ""
	end

	local localizedPriceDisplayString = ""
	if robloxSubscriptionProduct then
		localizedPriceDisplayString = robloxSubscriptionProduct.LocalizedPriceDisplayString or ""
	end

	local metadata = entryContext.metadata or {}
	local universe_id = metadata.universeId
	if universe_id == nil then
		local gameId = game.GameId
		if gameId > 0 then
			universe_id = gameId
		end
	end
	local surfaceName = entryContext.surfaceName
	local context = entryContext.context
	local clientSessionId = entryContext.clientSessionId
	local clientSessionIdType = if clientSessionId then clientSessionId.clientSessionIdType else nil
	local clientSessionId2 = if clientSessionId then clientSessionId.clientSessionId else ""
	local subscriptionPurchaseFlowPayload = {
		event_name = event_name,
		client_session_id_type = if clientSessionIdType ~= nil then clientSessionIdType else "",
		client_session_id = clientSessionId2,
		purchase_flow_uuid = clientSessionId2,
		product_id = id,
		product_type = product_type,
		surface_name = if surfaceName ~= nil then tostring(surfaceName) else "",
		surface_context = if context ~= nil then tostring(context) else "",
		trial_status = isRobloxSubscriptionProductFreeTrial(robloxSubscriptionProduct),
		display_price = localizedPriceDisplayString,
		ingest_timestamp_milliseconds = DateTime.now().UnixTimestampMillis,
	}

	if paymentSessionId ~= "" then
		subscriptionPurchaseFlowPayload.payment_session_id = paymentSessionId
	end

	if universe_id ~= nil then
		subscriptionPurchaseFlowPayload.universe_id = universe_id
	end

	if FFlagEnablePlusReferralTelemetry then
		local referrerId = robloxSubscriptionStore.getReferrerId()
		if referrerId and referrerId > 0 then
			subscriptionPurchaseFlowPayload.referrer_id = tostring(referrerId)
		end
	end
	if FFlagEnablePlusReferralEntrypointTelemetry and entryContext.entrypoint then
		subscriptionPurchaseFlowPayload.entrypoint = entryContext.entrypoint
	end

	if FFlagTTOnboardingSheet and purchaseUIOptions and purchaseUIOptions.sheetKind == RobloxPlusSheetKind.TT then
		subscriptionPurchaseFlowPayload.event_metadata = HttpService:JSONEncode({
			sheet_kind = purchaseUIOptions.sheetKind,
		})
	end

	if
		FFlagPlusMembershipConfigChangeCheck
		and robloxSubscriptionStore.getPurchaseFlowOptions().includeUpgrades == true
	then
		local value
		if subscriptionPurchaseFlowPayload.event_metadata then
			value = HttpService:JSONDecode(subscriptionPurchaseFlowPayload.event_metadata)
		else
			value = {}
		end
		value.include_upgrades = true
		subscriptionPurchaseFlowPayload.event_metadata = HttpService:JSONEncode(value)
	end

	return subscriptionPurchaseFlowPayload
end

return buildSubscriptionPurchaseFlowPayload