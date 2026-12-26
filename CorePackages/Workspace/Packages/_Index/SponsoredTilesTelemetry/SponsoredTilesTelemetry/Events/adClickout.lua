local TelemetryService = game:GetService("TelemetryService")
local SponsoredTilesTelemetry = script:FindFirstAncestor("SponsoredTilesTelemetry")
local parent = SponsoredTilesTelemetry.Parent

local getPlatformTarget = require(parent.Analytics).getPlatformTarget
local t = require(parent.t)
local DiscoveryEventErrorLogger = require(parent.DiscoveryUtils).DiscoveryEventErrorLogger

local v = {
	eventName = "adClickout",
	backends = { "EventIngest" },
	throttlingPercentage = game:DefineFastInt("LuaAppAdClickoutEventThrottlingHundredthsPercent", 10000),

	lastUpdated = { 26, 10, 19 },
	description = "Fires when the user activates a sponsored ad clickout CTA",
	links = "https://github.rbx.com/Roblox/proto-schemas/blob/master/production/eventstream/ads/ads_clickout_event.proto",
}

local strictInterface = t.strictInterface({
	encryptedTrackingData = t.string,
	tileType = t.string,
	clickoutUrl = t.string,
})

return function(encryptedTrackingData: string, tileType: string, clickoutUrl: string)
	local customFields = {
		encryptedTrackingData = encryptedTrackingData,
		tileType = tileType,
		clickoutUrl = clickoutUrl,
	}

	local success, result = strictInterface(customFields)
	if not success then
		DiscoveryEventErrorLogger.reportError("AdClickoutInvalidInterface", result)
	end

	TelemetryService:LogEvent(v, {
		standardizedFields = {
			Enum.TelemetryStandardizedField.AddSessionInfo,
			Enum.TelemetryStandardizedField.AddOsInfo,
		},
		customFields = customFields,
		legacyOverrideTargetForEventIngest = getPlatformTarget(),
	})
end