local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)
local Signals = require(parent.Signals)
local SharedFlags = require(parent.SharedFlags)
local SignalsUtils = require(parent.SignalsUtils)
local FFlagBuildAgentAdCampaignCard = require(script.Parent.FFlagBuildAgentAdCampaignCard)
local FFlagBuildExperiencePromptQueue = require(script.Parent.FFlagBuildExperiencePromptQueue)
local FFlagBuildExperienceGameListLiveHeader = require(script.Parent.FFlagBuildExperienceGameListLiveHeader)

local FFlagBuildAgentAdCampaignToolCallStatusFallback = require(parent.SharedFlags).FFlagBuildAgentAdCampaignToolCallStatusFallback

local decodeAdCampaignToolCallStatusResult = if FFlagBuildAgentAdCampaignToolCallStatusFallback
	then require(script.Parent.decodeAdCampaignToolCallStatusResult)
	else nil

local AcpProtocol = require(script.Parent.Acp.AcpProtocol)
local classifyRequestFailure = require(script.Parent.classifyRequestFailure)
local historyIngest = require(script.Parent.CasStore.historyIngest)
local ingestFrameHandler = require(script.Parent.CasStore.ingestFrameHandler)
local sessionRegistry = require(script.Parent.CasStore.sessionRegistry)
local constants = require(script.Parent.ChatSession.constants)
local createTurnHandle = require(script.Parent.createTurnHandle)
local experimentOverride = require(script.Parent.experimentOverride)
local onTerminal = require(script.Parent.onTerminal)
local rpcDecoder = require(script.Parent.rpcDecoder)
local getFundingError = require(script.Parent.getFundingError)
local types = require(script.Parent.types)
local withCsrfRetry = require(DataHydration.withCsrfRetry)

local FFlagDataHydrationAccountReset = SharedFlags.FFlagDataHydrationAccountReset
local FFlagBuildExperienceChatOpenId = SharedFlags.FFlagBuildExperienceChatOpenId
local FFlagBuildExperiencePromptFailureTelemetry = SharedFlags.FFlagBuildExperiencePromptFailureTelemetry
local FFlagBuildExperienceLibrary = SharedFlags.FFlagBuildExperienceLibrary

local function validateModelTier(model) -- 2 equivalent calls inferred from this helper
	assert(model == nil or model == "default" or model == "advanced", "invalid model tier")
end

local function getNoRtnConnectionState(_)
	return nil
end

local function noopSetRtnConnectionState(_: string?) end

local function normalizeNextPageToken(nextPageToken) -- 2 equivalent calls inferred from this helper
	if typeof(nextPageToken) == "string" and nextPageToken ~= "" then
		return nextPageToken
	end
	return nil
end

local function appendSessionListEntries(p, sessions)
	local sessionIdSet = {}
	local result = {}
	for _, value in p do
		local sessionId = value.sessionId
		if typeof(sessionId) == "string" and sessionId ~= "" then
			sessionIdSet[sessionId] = true
		end
		table.insert(result, value)
	end

	for _, session in sessions do
		local sessionId = session.sessionId
		if typeof(sessionId) == "string" and sessionId ~= "" and not sessionIdSet[sessionId] then
			sessionIdSet[sessionId] = true
			table.insert(result, session)
		end
	end

	return result
end

local function normalizePrompt(text) -- 1 equivalent call inferred from this helper
	if typeof(text) == "string" then
		return { { type = "text", text = text } }
	end
	return text
end

local functions = {
	debug = function() end,
	info = function() end,
	warning = function() end,
	error = function() end,
}

