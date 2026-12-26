local TelemetryService = game:GetService("TelemetryService")

local parent = script.Parent

local types = require(parent.types)

local throttlingPercentage = game:DefineFastInt("LuaAppInterstitialAdPlayerEventThrottleHundredthsPercent", 0)

local standardizedFields = {
	Enum.TelemetryStandardizedField.AddOsInfo,
	Enum.TelemetryStandardizedField.AddSessionInfo,
}

local dict = {
	chip = "Chip",
	menu = "Menu",
	end_card = "EndCard",
}

local function config(eventName: string, description: string)
	return {
		eventName = eventName,
		backends = { "EventIngest" },
		throttlingPercentage = throttlingPercentage,
		lastUpdated = { 26, 12, 10 },
		description = description,
	}
end

local config2 = config("InterstitialAdShown", "An interstitial ad's first frame showed.")
local config3 = config("InterstitialAdClosed", "An interstitial ad ended, and why.")
local config4 = config("InterstitialAdSkip", "Skip (or the end card's Play) showed or was tapped.")
local config5 = config("InterstitialAdBack", "Back showed, hid or was tapped.")
local config6 = config("InterstitialAdPause", "The user paused or resumed the ad.")
local config7 = config("InterstitialAdMute", "The user muted or unmuted the ad.")
local config8 = config("InterstitialAdOverflowMenu", "The menu opened or was dismissed.")
local config9 = config("InterstitialAdWhyThisAd", "Why this ad opened or closed.")
local config10 = config("InterstitialAdLearnMore", "The user opened Why this ad's Learn more.")
local config11 = config("InterstitialAdReportAd", "Report ad opened, was filed or closed.")
local config12 = config("InterstitialAdPlusUpsell", "The Plus upsell showed, opened or closed.")
local config13 = config("InterstitialAdClickout", "The click-out browser opened or closed.")
local config14 = config("InterstitialAdEndCard", "The end card showed.")
local config15 = config("InterstitialAdAppBackgrounded", "The app went to the background during the ad.")
local config16 = config("InterstitialAdAppForegrounded", "The app came back during the ad.")

local InterstitialAdPlayerTelemetry = {}

local function sharedFields(p, data)
	local v = {}
	v.playSessionId = data.playSessionId
	v.creativeAssetId = p.creativeAssetId
	v.universeId = string.format("%d", data.universeId)
	v.placeId = string.format("%d", data.placeId)
	v.clientEventTimestampMs = DateTime.now().UnixTimestampMillis
	return v
end

local function send(p, p2, data, callback) -- 15 equivalent calls inferred from this helper
	local success, result = pcall(function()
		local customFields = sharedFields(p2, data)
		if callback then
			callback(customFields)
		end
		TelemetryService:LogEvent(p, { standardizedFields = standardizedFields, customFields = customFields })
	end)
	if not success then
		warn(`InterstitialAdPlayer: couldn't send {p.eventName}: {result}`)
	end
end

function InterstitialAdPlayerTelemetry.logShown(p, data)
	send(config2, p, data) -- inferred equivalent call
end

local dict2 = {
	skip = "Skip",
	join_experience = "EndCardPlay",
	close_button = "CloseButton",
	system_back = "SystemBack",
	completed_auto_close = "AutoJoin",
	plus_subscribed = "PlusSubscribed",
	error = "Error",
}

function InterstitialAdPlayerTelemetry.logClosed(p, data, key: string?)
	send(config3, p, data, function(state) -- inferred equivalent call
		state.closeReason = if key then dict2[key] else nil
		state.encryptedAdTrackingData = p.trackingData.encryptedAdTrackingData
		state.encryptionMetadata = p.trackingData.encryptionMetadata
	end)
end

function InterstitialAdPlayerTelemetry.logSkip(p, data, action: string)
	send(config4, p, data, function(p) -- inferred equivalent call
		p.action = action
	end)
end

function InterstitialAdPlayerTelemetry.logBack(p, data, action: string)
	send(config5, p, data, function(p) -- inferred equivalent call
		p.action = action
	end)
end

function InterstitialAdPlayerTelemetry.logPause(p, data, toggleOn: boolean)
	send(config6, p, data, function(state) -- inferred equivalent call
		state.action = "Clicked"
		state.toggleOn = toggleOn
	end)
end

function InterstitialAdPlayerTelemetry.logMute(p, data, toggleOn: boolean)
	send(config7, p, data, function(state) -- inferred equivalent call
		state.action = "Clicked"
		state.toggleOn = toggleOn
	end)
end

function InterstitialAdPlayerTelemetry.logOverflowMenu(p, data, action: string)
	send(config8, p, data, function(p) -- inferred equivalent call
		p.action = action
	end)
end

function InterstitialAdPlayerTelemetry.logWhyThisAd(p, data, action: string)
	send(config9, p, data, function(p) -- inferred equivalent call
		p.action = action
	end)
end

function InterstitialAdPlayerTelemetry.logLearnMore(p, data)
	send(config10, p, data, function(p) -- inferred equivalent call
		p.action = "Clicked"
	end)
end

function InterstitialAdPlayerTelemetry.logReportAd(p, data, action: string)
	send(config11, p, data, function(p) -- inferred equivalent call
		p.action = action
	end)
end

function InterstitialAdPlayerTelemetry.logPlusUpsell(p, data, action: string, key: string?)
	send(config12, p, data, function(state) -- inferred equivalent call
		state.action = action
		state.upsellSource = if key then dict[key] else nil
	end)
end

function InterstitialAdPlayerTelemetry.logClickout(p, data, action: string)
	send(config13, p, data, function(p) -- inferred equivalent call
		p.action = action
	end)
end

function InterstitialAdPlayerTelemetry.logEndCard(p, data)
	send(config14, p, data, function(p) -- inferred equivalent call
		p.action = "Shown"
	end)
end

function InterstitialAdPlayerTelemetry.logAppBackgrounded(p, data)
	send(config15, p, data) -- inferred equivalent call
end

function InterstitialAdPlayerTelemetry.logAppForegrounded(p, data)
	send(config16, p, data) -- inferred equivalent call
end

return InterstitialAdPlayerTelemetry