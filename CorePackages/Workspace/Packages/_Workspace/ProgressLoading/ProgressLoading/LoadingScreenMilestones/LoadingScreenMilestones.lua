local ProgressLoading = script:FindFirstAncestor("ProgressLoading")
local parent = ProgressLoading.Parent

local FFlagTTIEventStreamPlaySessionContext = require(parent.SharedFlags).FFlagTTIEventStreamPlaySessionContext

local RbxAnalyticsService = if FFlagTTIEventStreamPlaySessionContext and game:GetEngineFeature("RbxAnalyticsServiceExposePlaySessionId")
	then game:GetService("RbxAnalyticsService")
	else nil

local Constants = require(script.Parent.Constants)
local Types = require(script.Parent.Types)
local LoadingMilestoneTelemetry = require(script.Parent.LoadingMilestoneTelemetry)
local LoadingMilestoneTracker = require(script.Parent.LoadingMilestoneTracker)
local tryMilestoneOperation = require(script.Parent.tryMilestoneOperation)

local AbortReason = Constants.AbortReason
local Outcome = Constants.Outcome
local Milestone = Constants.Milestone

local currentFunctions

local function getTreatmentSubcategory(data) -- 1 equivalent call inferred from this helper
	return (data.host == Constants.Host.DeferredJoin and "DeferredJoin_" or "")
		.. (data.reducedMotion and "ReducedMotion_" or "") .. (data.holdEnabled and "HoldOn" or "HoldOff")
end

local function readPlaySessionContext(data)
	if data.host == Constants.Host.DeferredJoin then
		local destinationUniverseId = data.destinationUniverseId
		return {
			universeId = if destinationUniverseId and destinationUniverseId > 0 then destinationUniverseId else nil,
		}
	end
	local playSessionId
	if RbxAnalyticsService then
		tryMilestoneOperation(function()
			playSessionId = RbxAnalyticsService:GetPlaySessionId()
		end)
	end
	return {
		playSessionId = if playSessionId ~= "" then playSessionId else nil,
		universeId = if game.GameId > 0 then game.GameId else nil,
	}
end

local function start(data)
	if currentFunctions then
		currentFunctions.abort(AbortReason.Replaced)
	end

	local currentTimeToInteractiveTracker
	local functions
	local v
	local set = {}
	local treatmentSubcategory = getTreatmentSubcategory(data) -- inferred equivalent call
	local page = data.page
	local milestoneSessionMetadata = {
		category = Constants.CATEGORY,
		page = page,
		subcategory = treatmentSubcategory,
	}

	local function discard() -- 3 equivalent calls inferred from this helper
		local previousTimeToInteractiveTracker = currentTimeToInteractiveTracker
		currentTimeToInteractiveTracker = nil
		if previousTimeToInteractiveTracker then
			return LoadingMilestoneTracker.discardMilestoneTracker(previousTimeToInteractiveTracker)
		end
		return true
	end

	local function reportOutcome(p) -- 3 equivalent calls inferred from this helper
		LoadingMilestoneTelemetry.countMilestonesOutcome(milestoneSessionMetadata, p)
	end

	local function record(p: string, value) -- 3 equivalent calls inferred from this helper
		local key = if value then p .. "/" .. value else p
		if currentFunctions ~= functions or set[key] then
			return
		end
		set[key] = true
		local currentTimeToInteractiveTracker2 = currentTimeToInteractiveTracker
		if
			currentTimeToInteractiveTracker2
			and not LoadingMilestoneTracker.recordMilestone(currentTimeToInteractiveTracker2, p, value)
		then
			currentFunctions = nil
			discard() -- inferred equivalent call
			reportOutcome(Outcome.InstrumentationError) -- inferred equivalent call
		end
	end

	functions = {
		dismissRequested = function(p)
			if currentFunctions == functions then
				v = v or p
			end
			record(Milestone.DismissRequested, p) -- inferred equivalent call
		end,
		contentVisible = function(p)
			if not set[Milestone.ScreenVisible] or set[Milestone.DismissStarted] then
				return
			end
			record(Milestone.ContentVisible, p) -- inferred equivalent call
		end,
		record = function(p)
			record(p) -- inferred equivalent call
		end,
		complete = function()
			if currentFunctions ~= functions then
				return
			end
			currentFunctions = nil
			local v2 = Outcome.Completed
			local currentTimeToInteractiveTracker2 = currentTimeToInteractiveTracker
			if currentTimeToInteractiveTracker2 then
				local playSessionContext
				if FFlagTTIEventStreamPlaySessionContext then
					playSessionContext = readPlaySessionContext(data)
				end

				local v3, v4, v5 = LoadingMilestoneTracker.completeMilestoneTracker(
					currentTimeToInteractiveTracker2,
					v ~= nil and set[Milestone.DismissStarted] == true,
					v,
					treatmentSubcategory == "HoldOn" and v == Constants.DismissSource.NormalReady,
					playSessionContext
				)
				if v3 and v4 ~= nil and v then
					v3 = LoadingMilestoneTelemetry.reportAddedWait(milestoneSessionMetadata, v4, v)
				end
				if v3 and set[Milestone.ScreenVisible] and set[Milestone.DismissStarted] then
					v3 = LoadingMilestoneTelemetry.reportContentVisibility(
						milestoneSessionMetadata,
						set[Milestone.ContentVisible .. "/" .. Constants.ContentId.Title] == true,
						set[Milestone.ContentVisible .. "/" .. Constants.ContentId.Creator] == true,
						set[Milestone.ContentVisible .. "/" .. Constants.ContentId.Thumbnail] == true
					)
				end
				if v3 and v5 ~= nil then
					v3 = LoadingMilestoneTelemetry.reportHoldGateHit(milestoneSessionMetadata, v5)
				end
				if not v3 then
					discard() -- inferred equivalent call
					v2 = Outcome.InstrumentationError
				end
			end
			currentTimeToInteractiveTracker = nil
			reportOutcome(v2) -- inferred equivalent call
		end,
		abort = function(initializationFailed)
			if currentFunctions ~= functions then
				return
			end
			currentFunctions = nil

			reportOutcome(if discard() then initializationFailed else Outcome.InstrumentationError) -- inferred equivalent call
		end,
	}
	currentFunctions = functions

	local result = false
	local result2 = tryMilestoneOperation(function()
		milestoneSessionMetadata = LoadingMilestoneTelemetry.getMilestoneSessionMetadata(treatmentSubcategory, page)
		if not LoadingMilestoneTelemetry.countMilestonesStarted(milestoneSessionMetadata) then
			return
		end

		local timeToInteractiveTracker = require(parent.TimeToInteractiveTracker).TimeToInteractiveTracker
		currentTimeToInteractiveTracker = timeToInteractiveTracker
		result = LoadingMilestoneTracker.startMilestoneTracker(timeToInteractiveTracker, milestoneSessionMetadata)
	end)
	if not result2 or not result then
		functions.abort(AbortReason.InitializationFailed)
		return nil
	end

	return functions
end

return {
	start = start,
	AbortReason = AbortReason,
	Page = Constants.Page,
	Milestone = Milestone,
	DismissSource = Constants.DismissSource,
}