local Moments = script:FindFirstAncestor("Moments")

local Constants = require(Moments.Constants)
local NavigationDestinationType = require(Moments.Enums.NavigationDestinationType)

local function makeMomentsNavigationFields(data)
	local momentsNavigationFields = {
		client_event_timestamp_ms = data.clientEventTimestampMs,
		feedItemId = data.feedItemId,
		viewId = data.viewId,
		durationSeconds = tostring(data.durationSeconds),
		destinationType = data.destinationType,
	}
	if data.includeRecommendationDetail then
		momentsNavigationFields.impressionType = tostring(1)
		momentsNavigationFields.sourceSurface = Constants.SOURCE_SURFACE
		momentsNavigationFields.itemPosition = tostring(data.itemPosition)
		momentsNavigationFields.tracingId = data.tracingId or ""
	end
	return momentsNavigationFields
end

return makeMomentsNavigationFields