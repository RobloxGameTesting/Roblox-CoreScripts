local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local result = require(AppChat.Logger):new("AppChatPerf")
local TimeToInteractiveTracker = require(parent.TimeToInteractiveTracker)
local timeToInteractiveTracker = TimeToInteractiveTracker.TimeToInteractiveTracker
local Milestone = timeToInteractiveTracker.Milestone
local PageGate = require(parent.PageGate)
local FFlagEnablePLTPrefetchCallbacks = PageGate.FFlagEnablePLTPrefetchCallbacks
local Cryo = require(parent.Cryo)
local SocialCommon = require(parent.SocialCommon)

local AppChatPerfEventInfo = require(AppChat.Telemetry.AppChatPerfEventInfo)
local ChatPlacementContext = require(AppChat.Contexts.ChatPlacementContext)

local v = {
	started = false,
	interactive = false,
	interactiveTimestamp = nil,
	eventName = nil,
}

local dict = {}

local function getTTIState(key) -- 9 equivalent calls inferred from this helper
	if not dict[key] then
		dict[key] = table.clone(v)
	end
	return dict[key]
end

local lastConversationId
local conversationIdSet = {}

local sharedContext = { category = AppChatPerfEventInfo.TTI_CATEGORY }

local currentOnConversationSwitch

local function alwaysMatch(_): (boolean, nil)
	return true, nil
end

local function matchConversation(p): (boolean, string?)
	if p.conversationId and lastConversationId and p.conversationId ~= lastConversationId then
		return false, "conversation_id_mismatch"
	end
	return true, nil
end

local function onStartConversation(p)
	local conversationId = p.conversationId
	if conversationId ~= nil and conversationId ~= lastConversationId then
		lastConversationId = conversationId

		if currentOnConversationSwitch then
			currentOnConversationSwitch("ChatConversationTTI")
		end
	end
end

local function noColdStart(_): boolean
	return false
end

local v2 = {
	getColdStart = noColdStart,
	isContextMatching = matchConversation,
	useBaseName = true,
	noInteractiveState = true,
}

local dict2 = {
	ChatLandingTTI = {
		getColdStart = function(p): boolean
			return p.coldStart == true
		end,
		isContextMatching = alwaysMatch,
	},
	ChatConversationTTI = {
		getColdStart = function(p): boolean
			local conversationId = p.conversationId
			local coldStart = conversationId ~= nil and not conversationIdSet[conversationId]
			if conversationId then
				conversationIdSet[conversationId] = true
			end
			return coldStart
		end,
		isContextMatching = matchConversation,
		onStart = onStartConversation,
	},
	MessageSendTTI = v2,
	MessageReceiveTTI = v2,
}

local function buildTTIMetadata(key, options)
	local ttiPage = AppChatPerfEventInfo.getTTIPage(key)
	return Cryo.Dictionary.join(sharedContext, {
		subcategory = ttiPage,
		page = ttiPage,
	}, options or {})
end

local AppChatTTITracker = {}

function AppChatTTITracker.setSharedContext(options)
	sharedContext = Cryo.Dictionary.join(sharedContext, options)
	result:debug(
		"Shared context updated: placement={}, entryPoint={}, hasActiveParty={}",
		options.placement or "nil",
		options.entryPoint or "nil",
		options.hasActiveParty or false
	)
end

function AppChatTTITracker.getSharedContext()
	return sharedContext
end

function AppChatTTITracker.setOnConversationSwitch(onConversationSwitch)
	currentOnConversationSwitch = onConversationSwitch
end

function AppChatTTITracker.start(key, p): boolean
	local entry = dict[key]
	if entry and entry.started then
		result:debug("TTI Start ignored: {} (reason=already_started, eventName={})", key, entry.eventName)
		return false
	end

	local entry2 = dict2[key]

	if entry2.onStart then
		entry2.onStart(p)
	end

	local coldStart = entry2.getColdStart(p)

	local name
	if entry2.useBaseName then
		name = AppChatPerfEventInfo.getTTIBaseName(key)
	else
		name = AppChatPerfEventInfo.buildTTIEventName(key, sharedContext.placement, coldStart)
	end

	dict[key] = {
		started = true,
		interactive = false,
		interactiveTimestamp = nil,
		eventName = name,
	}

	result:debug(
		"TTI Start: {} (coldStart={}, conversationId={}, entryPoint={})",
		name,
		coldStart,
		p.conversationId,
		p.entryPoint
	)

	timeToInteractiveTracker.trackStart(name)
	timeToInteractiveTracker.updateMetadata(
		name,
		buildTTIMetadata(key, Cryo.Dictionary.join(p, { coldStart = coldStart }))
	)
	return true
end

