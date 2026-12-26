local BuyRobuxRouting = script:FindFirstAncestor("BuyRobuxRouting")
local parent = BuyRobuxRouting.Parent

local ContentProvider = game:GetService("ContentProvider")
local HttpService = game:GetService("HttpService")

local SharedFlags = require(parent.SharedFlags)
local IXPServiceWrapper = require(parent.IxpServiceWrapper).IXPServiceWrapper
local getAppFeaturePolicies = require(parent.UniversalAppPolicy).getAppFeaturePolicies

local isSduiBuyRobuxSupported = require(BuyRobuxRouting.isSduiBuyRobuxSupported)
local FFlagBuyRobuxRoutingAppendWebContext = require(BuyRobuxRouting.Flags.FFlagBuyRobuxRoutingAppendWebContext)
local FFlagBuyRobuxRoutingAppendLayerName = require(BuyRobuxRouting.Flags.FFlagBuyRobuxRoutingAppendLayerName)

local FFlagEnableBuyRobuxNextJS = SharedFlags.FFlagEnableBuyRobuxNextJS
local FFlagBuyRobuxLatencyIxpEnabled = SharedFlags.FFlagBuyRobuxLatencyIxpEnabled
local FFlagEnableBuyRobuxSdui = SharedFlags.FFlagEnableBuyRobuxSdui
local FStringPaymentsBuyRobuxLayer = SharedFlags.FStringPaymentsBuyRobuxLayer
local FFlagBypassBuyRobuxSduiSupportForWebRouting = SharedFlags.FFlagBypassBuyRobuxSduiSupportForWebRouting
local logBuyRobuxRoutingDecision = require(script.Parent.logBuyRobuxRoutingDecision)

local text = string.gsub(ContentProvider.BaseUrl:lower(), "/m.", "/www.")

local function isExcludedRegion() -- 2 equivalent calls inferred from this helper
	local appFeaturePolicies = getAppFeaturePolicies()
	return appFeaturePolicies.useLuobuAuthentication()
		or appFeaturePolicies.getUseVNGUserAgreementPopup()
		or appFeaturePolicies.getRedirectBuyRobuxToVNG()
		or appFeaturePolicies.getShowVNGTosForRobuxUpsell()
end

local function buildUrl(p: string, p2)
	local texts = {}
	if p2.analyticId ~= nil then
		table.insert(texts, "analyticId=" .. HttpService:UrlEncode(p2.analyticId))
	end
	if p2.productId ~= nil then
		table.insert(texts, "product_id=" .. HttpService:UrlEncode(p2.productId))
	end

	local text2 = if #texts > 0 then "?" .. table.concat(texts, "&") else ""
	return text .. p .. text2
end

local function appendRoutingContext(url: string, p: string?)
	local texts = {}
	if p ~= nil then
		table.insert(texts, "variant=" .. HttpService:UrlEncode(p))
		if FFlagBuyRobuxRoutingAppendLayerName and FStringPaymentsBuyRobuxLayer ~= "" then
			table.insert(texts, "layerName=" .. HttpService:UrlEncode(FStringPaymentsBuyRobuxLayer))
		end
	end
	table.insert(texts, "startMs=" .. tostring(DateTime.now().UnixTimestampMillis))
	local text = string.find(url, "?", 1, true) and "&" or "?"
	return url .. text .. table.concat(texts, "&")
end

local function webDestination(url: string, shouldExpose: boolean) -- 8 equivalent calls inferred from this helper
	return {
		kind = "web",
		url = url,
		shouldExpose = shouldExpose,
	}
end

local function fallbackWebUrl(p) -- 1 equivalent call inferred from this helper
	return buildUrl("upgrades/robux", p)
end

local function resolveDestinationWithWebContext(p)
	if isExcludedRegion() then -- inferred equivalent call
		logBuyRobuxRoutingDecision("controlWeb", "excludedRegion")
		return webDestination(appendRoutingContext(buildUrl("upgrades/robux", p), nil), false) -- inferred equivalent call
	end

	if not FFlagBypassBuyRobuxSduiSupportForWebRouting and not isSduiBuyRobuxSupported() then
		logBuyRobuxRoutingDecision("controlWeb", "sduiNotSupported")
		return webDestination(appendRoutingContext(buildUrl("upgrades/robux", p), nil), false) -- inferred equivalent call
	end

	if FFlagEnableBuyRobuxSdui then
		logBuyRobuxRoutingDecision("nativeSdui", "experimentArm")
		return {
			kind = "native",
			shouldExpose = FFlagBuyRobuxLatencyIxpEnabled,
		}
	end

	if FFlagEnableBuyRobuxNextJS then
		logBuyRobuxRoutingDecision("nextJsWeb", "experimentArm")

		return webDestination( -- inferred equivalent call
			appendRoutingContext(buildUrl("upgrades/robux/v2", p), "nextjs"),
			FFlagBuyRobuxLatencyIxpEnabled
		)
	end

	logBuyRobuxRoutingDecision("controlWeb", "experimentArm")

	return webDestination( -- inferred equivalent call
		appendRoutingContext(buildUrl("upgrades/robux", p), "control"),
		FFlagBuyRobuxLatencyIxpEnabled
	)
end

local function resolveDestination(p)
	local url = fallbackWebUrl(p) -- inferred equivalent call
	if isExcludedRegion() then -- inferred equivalent call
		logBuyRobuxRoutingDecision("controlWeb", "excludedRegion")
		return webDestination(url, false) -- inferred equivalent call
	elseif not FFlagBypassBuyRobuxSduiSupportForWebRouting and not isSduiBuyRobuxSupported() then
		logBuyRobuxRoutingDecision("controlWeb", "sduiNotSupported")
		return webDestination(url, false) -- inferred equivalent call
	elseif FFlagEnableBuyRobuxSdui then
		logBuyRobuxRoutingDecision("nativeSdui", "experimentArm")
		return {
			kind = "native",
			shouldExpose = FFlagBuyRobuxLatencyIxpEnabled,
		}
	end

	if FFlagEnableBuyRobuxNextJS then
		logBuyRobuxRoutingDecision("nextJsWeb", "experimentArm")
		return webDestination(buildUrl("upgrades/robux/v2", p), FFlagBuyRobuxLatencyIxpEnabled) -- inferred equivalent call
	end

	logBuyRobuxRoutingDecision("controlWeb", "experimentArm")
	return webDestination(url, FFlagBuyRobuxLatencyIxpEnabled) -- inferred equivalent call
end

local function logExposure(destination) -- 1 equivalent call inferred from this helper
	if destination.shouldExpose and FStringPaymentsBuyRobuxLayer ~= "" then
		IXPServiceWrapper:LogFlagLinkedUserLayerExposure(FStringPaymentsBuyRobuxLayer)
	end
end

local resolveDestination2 =
	if FFlagBuyRobuxRoutingAppendWebContext then resolveDestinationWithWebContext else resolveDestination

local function resolveAndLogDestination(p)
	local destination
	if FFlagBuyRobuxRoutingAppendWebContext then
		destination = resolveDestination2(p)
	else
		destination = resolveDestination(p)
	end
	logExposure(destination) -- inferred equivalent call
	return destination
end

return {
	fallbackWebUrl = fallbackWebUrl,
	resolveDestination = resolveDestination2,
	logExposure = logExposure,
	resolveAndLogDestination = resolveAndLogDestination,
}