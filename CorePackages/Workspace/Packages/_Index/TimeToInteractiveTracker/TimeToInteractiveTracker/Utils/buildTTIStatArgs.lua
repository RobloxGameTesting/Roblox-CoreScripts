local TimeToInteractiveTracker = script:FindFirstAncestor("TimeToInteractiveTracker")

local types = require(TimeToInteractiveTracker.Stores.types)

local mergeTTIEventMetadata = require(TimeToInteractiveTracker.Utils.mergeTTIEventMetadata)
local getMemoryMb = require(TimeToInteractiveTracker.Utils.getMemoryMb)
local FFlagTTITrackerMemoryTracking = require(TimeToInteractiveTracker.Utils.FFlagTTITrackerMemoryTracking)

local function buildTTIStatArgs(data, endTime: number)
	local deltaMs = (endTime - data.startTime) * 1000
	local memoryMb = if FFlagTTITrackerMemoryTracking then getMemoryMb() else nil
	return {
		statName = data.statName,
		deltaMs = deltaMs,
		metaData = mergeTTIEventMetadata(data.metaData, {
			startTime = data.startTime,
			endTime = endTime,
			deltaMs = deltaMs,
		}),
		samplingRateOverride = data.samplingRateOverride,
		milestones = data.milestones,
		playSessionId = data.playSessionId,
		universeId = data.universeId,
		totalMemoryMB = if memoryMb then memoryMb.totalMemoryMB else nil,
		luaHeapMB = if memoryMb then memoryMb.luaHeapMB else nil,
	}
end

return buildTTIStatArgs