local function createCreatorAgentChatStore(options)
	local options2 = options or {}
	local network = options2.network or withCsrfRetry(HttpClient.createRequestInternalNetwork())
	local baseUrl = options2.baseUrl or AcpProtocol.acpUrl()
	local logger = options2.logger or functions

	local function authHeaders() -- 2 equivalent calls inferred from this helper
		return if options2.getAuthHeaders then options2.getAuthHeaders() else {}
	end

	local count = 0
	local function nextId() -- 3 equivalent calls inferred from this helper
		if options2.generateRequestId then
			return options2.generateRequestId()
		end
		count += 1
		return count
	end

	local function createActiveTurns()
		return {
			activeBySession = {},
			activeByRequestId = {},
			publicBySession = {},
			pendingCancels = {},
		}
	end
	local activeTurns = createActiveTurns()

	local fn = if FFlagDataHydrationAccountReset
		then SignalsUtils.createSessionScopedSignal(createActiveTurns)
		else function(_)
			return activeTurns
		end

	local function requestIdKey(requestId): string? -- 1 equivalent call inferred from this helper
		return if requestId ~= nil then tostring(requestId) else nil
	end

	local function unregisterHandle(p)
		local result = fn(false)
		for k, v in result.activeBySession do
			if v == p then
				fn(false).activeBySession[k] = nil
				fn(false).publicBySession[k] = nil
				break
			end
		end
		local idKey = requestIdKey(p.requestId) -- inferred equivalent call
		if idKey and fn(false).activeByRequestId[idKey] == p then
			fn(false).activeByRequestId[idKey] = nil
		end
	end

	local function rpcCall(id, method: string, params, callback)
		logger:debug(`[CAS] -> {method} id={tostring(id)}`)
		return HttpClient.createRequest({
			networkImpl = network,
			method = "POST",
			url = baseUrl,
			headers = authHeaders(), -- inferred equivalent call
			body = {
				jsonrpc = "2.0",
				id = id,
				method = method,
				params = params or {},
			},
			analyticsKey = "cas." .. method:gsub("/", "-"):lower(),
			decode = rpcDecoder(callback),
		})
	end

	local function rpcCallSync(method: string, params, callback) -- 1 equivalent call inferred from this helper
		return rpcCall(nextId(), method, params, callback) -- inferred equivalent call
	end

	local function submitToolResult(data)
		assert(typeof(data.sessionId) == "string" and data.sessionId ~= "", "sessionId is required")
		assert(typeof(data.content) == "table" and typeof(data.content.text) == "string", "content.text is required")

		if data.turnId ~= nil then
			assert(typeof(data.turnId) == "number" and data.turnId > 0, "turnId must be a positive number")
		end
		if data.referenceId ~= nil then
			assert(typeof(data.referenceId) == "string" and data.referenceId ~= "", "referenceId must be a string")
		end
		local id = nextId() -- inferred equivalent call
		local result = {
			sessionId = data.sessionId,
			tool_name = AcpProtocol.AskTool.Name,
			content = data.content,
			isError = data.isError ~= nil and data.isError,
		}
		if data.turnId ~= nil then
			result.turnId = data.turnId
		end
		if data.referenceId ~= nil then
			result.referenceId = data.referenceId
		end
		return (HttpClient.createRequest({
			networkImpl = network,
			method = "POST",
			url = baseUrl,
			headers = authHeaders(), -- inferred equivalent call
			body = {
				jsonrpc = "2.0",
				id = id,
				result = result,
			},
			analyticsKey = "cas.ask-tool-result",
			decode = rpcDecoder(),
		}))
	end

	local function initialize(p)
		return rpcCallSync(AcpProtocol.Methods.Initialize, p or { protocolVersion = AcpProtocol.ProtocolVersion })
	end

	local function unreadSummary()
		return rpcCallSync(AcpProtocol.Methods.UnreadSummary, {})
	end

	local function unreadList(params)
		assert(params.kind == "game" or params.kind == "playtest", "kind must be game or playtest")
		return rpcCallSync(AcpProtocol.Methods.UnreadList, params)
	end

	local function unreadAck(data)
		assert(data.kind == "game" or data.kind == "playtest", "kind must be game or playtest")
		assert(typeof(data.universeId) == "string" and data.universeId ~= "", "universeId is required")

		return rpcCallSync(AcpProtocol.Methods.UnreadAck, {
			kind = data.kind,
			universeId = data.universeId,
			event = data.event,
		})
	end

	local function sessionNew(data)
		assert(data ~= nil, "sessionNew requires params")
		assert(typeof(data.project) == "table", "sessionNew requires params.project")
		assert(typeof(data.project.universeId) == "number", "sessionNew requires params.project.universeId")
		assert(typeof(data.project.placeId) == "number", "sessionNew requires params.project.placeId")
		if FFlagDataHydrationAccountReset then
			validateModelTier(data.model) -- inferred equivalent call
		end
		return rpcCallSync(
			AcpProtocol.Methods.SessionNew,
			AcpProtocol.buildSessionNewWireParams({
				cwd = data.cwd or "/",
				mcpServers = data.mcpServers,
				project = data.project,
				model = if FFlagDataHydrationAccountReset then data.model else nil,
				experiment = data.experiment,
				application = data.application,
				chatOpenId = if FFlagBuildExperienceChatOpenId then data.chatOpenId else nil,
			})
		)
	end

	local function sessionList(options) -- 2 equivalent calls inferred from this helper
		return rpcCallSync(AcpProtocol.Methods.SessionList, options or {})
	end

	local signal, fn2 = Signals.createSignal({})
	local signal2, fn3 = Signals.createSignal(nil)
	local signal3, fn4 = Signals.createSignal("pending")
	local signal4, fn5 = Signals.createSignal(nil)
	local currentSessionList
	local currentSessionList2
	local count2 = 0

	local function refreshSessionList()
		if currentSessionList ~= nil then
			local state = currentSessionList.state(false)
			if state.status == "pending" then
				return currentSessionList
			end

			currentSessionList = nil
		end

		count2 += 1
		local thisCount = count2
		currentSessionList2 = nil
		fn4("pending")
		fn5(nil)
		local sessionList2 = sessionList() -- inferred equivalent call
		currentSessionList = sessionList2
		onTerminal(sessionList2.state, function(p)
			if thisCount ~= count2 then
				return
			end
			currentSessionList = nil
			local sessions = p.sessions or {}
			local nextPageToken = normalizeNextPageToken(p.nextPageToken) -- inferred equivalent call
			fn2(sessions)
			fn3(nextPageToken)
			fn4("succeeded")
		end, function(_)
			if thisCount ~= count2 then
				return
			end
			currentSessionList = nil
			fn4("failed")
		end)
		return sessionList2
	end

	local function loadMoreSessionList()
		local pageToken = signal2(false)
		if pageToken == nil then
			return nil
		end
		if currentSessionList ~= nil then
			return nil
		end
		if currentSessionList2 ~= nil then
			return nil
		end
		if signal3(false) ~= "succeeded" then
			return nil
		end

		local thisCount = count2

		fn5("pending")
		local sessionList2 = sessionList({ pageToken = pageToken }) -- inferred equivalent call
		currentSessionList2 = sessionList2
		onTerminal(sessionList2.state, function(p)
			if thisCount ~= count2 then
				return
			end
			currentSessionList2 = nil
			local sessions = p.sessions or {}
			local nextPageToken = normalizeNextPageToken(p.nextPageToken) -- inferred equivalent call
			local result = appendSessionListEntries(signal(false), sessions)
			fn2(result)
			fn3(nextPageToken)
			fn5("succeeded")
		end, function(_)
			if thisCount ~= count2 then
				return
			end
			currentSessionList2 = nil
			fn5("failed")
		end)
		return sessionList2
	end

	local sessionListStore = {
		getSessions = signal,
		getNextPageToken = signal2,
		getStatus = signal3,
		getLoadMoreStatus = signal4,
		refresh = refreshSessionList,
		loadMore = loadMoreSessionList,
	}

	local function sessionFindByUniverse(params)
		assert(typeof(params) == "table", "sessionFindByUniverse requires params")
		assert(typeof(params.universeId) == "number" and params.universeId ~= 0, "universeId is required")
		return rpcCallSync(AcpProtocol.Methods.SessionFindByUniverse, params)
	end

	local function sessionLoad(sessionId: string, data)
		assert(typeof(sessionId) == "string" and sessionId ~= "", "sessionId is required")
		return rpcCallSync(AcpProtocol.Methods.SessionLoad, {
			sessionId = sessionId,
			cwd = data and data.cwd or "/",
			mcpServers = data and data.mcpServers,
			historyPageToken = data and data.historyPageToken,
		})
	end

	local function sessionReadTasks(sessionId: string)
		assert(typeof(sessionId) == "string" and sessionId ~= "", "sessionId is required")
		return rpcCallSync(AcpProtocol.Methods.SessionReadTasks, { sessionId = sessionId })
	end

	local function queueGet(params)
		assert(FFlagBuildExperiencePromptQueue, "the prompt queue is off")
		assert(typeof(params) == "table" and typeof(params.sessionId) == "string", "sessionId is required")
		return rpcCallSync(AcpProtocol.Methods.QueueGet, params)
	end

	local function queueApply(params)
		assert(FFlagBuildExperiencePromptQueue, "the prompt queue is off")
		assert(typeof(params) == "table" and typeof(params.sessionId) == "string", "sessionId is required")
		assert(typeof(params.ops) == "table" and #params.ops > 0, "ops is required")
		return rpcCallSync(AcpProtocol.Methods.QueueApply, params)
	end

	local getRtnConnectionState = getNoRtnConnectionState
	local noteRtnConnectionState = noopSetRtnConnectionState
	if FFlagBuildExperiencePromptQueue then
		local signal5, v = Signals.createSignal(nil)
		getRtnConnectionState = signal5
		noteRtnConnectionState = v
	end

	local function postSessionCancel(sessionId: string) -- 1 equivalent call inferred from this helper
		return rpcCallSync(AcpProtocol.Methods.SessionCancel, { sessionId = sessionId })
	end

	local function sessionCancel(value: string)
		assert(typeof(value) == "string" and value ~= "", "sessionId is required")
		local result = fn(false)
		local turn = result.activeBySession[value]

		local pendingCancel = result.pendingCancels[value]
		if FFlagDataHydrationAccountReset and pendingCancel ~= nil and pendingCancel.turn == turn then
			return pendingCancel.handle
		end
		local handle = postSessionCancel(value) -- inferred equivalent call
		local pendingCancel2 = { handle = handle, turn = turn }
		if FFlagDataHydrationAccountReset then
			result.pendingCancels[value] = pendingCancel2
		end
		local function clearPending() -- 1 equivalent call inferred from this helper
			if result.pendingCancels[value] == pendingCancel2 then
				result.pendingCancels[value] = nil
			end
		end
		onTerminal(handle.state, function()
			clearPending() -- inferred equivalent call

			local v = if FFlagDataHydrationAccountReset then turn else fn(false).activeBySession[value]
			if v then
				v.markCancelled()
				unregisterHandle(v)
			end
		end, clearPending)
		return handle
	end

	local function sessionDelete(sessionId: string)
		assert(typeof(sessionId) == "string" and sessionId ~= "", "sessionId is required")
		local result = rpcCallSync(AcpProtocol.Methods.SessionDelete, { sessionId = sessionId }) -- inferred equivalent call
		onTerminal(result.state, function()
			local entry = fn(false).activeBySession[sessionId]
			if entry then
				entry.fail("Session deleted before prompt response", AcpProtocol.ErrorCodes.Gone)
				unregisterHandle(entry)
			end
		end)
		return result
	end

	local function sessionUpdateInfo(sessionId: string, title: string?)
		assert(typeof(sessionId) == "string" and sessionId ~= "", "sessionId is required")
		return rpcCallSync(AcpProtocol.Methods.SessionUpdateInfo, { sessionId = sessionId, title = title })
	end

	local function sessionSaveAndPublish(params)
		assert(typeof(params) == "table", "sessionSaveAndPublish requires params")
		assert(typeof(params.placeId) == "number" and params.placeId > 0, "placeId must be a positive number")
		assert(params.title == nil or typeof(params.title) == "string", "title must be a string")
		assert(params.description == nil or typeof(params.description) == "string", "description must be a string")
		return rpcCallSync(AcpProtocol.Methods.SessionSaveAndPublish, params)
	end

	local function adCampaignEligibility(params)
		assert(typeof(params) == "table", "adCampaignEligibility requires params")
		assert(typeof(params.universeId) == "number" and params.universeId > 0, "universeId must be a positive number")
		local decodeAdCampaignEligibilityResult = require(script.Parent.decodeAdCampaignEligibilityResult)
		return rpcCallSync(AcpProtocol.Methods.AdCampaignEligibility, params, decodeAdCampaignEligibilityResult)
	end

	local function adCampaignCreate(params)
		assert(typeof(params) == "table", "adCampaignCreate requires params")
		assert(typeof(params.universeId) == "number" and params.universeId > 0, "universeId must be a positive number")
		assert(typeof(params.idempotencyKey) == "string" and params.idempotencyKey ~= "", "idempotencyKey is required")
		local decodeAdCampaignCreateResult = require(script.Parent.decodeAdCampaignCreateResult)
		if FFlagBuildAgentAdCampaignCard and params.toolCallId ~= nil then
			assert(typeof(params.toolCallId) == "string" and params.toolCallId ~= "", "toolCallId is required")
			return rpcCallSync(AcpProtocol.Methods.AdCampaignCreate, params, function(p)
				local adCampaignCreateResult, v = decodeAdCampaignCreateResult(p)
				if
					adCampaignCreateResult ~= nil
					and adCampaignCreateResult.toolCallId ~= nil
					and adCampaignCreateResult.toolCallId ~= params.toolCallId
				then
					return nil, "Ad campaign create response does not match the requested tool call"
				end
				return adCampaignCreateResult, v
			end)
		end
		return rpcCallSync(AcpProtocol.Methods.AdCampaignCreate, params, decodeAdCampaignCreateResult)
	end

	local function adCampaignToolCallStatus(params)
		assert(typeof(params) == "table", "adCampaignToolCallStatus requires params")
		assert(typeof(params.toolCallId) == "string" and params.toolCallId ~= "", "toolCallId is required")
		return rpcCallSync(AcpProtocol.Methods.AdCampaignToolCallStatus, params, decodeAdCampaignToolCallStatusResult)
	end

	local function adCampaignCheckFunds(params)
		assert(typeof(params) == "table", "adCampaignCheckFunds requires params")
		assert(
			params.campaignOption == "feedback" or params.campaignOption == "plays",
			"campaignOption must be feedback or plays"
		)

		local decodeAdCampaignCheckFundsResult = require(script.Parent.decodeAdCampaignCheckFundsResult)
		return rpcCallSync(AcpProtocol.Methods.AdCampaignCheckFunds, params, decodeAdCampaignCheckFundsResult)
	end

	local function registerTurnHandle(key: string, p, p2, p3)
		local result = fn(false)
		local turnHandle, v = createTurnHandle(
			key,
			p,
			function()
				if not FFlagDataHydrationAccountReset or fn(false) == result then
					sessionCancel(key)
				end
			end,
			p2,
			p3
		)
		fn(false).activeBySession[key] = v
		fn(false).publicBySession[key] = turnHandle
		if p ~= nil then
			fn(false).activeByRequestId[tostring(p)] = v
		end
		if FFlagDataHydrationAccountReset then
			function turnHandle.isCurrentOwner(): boolean
				return fn(false) == result
			end
		end
		return turnHandle
	end

	local function sessionPrompt(data)
		assert(data and typeof(data.sessionId) == "string" and data.sessionId ~= "", "sessionId is required")
		assert(data.prompt, "prompt is required")
		if FFlagDataHydrationAccountReset then
			validateModelTier(data.model) -- inferred equivalent call
			local model = data._meta and data._meta._roblox and data._meta._roblox.model
			assert(data.model == nil or model == nil or model == data.model, "conflicting model tiers")
		end

		local sessionId = data.sessionId
		local id = nextId() -- inferred equivalent call
		local turnHandle = registerTurnHandle(sessionId, id, nil, nil)
		local entry = fn(false).activeBySession[sessionId]

		local sessionPromptWireParams = AcpProtocol.buildSessionPromptWireParams({
			sessionId = sessionId,
			prompt = normalizePrompt(data.prompt), -- inferred equivalent call
			meta = data._meta,
			model = if FFlagDataHydrationAccountReset then data.model else nil,
			experiment =
				if FFlagDataHydrationAccountReset or experimentOverride.isEnabled() then data.experiment else nil,
		})

		local result = rpcCall(id, AcpProtocol.Methods.SessionPrompt, sessionPromptWireParams)
		local markAccepted = if FFlagBuildExperienceLibrary then entry.markAccepted else nil
		onTerminal(result.state, markAccepted, function(a, b)
			local v =
				if FFlagBuildExperiencePromptFailureTelemetry then classifyRequestFailure(result.state(false)) else nil

			task.defer(function()
				if entry.isDone() then
					return
				end
				local fundingError
				local v2
				if FFlagDataHydrationAccountReset then
					fundingError, v2 = getFundingError(result.state(false))
				end
				entry.fail(a, b, v, fundingError, v2)
				if entry.isDone() then
					unregisterHandle(entry)
				end
			end)
		end)

		return turnHandle
	end

	local function resumeTurnFromHistory(value: string, p, p2)
		assert(typeof(value) == "string" and value ~= "", "sessionId is required")
		if p.isDone then
			return nil
		end
		local entry = fn(false).publicBySession[value]
		if entry ~= nil then
			return entry
		end
		return registerTurnHandle(value, nil, p, p2)
	end

	local function getActiveTurnHandle(key: string)
		return fn(false).publicBySession[key]
	end

	local function ingestSessionHistory(p: string, p2, p3: number?)
		return historyIngest.ingestSessionHistory({
			getActiveTurnInternals = function(key: string)
				return fn(false).activeBySession[key]
			end,
			onTurnDone = unregisterHandle,
		}, p, p2, p3)
	end

	local signal5
	local fn6
	if FFlagBuildExperienceGameListLiveHeader then
		signal5, fn6 = Signals.createSignal(0)
	end

	local sessionRegistry2 = sessionRegistry.createSessionRegistry({
		onCasSessionRegistered = if FFlagBuildExperienceGameListLiveHeader
			then function()
				task.defer(function()
					fn6(signal5(false) + 1)
				end)
			end
			else nil,

		initialize = initialize,
		sessionNew = sessionNew,
		sessionLoad = sessionLoad,
		sessionPrompt = sessionPrompt,
		ingestSessionHistory = ingestSessionHistory,
		submitToolResult = submitToolResult,
		getActiveTurnHandle = getActiveTurnHandle,
		onCasSessionIdChanged = function(_: string?) end,
		rpcTimeoutSeconds = constants.getRpcTimeoutSeconds(),
	})

	local function ingestFrame(a, b)
		ingestFrameHandler.ingestFrame({
			logger = logger,
			getSessionByCasSessionId = sessionRegistry2.getSessionByCasSessionId,
			getSessionForProject = sessionRegistry2.getSessionForProject,
			getActiveTurnBySession = function(key: string)
				return fn(false).activeBySession[key]
			end,
			getActiveTurnByRequestId = function(key: string)
				return fn(false).activeByRequestId[key]
			end,
			onTurnDone = unregisterHandle,
		}, a, b)
	end

	return {
		initialize = initialize,
		unreadSummary = unreadSummary,
		unreadList = unreadList,
		unreadAck = unreadAck,
		sessionNew = sessionNew,
		sessionList = sessionList,
		getSessionListStore = function()
			return sessionListStore
		end,
		sessionFindByUniverse = sessionFindByUniverse,
		sessionLoad = sessionLoad,
		sessionReadTasks = sessionReadTasks,
		queueGet = queueGet,
		queueApply = queueApply,
		getRtnConnectionState = getRtnConnectionState,
		noteRtnConnectionState = noteRtnConnectionState,
		sessionPrompt = sessionPrompt,
		submitToolResult = submitToolResult,
		sessionCancel = sessionCancel,
		sessionDelete = sessionDelete,
		sessionUpdateInfo = sessionUpdateInfo,
		sessionSaveAndPublish = sessionSaveAndPublish,
		adCampaignEligibility = adCampaignEligibility,
		adCampaignCheckFunds = adCampaignCheckFunds,
		adCampaignCreate = adCampaignCreate,
		adCampaignToolCallStatus =
			if FFlagBuildAgentAdCampaignToolCallStatusFallback then adCampaignToolCallStatus else nil,

		ingestSessionHistory = ingestSessionHistory,
		ingestFrame = ingestFrame,
		resumeTurnFromHistory = resumeTurnFromHistory,
		getActiveTurnHandle = getActiveTurnHandle,
		getSessionForProject = sessionRegistry2.getSessionForProject,
		findChatSession = if FFlagBuildExperienceGameListLiveHeader
			then function(p: string, p2)
				signal5(p2)
				return sessionRegistry2.getSessionByCasSessionId(p)
			end
			else nil,
	}
end

return createCreatorAgentChatStore