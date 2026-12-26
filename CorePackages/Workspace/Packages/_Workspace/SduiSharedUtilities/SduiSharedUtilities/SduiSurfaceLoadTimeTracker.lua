local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")
local parent = SduiSharedUtilities.Parent

local SduiLoadTimer = require(SduiSharedUtilities.SduiLoadTimer)
local TimeToInteractiveTracker = require(parent.TimeToInteractiveTracker).TimeToInteractiveTracker
local SduiPageAnalytics = require(SduiSharedUtilities.SduiPageAnalytics)
local SduiCoreSystem = require(parent.SduiCoreSystem)
local getSduiClientPageScope = SduiCoreSystem.getSduiClientPageScope
local FFlagEDPTTIParityDefinitions = require(parent.SharedFlags).FFlagEDPTTIParityDefinitions

local Milestone = TimeToInteractiveTracker.Milestone

local function createLoadTimerWithSurfaceLoadTime(p: string, data, callback)
	local eventName = data.eventName
	local manualSurfaceReady = data.manualSurfaceReady == true

	local manualFunctionallyReady = FFlagEDPTTIParityDefinitions and data.manualFunctionallyReady == true
	local loadTimer = SduiLoadTimer.createLoadTimer(p, callback)

	local flag = false
	local set = {}

	local function trackOnce(key: string) -- 8 equivalent calls inferred from this helper
		if not set[key] then
			set[key] = true
			TimeToInteractiveTracker.trackMilestone(eventName, key)
		end
	end

	local function trackSurfaceReady(p) -- 1 equivalent call inferred from this helper
		if set[Milestone.SurfaceReady] then
			return
		end
		if p then
			TimeToInteractiveTracker.updateMetadata(eventName, p)
		end
		trackOnce(Milestone.SurfaceReady) -- inferred equivalent call
		TimeToInteractiveTracker.trackEnd(eventName)
	end

	local function ensureStarted() -- 4 equivalent calls inferred from this helper
		if not flag then
			flag = true
			TimeToInteractiveTracker.trackStart(eventName, true)
			if data.metadata then
				TimeToInteractiveTracker.updateMetadata(eventName, data.metadata)
			end
		end
	end

	local logUiRequestSent = loadTimer.logUiRequestSent
	function loadTimer.logUiRequestSent()
		logUiRequestSent()
		ensureStarted() -- inferred equivalent call
		trackOnce(Milestone.PrimaryDataStarted.Name) -- inferred equivalent call
	end

	local logUiRequestQueued = loadTimer.logUiRequestQueued
	function loadTimer.logUiRequestQueued()
		logUiRequestQueued()
		ensureStarted() -- inferred equivalent call
	end

	local logResponseDecodeBegin = loadTimer.logResponseDecodeBegin
	function loadTimer.logResponseDecodeBegin()
		logResponseDecodeBegin()
		trackOnce(Milestone.PrimaryDataReady.Name) -- inferred equivalent call
		trackOnce(Milestone.DataProcessingStarted.Name) -- inferred equivalent call
	end

	local logComponentMounted = loadTimer.logComponentMounted
	function loadTimer.logComponentMounted()
		logComponentMounted()
		trackOnce(Milestone.SurfaceMounted) -- inferred equivalent call
	end

	local logComponentReady = loadTimer.logComponentReady
	function loadTimer.logComponentReady()
		trackOnce(Milestone.DataProcessingCompleted.Name) -- inferred equivalent call
		logComponentReady()
		if not manualFunctionallyReady then
			trackOnce(Milestone.FunctionallyReady) -- inferred equivalent call
		end
		if not manualSurfaceReady then
			trackSurfaceReady() -- inferred equivalent call
		end
	end

	function loadTimer.logRenderStarted()
		ensureStarted() -- inferred equivalent call
		trackOnce(Milestone.RenderStarted) -- inferred equivalent call
	end

	loadTimer.trackOnce = trackOnce
	loadTimer.trackSurfaceReady = trackSurfaceReady
	loadTimer.surfaceLoadTimeEventName = eventName
	getSduiClientPageScope(p).set("__sduiSurfaceLoadTimeTracker", loadTimer)

	if FFlagEDPTTIParityDefinitions and data.startImmediately == true then
		ensureStarted() -- inferred equivalent call
	end

	return loadTimer
end

return {
	createLoadTimerWithSurfaceLoadTime = createLoadTimerWithSurfaceLoadTime,
	SURFACE_LOAD_TIME_PAGE_SCOPE_KEY = "__sduiSurfaceLoadTimeTracker",
}