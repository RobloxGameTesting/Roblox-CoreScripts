local AvatarExperienceAnalytics = script:FindFirstAncestor("AvatarExperienceAnalytics")

local open3DFullView = require(AvatarExperienceAnalytics.open3DFullView)
local close3DFullView = require(AvatarExperienceAnalytics.close3DFullView)

local AnalyticsService = require(AvatarExperienceAnalytics.AnalyticsService)

local reportAvatarEventCounterV1 = require(AvatarExperienceAnalytics.reportAvatarEventCounterV1)
local Constants = require(AvatarExperienceAnalytics.Constants)

local AvatarExperienceAnalyticsService = {}

local currentFunctions

function AvatarExperienceAnalyticsService:get()
	if currentFunctions then
		return currentFunctions
	end

	local AnalyticsService2 = AnalyticsService
	local functions = {}

	function functions.open3DFullView(p)
		open3DFullView(AnalyticsService2.EventStream, p)
	end

	function functions.close3DFullView(p)
		close3DFullView(AnalyticsService2.EventStream, p)
	end

	function functions.toggleCameraInEditorAndShop(flag, pageName)
		local actionName = flag and "Button Enabled" or "Button Disabled"
		AnalyticsService2.EventStream:sendTelemetryEvent(
			"CameraInEditorAndCatalogButton",
			"CameraInEditorAndCatalogButton_Toggle",
			{
				actionName = actionName,
				pageName = pageName,
			}
		)
		reportAvatarEventCounterV1(
			if flag then Constants.AVATAR_EVENT_COUNTER_NAME.AXCameraEnabled else Constants.AVATAR_EVENT_COUNTER_NAME.AXCameraDisabled
		)
	end

	currentFunctions = functions
	return functions
end

return AvatarExperienceAnalyticsService