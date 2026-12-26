local IntervalPerformanceTracker = script:FindFirstAncestor("IntervalPerformanceTracker")
local parent = IntervalPerformanceTracker.Parent

local ScrollIntervalTracker = require(parent.ScrollIntervalTracker)
local IntervalPerformanceTracker2 = require(script.Parent.IntervalPerformanceTracker)

local defineFastFlag = game:DefineFastFlag("IntervalPerformanceTrackerPerIntervalSampleRate", false)

local FFlagAXIntervalPerformanceTrackerScrollLengthVelocityLabels = require(parent.SharedFlags).FFlagAXIntervalPerformanceTrackerScrollLengthVelocityLabels
game:DefineFastInt("ScrollIntervalPerformanceTrackerSampleRate", 1000)

local list = {
	"duration",
	"averageFPS",
	"framesCount",
	"longestFrameTime",
	"frameTimeAvgMs",
	"frameTimeStdDevMs",
	"frameTimeDistributionMs",
	"frameBuckets",

	"rawFrameTimesMs",
	"rawScrollPositionSamplesCsv",
}

local function createScrollIntervalPerformanceTracker(p: string, p2, p3, data)
	local v = if data and data.metricsToTrack then data.metricsToTrack else list
	local v2 = not data or data.countersEnabled == nil or data.countersEnabled
	local v3 = not data or data.eventStreamEnabled == nil or data.eventStreamEnabled

	local scrollOptions = if data then data.scrollOptions else nil
	if FFlagAXIntervalPerformanceTrackerScrollLengthVelocityLabels and v2 then
		local clone = table.clone(scrollOptions or {})
		clone.trackMotion = true
		scrollOptions = clone
	end
	local v4 = not data or data.trackScrollType == nil or data.trackScrollType
	local extraFields = if data then data.extraFields else nil

	local flag = false

	local function buildExtraFields() -- 1 equivalent call inferred from this helper
		local scroll_type = flag and "warm" or "cold"

		if not v4 then
			return extraFields
		end

		local extraFields2 = {}
		if extraFields then
			for k, extraField in extraFields do
				extraFields2[k] = extraField
			end
		end
		extraFields2.scroll_type = scroll_type
		return extraFields2
	end

	local function tryStart(_): boolean
		IntervalPerformanceTracker2:startTracking(
			p,
			nil,
			v,
			v2,
			v3,
			buildExtraFields(), -- inferred equivalent call
			p2,
			if defineFastFlag then game:GetFastInt("ScrollIntervalPerformanceTrackerSampleRate") else nil
		)

		flag = true
		return true
	end

	local function finish(_, err)
		IntervalPerformanceTracker2:stopAndLogTracking(p, err)
	end

	return ScrollIntervalTracker.createScrollIntervalTracker(tryStart, finish, p2, p3, scrollOptions)
end

return createScrollIntervalPerformanceTracker