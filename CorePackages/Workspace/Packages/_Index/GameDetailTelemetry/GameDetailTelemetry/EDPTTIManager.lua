local GameDetailTelemetry = script:FindFirstAncestor("GameDetailTelemetry")
local parent = GameDetailTelemetry.Parent

local TimeToInteractiveTracker = require(parent.TimeToInteractiveTracker).TimeToInteractiveTracker
local Milestone = TimeToInteractiveTracker.Milestone
local PageGate = require(parent.PageGate)
local FFlagEnablePLTPrefetchCallbacks = PageGate.FFlagEnablePLTPrefetchCallbacks

local EDPTTIConstants = require(script.Parent.EDPTTIConstants)

local defineFastFlag = game:DefineFastFlag("EnableEDPTTIManagerColdWarmDetection", false)

local EDP_TTI_EVENT_NAME = EDPTTIConstants.EDP_TTI_EVENT_NAME
local FIRST_MEDIA_RESOLVED = EDPTTIConstants.EDP_MILESTONE.FIRST_MEDIA_RESOLVED

local flag = false
local flag2 = false
local flag3 = false

local EDPTTIManager = {}

function EDPTTIManager.startTracking(page: string)
	flag = false
	flag2 = false
	flag3 = false

	local events = TimeToInteractiveTracker.getEvents(false)
	local event = events[EDP_TTI_EVENT_NAME]
	if not event or not event.startTime then
		TimeToInteractiveTracker.trackStart(
			EDP_TTI_EVENT_NAME,
			if defineFastFlag then true else nil
		)
		TimeToInteractiveTracker.updateMetadata(EDP_TTI_EVENT_NAME, { page = page })
	end
end

function EDPTTIManager.restartTracking(page: string)
	flag = false
	flag2 = false
	flag3 = false

	TimeToInteractiveTracker.trackStart(
		EDP_TTI_EVENT_NAME,
		if defineFastFlag then true else nil
	)
	TimeToInteractiveTracker.updateMetadata(EDP_TTI_EVENT_NAME, { page = page })
end

function EDPTTIManager.setImplementation(category: string)
	TimeToInteractiveTracker.updateMetadata(EDP_TTI_EVENT_NAME, { category = category })
end

function EDPTTIManager.trackFunctionallyReady()
	if flag then
		return
	end
	flag = true

	if TimeToInteractiveTracker.trackMilestone then
		TimeToInteractiveTracker.trackMilestone(EDP_TTI_EVENT_NAME, Milestone.FunctionallyReady)
	end
	if FFlagEnablePLTPrefetchCallbacks then
		PageGate.signal(PageGate.Page.ExperienceDetail, PageGate.Milestone.FunctionallyReady)
	end
end

function EDPTTIManager.trackFirstMediaResolved(id: string)
	if flag3 then
		return
	end
	flag3 = true

	if TimeToInteractiveTracker.trackMilestone then
		TimeToInteractiveTracker.trackMilestone(EDP_TTI_EVENT_NAME, FIRST_MEDIA_RESOLVED, { id = id })
	end
end

function EDPTTIManager.trackSurfaceReady(p)
	if flag2 then
		return
	end
	flag2 = true

	if p then
		TimeToInteractiveTracker.updateMetadata(EDP_TTI_EVENT_NAME, p)
	end

	if TimeToInteractiveTracker.trackMilestone then
		TimeToInteractiveTracker.trackMilestone(EDP_TTI_EVENT_NAME, Milestone.SurfaceReady)
	end
	TimeToInteractiveTracker.trackEnd(EDP_TTI_EVENT_NAME)
end

return EDPTTIManager