function AppChatTTITracker.finish(key, options): boolean
	local entry = dict2[key]
	local ttiState = getTTIState(key) -- inferred equivalent call
	if not ttiState.started then
		result:debug("TTI End ignored: {} (reason=not_started)", key)
		return false
	end

	local contextMatching, v = entry.isContextMatching(options)
	if not contextMatching then
		result:debug("TTI End ignored: {} (reason={})", key, v or "unknown")
		return false
	end

	local eventName = ttiState.eventName
	if eventName == nil then
		result:debug("TTI End ignored: {} (reason=missing_event_name)", key)
		return false
	end

	result:debug("TTI End: {} (numElementsRendered={})", eventName, options.numElementsRendered)
	timeToInteractiveTracker.updateMetadata(eventName, buildTTIMetadata(key, options))

	if timeToInteractiveTracker.trackMilestone then
		timeToInteractiveTracker.trackMilestone(eventName, Milestone.SurfaceReady)
	end

	if FFlagEnablePLTPrefetchCallbacks and key == "ChatLandingTTI" then
		PageGate.signal(PageGate.Page.Party, PageGate.Milestone.SurfaceReady)
	end

	timeToInteractiveTracker.trackEnd(eventName)

	ttiState.started = false
	if not entry.noInteractiveState then
		ttiState.interactive = true
		ttiState.interactiveTimestamp = os.clock()
	end
	ttiState.eventName = nil
	return true
end

function AppChatTTITracker.cancel(p, _): boolean
	local ttiState = getTTIState(p) -- inferred equivalent call
	if not ttiState.started then
		result:debug("TTI Cancel ignored: {} (reason=not_started)", p)
		return false
	end

	local eventName = ttiState.eventName
	if eventName == nil then
		result:debug("TTI Cancel ignored: {} (reason=missing_event_name)", p)
		return false
	end

	result:debug("TTI Cancel: {}", eventName)
	timeToInteractiveTracker.resetEvent(eventName)

	ttiState.started = false
	ttiState.interactive = false
	ttiState.interactiveTimestamp = nil
	ttiState.eventName = nil
	return true
end

function AppChatTTITracker.isActive(key, p)
	local entry = dict2[key]
	local ttiState = getTTIState(key) -- inferred equivalent call

	if not ttiState.started then
		return false
	end

	local contextMatching = entry.isContextMatching(p)
	return contextMatching
end

function AppChatTTITracker.trackMilestone(eventName, surfaceReady, p): boolean
	if not timeToInteractiveTracker.trackMilestone then
		return false
	end
	local entry = dict2[eventName]
	local ttiState = getTTIState(eventName) -- inferred equivalent call

	if not ttiState.started or not ttiState.eventName then
		return false
	end
	local contextMatching = entry.isContextMatching(p)
	if not contextMatching then
		return false
	end
	result:debug("TTI Milestone: {} -> {}", ttiState.eventName, surfaceReady)
	timeToInteractiveTracker.trackMilestone(ttiState.eventName, surfaceReady)
	return true
end

function AppChatTTITracker.trackSubphase(eventName, p, p2, p3): boolean
	if not timeToInteractiveTracker.trackSubphase then
		return false
	end
	local entry = dict2[eventName]
	local ttiState = getTTIState(eventName) -- inferred equivalent call

	if not ttiState.started or not ttiState.eventName then
		return false
	end
	local contextMatching = entry.isContextMatching(p3)
	if not contextMatching then
		return false
	end
	result:debug("TTI Subphase: {} -> {}.{}", ttiState.eventName, p, p2)
	timeToInteractiveTracker.trackSubphase(ttiState.eventName, p, p2)
	return true
end

function AppChatTTITracker.trackRequest(eventName, p, p2: string, p3): boolean
	if not timeToInteractiveTracker.trackRequest then
		return false
	end
	local entry = dict2[eventName]
	local ttiState = getTTIState(eventName) -- inferred equivalent call

	if not ttiState.started or not ttiState.eventName then
		return false
	end
	local contextMatching = entry.isContextMatching(p3)
	if not contextMatching then
		return false
	end
	result:debug("TTI Request: {} -> {}.{}", ttiState.eventName, p, p2)
	timeToInteractiveTracker.trackRequest(ttiState.eventName, p, p2)
	return true
end

function AppChatTTITracker.getEventName(p)
	local ttiState = getTTIState(p) -- inferred equivalent call
	if ttiState.started then
		return ttiState.eventName
	end
	return nil
end

AppChatTTITracker.Milestone = Milestone
AppChatTTITracker.Hooks = timeToInteractiveTracker.Hooks

function AppChatTTITracker.isInteractive(p)
	return getTTIState(p).interactive -- inferred equivalent call
end

function AppChatTTITracker.getInteractiveTimestamp(p)
	return getTTIState(p).interactiveTimestamp -- inferred equivalent call
end

return AppChatTTITracker