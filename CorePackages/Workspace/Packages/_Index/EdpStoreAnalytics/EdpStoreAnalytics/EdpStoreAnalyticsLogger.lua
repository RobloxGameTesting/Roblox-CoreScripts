local TelemetryService = game:GetService("TelemetryService")
local IXPService = game:GetService("IXPService")

local EdpStoreAnalytics = script:FindFirstAncestor("EdpStoreAnalytics")
local parent = EdpStoreAnalytics.Parent

local AppUserLayers = require(parent.ExperimentLayers).AppUserLayers
local Constants = require(EdpStoreAnalytics.Constants)

local FFlagEnableDynamicEdpStorePreviewExposureLogging = require(EdpStoreAnalytics.Flags.FFlagEnableDynamicEdpStorePreviewExposureLogging)
local FStringEdpStorePreviewIXPLayersCommaSeparated = require(EdpStoreAnalytics.Flags.FStringEdpStorePreviewIXPLayersCommaSeparated)

local throttlingPercentage = game:DefineFastInt("EdpStoreClicksDetectorThrottlingHundredthsPercent", 0)

local throttlingPercentage2 = game:DefineFastInt("EdpStoreImpressionsDetectorThrottlingHundredthsPercent", 0)

local EdpStoreAnalyticsLogger = {}

local function sendLogEvent(customFields)
	local v = {
		eventName = "experienceStoreProducts",
		backends = { "EventIngest" },
		throttlingPercentage = throttlingPercentage,
		lastUpdated = { 25, 10, 23 },
		description = "Event fired from the lua app for click events on the EDP store",
	}

	TelemetryService:LogEvent(v, { customFields = customFields })
end

local function sendImpressionLogEvent(customFields)
	local v = {
		eventName = Constants.ExperienceStoreEventName,
		backends = { "EventIngest" },
		throttlingPercentage = throttlingPercentage2,
		lastUpdated = { 25, 10, 23 },
		description = "Event fired from the lua app for every impression on the EDP store or preview",
	}
	TelemetryService:LogEvent(v, { customFields = customFields })
end

function EdpStoreAnalyticsLogger.logEvent(
	actionType: string,
	productType: string,
	locationType: string?,
	universeId: number?,
	productId: number?,
	itemId: string?,
	_
)
	local customFields = {
		actionType = actionType,
		productType = productType,
		locationType = locationType,
		universeId = universeId,
		productId = productId,
		itemId = itemId,
	}

	sendLogEvent(customFields)
end

function EdpStoreAnalyticsLogger.logImpression(customFields)
	sendImpressionLogEvent(customFields)
end

function EdpStoreAnalyticsLogger.logExperienceStoreExposure()
	if FFlagEnableDynamicEdpStorePreviewExposureLogging then
		for _, text in string.split(FStringEdpStorePreviewIXPLayersCommaSeparated, ",") do
			local result = string.match(text, "^%s*(.-)%s*$")
			if result ~= nil and result ~= "" then
				IXPService:LogUserLayerExposure(result)
			end
		end
		return
	end

	IXPService:LogUserLayerExposure(AppUserLayers.EconomyDeveloperMonetizationEdpVirtualProductsRanking)
end

return EdpStoreAnalyticsLogger