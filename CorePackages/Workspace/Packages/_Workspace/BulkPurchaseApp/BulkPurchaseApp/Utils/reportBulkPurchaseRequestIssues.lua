local parent = script:FindFirstAncestor("BulkPurchaseApp").Parent
local default = require(parent.LoggingProtocol).default
local AvatarExperienceAnalytics = require(parent.AvatarExperienceAnalytics)

local BulkPurchaseMissingPurchaseOptionsCounter = AvatarExperienceAnalytics.Events.BulkPurchaseMissingPurchaseOptionsCounter

local function reportMissingPurchaseOptions(items)
	for _, item in items do
		local purchaseOptions = item.purchaseOptions
		if purchaseOptions == nil or #purchaseOptions == 0 then
			default:logRobloxTelemetryCounter(BulkPurchaseMissingPurchaseOptionsCounter, 1, {})
			return
		end
	end
end

local function reportBulkPurchaseRequestIssues(items)
	if items == nil then
		return
	end
	reportMissingPurchaseOptions(items)
end

return reportBulkPurchaseRequestIssues