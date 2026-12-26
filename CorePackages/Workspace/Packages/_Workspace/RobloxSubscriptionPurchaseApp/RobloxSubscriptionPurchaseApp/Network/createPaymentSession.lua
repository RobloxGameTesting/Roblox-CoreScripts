local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")

local parent = RobloxSubscriptionPurchaseApp.Parent
local Promise = require(parent.Promise)
local Url = require(parent.Http).Url

local SurfaceContext = require(RobloxSubscriptionPurchaseApp.Enums.SurfaceContext)
local SurfaceName = require(RobloxSubscriptionPurchaseApp.Enums.SurfaceName)
local types = require(RobloxSubscriptionPurchaseApp.types)
local CreatePaymentSessionTypes = require(script.Parent.CreatePaymentSessionTypes)
local HttpRequest = require(script.Parent.HttpRequest)
local logRobloxSubscriptionUpsellCounter = require(RobloxSubscriptionPurchaseApp.Utils.logRobloxSubscriptionUpsellCounter)
local logRobloxSubscriptionUpsellTelemetryEvent = require(RobloxSubscriptionPurchaseApp.Utils.logRobloxSubscriptionUpsellTelemetryEvent)
local RobloxSubscriptionUpsellTelemetry = require(RobloxSubscriptionPurchaseApp.Events.RobloxSubscriptionUpsellTelemetry)
local FFlagSubscriptionUpsellCounterWithErrorReason = require(RobloxSubscriptionPurchaseApp.Flags.FFlagSubscriptionUpsellCounterWithErrorReason)
local FFlagRobloxPlusSheetLayoutOptions = require(RobloxSubscriptionPurchaseApp.Flags.FFlagRobloxPlusSheetLayoutOptions)

local HttpService = game:GetService("HttpService")

local text = Url.APIS_URL .. "payments-gateway/v1/payment-sessions"

return function(p)
	local v = p or {
		context = SurfaceContext.Unspecified,
		surfaceName = SurfaceName.Unspecified,
		metadata = {},
	}

	local v2 = {
		entryPoint = if FFlagRobloxPlusSheetLayoutOptions and v.surfaceName == SurfaceName.InterstitialAd
			then SurfaceName.Unspecified
			else v.surfaceName,
	}
	local universeId = v.metadata.universeId
	if universeId ~= nil then
		v2.universeId = universeId
	end

	local httpRequest = HttpRequest.new()

	return httpRequest:post(text, v2)
		:andThen(function(p)
			local paymentSession = p.paymentSession
			local id = paymentSession and paymentSession.id
			return if type(id) == "string" then id else ""
		end)
		:catch(function(value)
			logRobloxSubscriptionUpsellCounter(
				RobloxSubscriptionUpsellTelemetry.RobloxSubscriptionCreatePaymentSessionFailedCounter
			)
			if FFlagSubscriptionUpsellCounterWithErrorReason then
				logRobloxSubscriptionUpsellTelemetryEvent(
					RobloxSubscriptionUpsellTelemetry.RobloxSubscriptionCreatePaymentSessionFailedEvent,
					{ errorReason = if type(value) == "table" then HttpService:JSONEncode(value) else tostring(value) }
				)
			end
			return Promise.resolve("")
		end)
end