local TimeToInteractiveTracker = script:FindFirstAncestor("TimeToInteractiveTracker")
local parent = TimeToInteractiveTracker.Parent

local Signals = require(parent.Signals)
local createSignal = Signals.createSignal

local FFlagEnableTTIRecordWebViewMilestones = require(parent.SharedFlags).FFlagEnableTTIRecordWebViewMilestones
local FFlagLuaAppNavTTIMeasurementV2 = require(parent.SharedFlags).FFlagLuaAppNavTTIMeasurementV2
local FFlagTTITrackerDropEventsOnAppHide = require(TimeToInteractiveTracker.Utils.FFlagTTITrackerDropEventsOnAppHide)
local getAppLifecycleObserverService = require(TimeToInteractiveTracker.Utils.getAppLifecycleObserverService)
local FFlagTTITrackerDropEventsOnJoinAttempt = require(TimeToInteractiveTracker.Utils.FFlagTTITrackerDropEventsOnJoinAttempt)
local getOnNewJoinAttempt = require(TimeToInteractiveTracker.Utils.getOnNewJoinAttempt)

local updateTTIEventMetadata = require(script.Parent.Actions.updateTTIEventMetadata)
local trackTTIEventStart = require(script.Parent.Actions.trackTTIEventStart)
local trackTTIEventEnd = require(script.Parent.Actions.trackTTIEventEnd)
local trackMilestone = require(script.Parent.Actions.trackMilestone)
local trackSubphase = require(script.Parent.Actions.trackSubphase)
local trackRequest = require(script.Parent.Actions.trackRequest)
local recordWebViewMilestones = require(script.Parent.Actions.recordWebViewMilestones)
local resetTTIEvent = require(script.Parent.Actions.resetTTIEvent)
local destroyTTIEvent = require(script.Parent.Actions.destroyTTIEvent)
local dropInFlightTTIEvents = require(script.Parent.Actions.dropInFlightTTIEvents)
local discardOlderNavigationStarts = require(script.Parent.Actions.discardOlderNavigationStarts)

local logTTIDiscard = require(TimeToInteractiveTracker.Utils.logTTIDiscard)
local hasNavigationCommitted = require(TimeToInteractiveTracker.Utils.hasNavigationCommitted)
local constants = require(TimeToInteractiveTracker.Milestones.constants)
local navigationEventPrefix = require(TimeToInteractiveTracker.Utils.navigationEventPrefix)
local useTTIRenderAndMountedTracking = require(TimeToInteractiveTracker.Hooks.useTTIRenderAndMountedTracking)

local types = require(script.Parent.types)

return function()
	local signal, setEvents = createSignal({})

	local v = {}
	local trackEnd, trackEndAtNextFrame = trackTTIEventEnd(setEvents, v)

	if FFlagTTITrackerDropEventsOnAppHide then
		local appLifecycleObserverService = getAppLifecycleObserverService()
		if FFlagLuaAppNavTTIMeasurementV2 and appLifecycleObserverService then
			local fn = dropInFlightTTIEvents(setEvents)
			appLifecycleObserverService.OnHide:Connect(function()
				local result = signal(false)
				for _, v in fn() do
					if hasNavigationCommitted(result[v]) then
						logTTIDiscard(v, "backgrounded")
					end
				end
			end)
		elseif appLifecycleObserverService then
			appLifecycleObserverService.OnHide:Connect(dropInFlightTTIEvents(setEvents))
		end
	end

	if FFlagTTITrackerDropEventsOnJoinAttempt then
		local result = getOnNewJoinAttempt()
		if FFlagLuaAppNavTTIMeasurementV2 and result then
			local fn = dropInFlightTTIEvents(setEvents)
			result:Connect(function()
				local result = signal(false)
				for _, v in fn() do
					if hasNavigationCommitted(result[v]) then
						logTTIDiscard(v, "joinAttempt")
					end
				end
			end)
		elseif result then
			result:Connect(dropInFlightTTIEvents(setEvents))
		end
	end

	return {
		getEvents = signal,
		setEvents = setEvents,
		updateMetadata = updateTTIEventMetadata(setEvents),
		trackStart = trackTTIEventStart(setEvents, v),
		trackEnd = trackEnd,
		trackEndAtNextFrame = trackEndAtNextFrame,
		trackMilestone = trackMilestone(signal, setEvents),
		trackSubphase = trackSubphase(signal, setEvents),
		trackRequest = trackRequest(signal, setEvents),
		recordWebViewMilestones =
			if FFlagEnableTTIRecordWebViewMilestones then recordWebViewMilestones(signal, setEvents) else nil,

		resetEvent = resetTTIEvent(setEvents),
		destroyEvent = destroyTTIEvent(setEvents),
		discardOlderNavigationStarts = discardOlderNavigationStarts(setEvents, v),
		Milestone = constants,
		NAVIGATION_EVENT_PREFIX = navigationEventPrefix,
		Hooks = {
			useTTIRenderAndMountedTracking = useTTIRenderAndMountedTracking(trackMilestone(signal, setEvents)),
		},
	}
end