local GameDetail = script:FindFirstAncestor("GameDetail")
local parent = GameDetail.Parent

local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local SduiSurfaceLoadTimeTracker = SduiSharedUtilities.SduiSurfaceLoadTimeTracker
local TimeToInteractiveTracker = require(parent.TimeToInteractiveTracker).TimeToInteractiveTracker

local GameDetailTelemetry = require(parent.GameDetailTelemetry)
local EDPTTIConstants = GameDetailTelemetry.EDPTTIConstants

local EDP_TTI_EVENT_NAME = EDPTTIConstants.EDP_TTI_EVENT_NAME
local FIRST_MEDIA_RESOLVED = EDPTTIConstants.EDP_MILESTONE.FIRST_MEDIA_RESOLVED

local function createExperienceDetailsPageTimer(p: string, metadata)
	local loadTimerWithSurfaceLoadTime = SduiSurfaceLoadTimeTracker.createLoadTimerWithSurfaceLoadTime(p, {
		eventName = EDP_TTI_EVENT_NAME,
		metadata = metadata,
		manualSurfaceReady = true,
		manualFunctionallyReady = true,
		startImmediately = true,
	})

	local flag = false
	local done = false
	local flag2 = false
	local v

	local trackSurfaceReady = loadTimerWithSurfaceLoadTime.trackSurfaceReady
	local function finishSurfaceReady() -- 2 equivalent calls inferred from this helper
		trackSurfaceReady(v)
	end

	function loadTimerWithSurfaceLoadTime.trackSurfaceReady(p)
		if not flag then
			flag = true
			local mediaFound = if p then p.mediaFound else nil
			local id = mediaFound == true and "success" or mediaFound == false and "failed" or "unknown"
			TimeToInteractiveTracker.trackMilestone(EDP_TTI_EVENT_NAME, FIRST_MEDIA_RESOLVED, {
				id = id,
			})
		end
		if done then
			return
		end
		done = true
		v = p
		if flag2 then
			finishSurfaceReady() -- inferred equivalent call
		end
	end

	function loadTimerWithSurfaceLoadTime.markPlayButtonReady()
		if flag2 then
			return
		end
		flag2 = true
		if done then
			finishSurfaceReady() -- inferred equivalent call
		end
	end

	return loadTimerWithSurfaceLoadTime
end

return createExperienceDetailsPageTimer