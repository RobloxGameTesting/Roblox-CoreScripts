local ProgressLoading = script:FindFirstAncestor("ProgressLoading")
local parent = ProgressLoading.Parent

local FFlagTTIEventStreamPlaySessionContext = require(parent.SharedFlags).FFlagTTIEventStreamPlaySessionContext

local Types = require(script.Parent.Types)
local Constants = require(script.Parent.Constants)
local tryMilestoneOperation = require(script.Parent.tryMilestoneOperation)
local FIntLoadingScreenMilestonesSampleRate = require(ProgressLoading.Flags.FIntLoadingScreenMilestonesSampleRate)

local function startMilestoneTracker(p, data)
	return tryMilestoneOperation(function()
		p.trackStart(Constants.EVENT_NAME)
		p.updateMetadata(Constants.EVENT_NAME, {
			category = data.category,
			page = data.page,
			subcategory = data.subcategory,
		})
	end)
end

local function recordMilestone(p, p2: string, id)
	return tryMilestoneOperation(function()
		local trackMilestone = p.trackMilestone
		trackMilestone(Constants.EVENT_NAME, p2, if id then { id = id } else nil)
	end)
end

local function getAddedWait(p)
	local event = p.getEvents(false)[Constants.EVENT_NAME]
	local deltaMs
	local milestoneDeltaMs
	if event and event.milestones then
		for _, milestone in event.milestones do
			local name = milestone.name
			if name == Constants.Milestone.DismissRequested and deltaMs == nil then
				deltaMs = milestone.deltaMs
			elseif name == Constants.Milestone.DismissStarted then
				milestoneDeltaMs = milestone.deltaMs
			end
		end
	end
	return if deltaMs and milestoneDeltaMs and deltaMs <= milestoneDeltaMs then milestoneDeltaMs - deltaMs else nil
end

local function getHoldGateHit(p): boolean?
	local event = p.getEvents(false)[Constants.EVENT_NAME]
	local deltaMs
	local milestoneDeltaMs
	if event and event.milestones then
		for _, milestone in event.milestones do
			local name = milestone.name

			if
				name == Constants.Milestone.DismissRequested
				and milestone.id == Constants.DismissSource.NormalReady
				and deltaMs == nil
			then
				deltaMs = milestone.deltaMs
			elseif name == Constants.Milestone.DismissGateReleased and milestoneDeltaMs == nil then
				milestoneDeltaMs = milestone.deltaMs
			end
		end
	end
	return if deltaMs ~= nil and milestoneDeltaMs ~= nil then deltaMs < milestoneDeltaMs else nil
end

local function completeMilestoneTracker(p, flag: boolean, dismissSource, flag2: boolean?, p2)
	local addedWait
	local holdGateHit
	local result = tryMilestoneOperation(function()
		addedWait = if flag then getAddedWait(p) else nil
		holdGateHit = if flag2 then getHoldGateHit(p) else nil
		if dismissSource then
			local v = { dismissSource = dismissSource }
			p.updateMetadata(Constants.EVENT_NAME, v)
		end
		local v = { samplingRateOverride = FIntLoadingScreenMilestonesSampleRate }
		if FFlagTTIEventStreamPlaySessionContext and p2 then
			v.playSessionId = p2.playSessionId
			v.universeId = p2.universeId
		end
		p.trackEnd(Constants.EVENT_NAME, v)
	end)
	return result, addedWait, holdGateHit
end

local function discardMilestoneTracker(p)
	return tryMilestoneOperation(function()
		p.destroyEvent(Constants.EVENT_NAME)
	end)
end

return {
	startMilestoneTracker = startMilestoneTracker,
	recordMilestone = recordMilestone,
	completeMilestoneTracker = completeMilestoneTracker,
	discardMilestoneTracker = discardMilestoneTracker,
}