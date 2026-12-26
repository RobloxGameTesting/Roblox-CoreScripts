local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent
local PurchasePromptLite = require(parent.PurchasePromptLite)
local Enums = require(parent.PurchasePromptLite).Enums
local types = require(PurchasePrompt.types)
local getTTIEventName = PurchasePromptLite.getTTIEventName
local IntervalPerformanceTracker = require(parent.IntervalPerformanceTracker).IntervalPerformanceTracker
local TimeToInteractiveTracker = require(parent.TimeToInteractiveTracker).TimeToInteractiveTracker

local Constants = require(PurchasePrompt.Misc.Constants)
local defineFastInt = game:DefineFastInt("ProductPurchaseContainerFPSDuration", 2)
local SharedFlags = require(parent.SharedFlags)
local FIntTTIUnifiedPurchaseSamplingRate = SharedFlags.FIntTTIUnifiedPurchaseSamplingRate
local FFlagEnableEdpPreviewPurchaseSurface = SharedFlags.FFlagEnableEdpPreviewPurchaseSurface
local FFlagEnableExperienceStorePurchaseSurface = SharedFlags.FFlagEnableExperienceStorePurchaseSurface
local FFlagEnableInExperiencePurchaseModalMetrics = require(PurchasePrompt.Flags.FFlagEnableInExperiencePurchaseModalMetrics)

local set = {
	[Enums.ProductPurchaseSurface.Catalog] = true,
	[Enums.ProductPurchaseSurface.EDP] = true,
}

if FFlagEnableInExperiencePurchaseModalMetrics then
	set[Enums.ProductPurchaseSurface.InExperience] = true
end

if FFlagEnableEdpPreviewPurchaseSurface then
	set[Enums.ProductPurchaseSurface.EDPPreview] = true
end

if FFlagEnableExperienceStorePurchaseSurface then
	set[Enums.ProductPurchaseSurface.ExperienceStore] = true
end

function emitPerformanceMetrics(p: string, key)
	if key ~= nil and set[key] then
		emitFPSMetrics(p, key)
		emitTTIMetrics(key)
	end
end

function emitFPSMetrics(p: string, key)
	IntervalPerformanceTracker:startTracking(
		Constants.PerformanceMetrics.Prefix.UnifiedPurchaseModal .. "_" .. p .. "_" .. key,
		defineFastInt,
		nil,
		true,
		true
	)

	IntervalPerformanceTracker:startTracking(
		Constants.PerformanceMetrics.Prefix.PurchaseModal .. "_" .. p .. "_" .. key,
		defineFastInt,
		nil,
		true,
		true
	)
end

function emitTTIMetrics(key)
	local ttiEventName = getTTIEventName(key)
	TimeToInteractiveTracker.trackEnd(ttiEventName, {
		samplingRateOverride = FIntTTIUnifiedPurchaseSamplingRate,
	})
end

return emitPerformanceMetrics