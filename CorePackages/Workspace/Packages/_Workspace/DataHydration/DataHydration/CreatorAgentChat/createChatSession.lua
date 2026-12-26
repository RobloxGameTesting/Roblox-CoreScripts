local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Signals = require(parent.Signals)
local SharedFlags = require(parent.SharedFlags)

local AcpProtocol = require(script.Parent.Acp.AcpProtocol)
local classifyRequestFailure = require(script.Parent.classifyRequestFailure)
local chatOpenTelemetry = require(script.Parent.chatOpenTelemetry)
local experimentOverride = require(script.Parent.experimentOverride)
local getFundingError = require(script.Parent.getFundingError)
local sendConfiguration = require(script.Parent.sendConfiguration)
local FFlagBuildExperiencePromptQueue = require(script.Parent.FFlagBuildExperiencePromptQueue)

local FFlagDataHydrationAccountReset = SharedFlags.FFlagDataHydrationAccountReset
local FFlagBuildExperienceChatOpenId = SharedFlags.FFlagBuildExperienceChatOpenId
local FFlagBuildExperienceAdvancedPreviewSpecs = SharedFlags.FFlagBuildExperienceAdvancedPreviewSpecs
local sessionHistoryMerge = require(script.Parent.sessionHistoryMerge)
local types = require(script.Parent.types)

local constants = require(script.Parent.ChatSession.constants)
local historyLoader = require(script.Parent.ChatSession.historyLoader)
local historyPageUtils = require(script.Parent.ChatSession.historyPageUtils)
local historyPolling = require(script.Parent.ChatSession.historyPolling)
local sendPrompt = require(script.Parent.ChatSession.sendPrompt)
local sessionHistoryCache = require(script.Parent.ChatSession.sessionHistoryCache)
local sessionScalarState = require(script.Parent.ChatSession.sessionScalarState)
local sessionDeps = require(script.Parent.ChatSession.sessionDeps)
local FFlagBuildExperiencePromptFailureTelemetry = SharedFlags.FFlagBuildExperiencePromptFailureTelemetry

local function createChatSession(deps, universeId: number?, placeId: number?, p: string?)
	local loadedBySequenceId = {}
	local overlayBySequenceId = {}

	local sessionScalarState2 = sessionScalarState.createSessionScalarState(p)

	local count = 0
	local currentActiveStop
	local rpcTimeoutSeconds = deps.rpcTimeoutSeconds or constants.getRpcTimeoutSeconds()
	local sessionHistoryCache2 = sessionHistoryCache.createSessionHistoryCache()
	local generation = 0
	local count2 = 0
	local maxValue = 0

	local currentPendingExperimentKey

	local experiment

	local function getExperimentKey() -- 3 equivalent calls inferred from this helper
		return experimentOverride.getKey(sessionScalarState2.getCasSessionId(false)) or currentPendingExperimentKey
	end

	local function captureSessionNewExperiment() -- 2 equivalent calls inferred from this helper
		if experimentOverride.isEnabled() then
			experiment = experimentOverride.getExperiment(getExperimentKey()) -- inferred equivalent call
		else
			experiment = nil
		end
	end

	local function getSendChatOpenId() -- 1 equivalent call inferred from this helper
		return chatOpenTelemetry.getChatOpenIdForUniverse(universeId)
	end

	local function buildMergedHistory()
		return sessionHistoryMerge.orderMergedHistoryItems(loadedBySequenceId, overlayBySequenceId)
	end

	local signal, fn = Signals.createSignal(buildMergedHistory())

	local function notifySessionStateChanged() -- 4 equivalent calls inferred from this helper
		fn(buildMergedHistory())
	end

	local function noteHistorySequenceIds(p) -- 2 equivalent calls inferred from this helper
		sessionScalarState2.noteHistorySequenceId(historyPageUtils.getMaxHistorySequenceId(p))
	end

	local function noteTurnSequenceIds(p)
		local getLatestProcessedSequenceNumber = p.getLatestProcessedSequenceNumber
		if getLatestProcessedSequenceNumber ~= nil then
			sessionScalarState2.noteHistorySequenceId(getLatestProcessedSequenceNumber())
		end
	end

	local function snapshotActiveSession()
		local casSessionId = sessionScalarState2.getCasSessionId(false)
		if casSessionId == nil or casSessionId == "" then
			return nil
		end
		return {
			loadedBySequenceId = loadedBySequenceId,
			overlayBySequenceId = overlayBySequenceId,
			hasLoadedHistory = sessionScalarState2.getHasLoadedHistory(false),
			nextHistoryPageToken = sessionScalarState2.getNextHistoryPageToken(false),
			latestObservedHistorySequenceId = sessionScalarState2.getLatestObservedHistorySequenceId(false),
		}
	end

	local function saveActiveSessionToCache() -- 1 equivalent call inferred from this helper
		local casSessionId = sessionScalarState2.getCasSessionId(false)
		if casSessionId == nil or casSessionId == "" or not sessionScalarState2.getHasLoadedHistory(false) then
			return
		end
		local snapshotActiveSession2 = snapshotActiveSession()
		if snapshotActiveSession2 ~= nil then
			sessionHistoryCache2.save(casSessionId, snapshotActiveSession2)
		end
	end

	local function restoreSessionFromCache(casSessionId: string): boolean -- 1 equivalent call inferred from this helper
		local result = sessionHistoryCache2.restore(casSessionId)
		if result == nil then
			return false
		end
		loadedBySequenceId = result.loadedBySequenceId
		overlayBySequenceId = result.overlayBySequenceId
		sessionScalarState2.setHasLoadedHistory(result.hasLoadedHistory)
		sessionScalarState2.setNextHistoryPageToken(result.nextHistoryPageToken)
		sessionScalarState2.setLatestObservedHistorySequenceId(result.latestObservedHistorySequenceId)
		notifySessionStateChanged() -- inferred equivalent call
		return true
	end

	local function clearActiveSessionState()
		loadedBySequenceId = {}
		overlayBySequenceId = {}
		sessionScalarState2.setHasLoadedHistory(false)
		sessionScalarState2.setNextHistoryPageToken(nil)
		sessionScalarState2.setHistoryLoadInFlight(false)
		sessionScalarState2.setLatestObservedHistorySequenceId(nil)
		notifySessionStateChanged() -- inferred equivalent call
	end

	local function setCasSessionIdInternal(casSessionId: string)
		if casSessionId == "" then
			return
		end
		local casSessionId2 = sessionScalarState2.getCasSessionId(false)
		if casSessionId2 == casSessionId then
			return
		end
		generation += 1
		if FFlagDataHydrationAccountReset then
			sessionScalarState2.setModels(nil)
			sessionScalarState2.setHasObservedModels(false)
		end
		if FFlagBuildExperiencePromptQueue then
			sessionScalarState2.setQueueCapability(nil)
			count = 0
		end
		saveActiveSessionToCache() -- inferred equivalent call
		sessionScalarState2.setCasSessionId(casSessionId)
		if FFlagDataHydrationAccountReset and experimentOverride.isEnabled() then
			experimentOverride.move(currentPendingExperimentKey, experimentOverride.getKey(casSessionId))
		end
		sessionScalarState2.setHistoryLoadInFlight(false)
		if restoreSessionFromCache(casSessionId) then -- inferred equivalent call
			deps.onCasSessionIdChanged(casSessionId)
			return
		end
		clearActiveSessionState()
		deps.onCasSessionIdChanged(casSessionId)
	end

	local function mergeHistoryPage(p, nextHistoryPageToken: string?)
		sessionHistoryMerge.mergeHistoryIntoMap(loadedBySequenceId, p, overlayBySequenceId)
		sessionScalarState2.setNextHistoryPageToken(nextHistoryPageToken)
		noteHistorySequenceIds(p) -- inferred equivalent call
		notifySessionStateChanged() -- inferred equivalent call
	end

	local function ingestRealtimeUpdate(p, p2: number)
		if sessionHistoryMerge.ingestOverlayUpdate(overlayBySequenceId, loadedBySequenceId, p, p2) then
			sessionScalarState2.noteHistorySequenceId(p2)
			notifySessionStateChanged() -- inferred equivalent call
		end
	end

	local function awaitRequest(p, timeout, p2: number?) -- 3 equivalent calls inferred from this helper
		local result = historyPageUtils.awaitRequestState(p.state, p2 or os.clock() + rpcTimeoutSeconds, timeout)
		if timeout ~= nil then
			p.dispose()
		end
		return result
	end

	local function publishModels(result) -- 2 equivalent calls inferred from this helper
		local roblox = if result and result._meta then result._meta._roblox else nil
		sessionScalarState2.setModels(if roblox then roblox.models else nil)
		sessionScalarState2.setHasObservedModels(true)
	end

	local function publishQueueCapability(p, flag: boolean?) -- 1 equivalent call inferred from this helper
		local roblox = if p and p._meta then p._meta._roblox else nil
		local queue = if roblox then roblox.queue else nil
		if typeof(queue) == "table" and typeof(queue.v) == "number" then
			count = 0
			sessionScalarState2.setQueueCapability(queue)
			return
		end
		count += 1
		if flag == true or count >= 2 then
			sessionScalarState2.setQueueCapability(nil)
		end
	end

	local function publishExperiment(p: string, p2)
		if not experimentOverride.isEnabled() then
			return
		end
		local key = experimentOverride.getKey(p)

		if
			experimentOverride.isPending(key)
			or FFlagDataHydrationAccountReset and experimentOverride.hasInternalEdit(key)
		then
			return
		end
		local experiment
		if p2 ~= nil and p2._meta ~= nil and p2._meta._roblox ~= nil then
			experiment = p2._meta._roblox.experiment
		end

		if experiment ~= nil then
			experimentOverride.hydrate(
				key,
				experiment.specVersion,
				if FFlagDataHydrationAccountReset then experiment else nil
			)
		else
			experimentOverride.clear(key)
		end
	end

	local function loadSession(casSessionId: string, historyPageToken: string?, callback, p: number?)
		local thisGeneration = generation
		count2 += 1
		local v = count2
		local function isStale() -- 2 equivalent calls inferred from this helper
			return callback()
				or thisGeneration ~= generation
				or sessionScalarState2.getCasSessionId(false) ~= casSessionId
		end

		if isStale() then -- inferred equivalent call
			return { status = "pending" }
		end

		local sessionLoad = deps.sessionLoad(casSessionId, { historyPageToken = historyPageToken })
		local result = awaitRequest(sessionLoad, isStale, p) -- inferred equivalent call
		if isStale() then -- inferred equivalent call
			return { status = "pending" }
		end
		if FFlagBuildExperiencePromptQueue and historyPageToken == nil and result.status == "succeeded" then
			publishQueueCapability(result.result)
		end
		if result.status == "succeeded" and v > maxValue then
			maxValue = v
			publishModels(result.result) -- inferred equivalent call
			publishExperiment(casSessionId, result.result)
		end
		return result
	end

	local v = {
		deps = deps,
		rpcTimeoutSeconds = rpcTimeoutSeconds,
		getCasSessionId = function()
			return sessionScalarState2.getCasSessionId(false)
		end,
		getHistoryLoadInFlight = function()
			return sessionScalarState2.getHistoryLoadInFlight(false)
		end,
		setHistoryLoadInFlight = sessionScalarState2.setHistoryLoadInFlight,
		getNextHistoryPageToken = function()
			return sessionScalarState2.getNextHistoryPageToken(false)
		end,
		setNextHistoryPageToken = sessionScalarState2.setNextHistoryPageToken,
		getLoadedBySequenceId = function()
			return loadedBySequenceId
		end,
		setLoadedBySequenceId = function(loadedBySequenceId2)
			loadedBySequenceId = loadedBySequenceId2
		end,
		getOverlayBySequenceId = function()
			return overlayBySequenceId
		end,
		setOverlayBySequenceId = function(overlayBySequenceId2)
			overlayBySequenceId = overlayBySequenceId2
		end,
		buildMergedHistory = buildMergedHistory,
		mergeHistoryPage = mergeHistoryPage,
		noteHistorySequenceIds = noteHistorySequenceIds,
		notifyMergedHistoryChanged = notifySessionStateChanged,
		markHistoryLoaded = sessionScalarState2.markHistoryLoaded,
		getRefreshGeneration = function()
			return generation
		end,
		onInitialSessionLoad = function(p: string, p2)
			publishExperiment(p, p2)

			if FFlagBuildExperiencePromptQueue and sessionScalarState2.getCasSessionId(false) == p then
				publishQueueCapability(p2)
			end
		end,
	}
	local historyLoader2 = historyLoader.createHistoryLoader(
		v,
		if FFlagDataHydrationAccountReset then loadSession else nil
	)

	local historyPolling2 = historyPolling.createHistoryPolling({
		deps = deps,
		rpcTimeoutSeconds = rpcTimeoutSeconds,
		getCasSessionId = function()
			return sessionScalarState2.getCasSessionId(false)
		end,
		getNextHistoryPageToken = function()
			return sessionScalarState2.getNextHistoryPageToken(false)
		end,
		mergeHistoryPage = mergeHistoryPage,
	}, if FFlagDataHydrationAccountReset then loadSession else nil)

	local function ensureInitialized(callback)
		if sessionScalarState2.getInitialized(false) then
			return true, nil, nil
		end
		local result = awaitRequest(deps.initialize({ protocolVersion = AcpProtocol.ProtocolVersion }), callback) -- inferred equivalent call

		if callback ~= nil and callback() then
			return false, nil, nil
		end
		if result.status ~= "succeeded" then
			return
				false,
				result.errorCode,
				if FFlagBuildExperiencePromptFailureTelemetry then classifyRequestFailure(result) else nil
		end
		sessionScalarState2.setInitialized(true)
		return true, nil, nil
	end

	local function createCasSession(model, callback, capture, callback2, sendChatOpenId: string?)
		local thisGeneration = generation
		local function isStale() -- 2 equivalent calls inferred from this helper
			return thisGeneration ~= generation or callback ~= nil and callback()
		end
		local experiment2
		if FFlagDataHydrationAccountReset and capture ~= nil then
			experiment2 = capture.experiment
		else
			experiment2 = experiment
		end

		local casSessionId = sessionScalarState2.getCasSessionId(false)
		if casSessionId ~= nil and not FFlagDataHydrationAccountReset then
			return casSessionId, nil
		end
		if casSessionId == nil and (universeId == nil or placeId == nil) then
			return nil, { stage = "missing_project" }
		end
		local initialized, errorCode, v = ensureInitialized(if FFlagDataHydrationAccountReset then isStale else callback)
		if FFlagDataHydrationAccountReset and isStale() then -- inferred equivalent call
			return nil, nil
		end
		if not initialized then
			return nil, {
				stage = "initialize",
				errorCode = errorCode,
				requestFailure = if FFlagBuildExperiencePromptFailureTelemetry then v else nil,
			}
		end
		if casSessionId ~= nil then
			return casSessionId, nil
		end

		if callback2 ~= nil and callback2() then
			return nil, nil
		end
		local sessionNew = deps.sessionNew({
			project = { universeId = universeId, placeId = placeId },
			experiment = if FFlagDataHydrationAccountReset then experiment2 else experiment,
			model = if FFlagDataHydrationAccountReset then model else nil,
			application = "build",
			chatOpenId = if FFlagBuildExperienceChatOpenId then sendChatOpenId else nil,
		})

		local result = awaitRequest(sessionNew, if FFlagDataHydrationAccountReset then isStale else callback) -- inferred equivalent call
		if FFlagDataHydrationAccountReset and isStale() then -- inferred equivalent call
			return nil, nil
		end
		if result.status ~= "succeeded" then
			local fundingError
			local fundingDetails
			if FFlagDataHydrationAccountReset then
				fundingError, fundingDetails = getFundingError(result)
			end

			return nil, {
				stage = "session_new",
				message = if FFlagDataHydrationAccountReset then result.error else nil,
				errorCode = result.errorCode,
				fundingReason = fundingError,
				fundingDetails = fundingDetails,
				requestFailure =
					if FFlagBuildExperiencePromptFailureTelemetry then classifyRequestFailure(result) else nil,
			}
		end

		local result2 = result.result
		local sessionId = if typeof(result2) == "table" then result2.sessionId else nil
		if typeof(sessionId) ~= "string" or sessionId == "" then
			return nil, { stage = "session_new" }
		end
		if experimentOverride.isEnabled() then
			local key = experimentOverride.getKey(sessionId)
			local experiment3 = if FFlagDataHydrationAccountReset then experiment2 else experiment

			if experimentOverride.has(currentPendingExperimentKey) then
				experimentOverride.move(currentPendingExperimentKey, key)
			elseif experiment3 ~= nil then
				experimentOverride.hydrate(
					key,
					experiment3.specVersion,
					if FFlagBuildExperienceAdvancedPreviewSpecs then experiment3 else nil
				)
			end

			if not FFlagDataHydrationAccountReset or capture == nil or sendConfiguration.sameExperiment(
				experimentOverride.getPromptExperiment(key),
				experiment3
			) then
				experimentOverride.consumePending(key)
			end
		end

		setCasSessionIdInternal(sessionId)
		if FFlagDataHydrationAccountReset then
			if sessionScalarState2.getCasSessionId(false) ~= sessionId then
				return nil, nil
			end
			publishModels(result2) -- inferred equivalent call
		end
		if FFlagBuildExperiencePromptQueue then
			publishQueueCapability(result2, true) -- inferred equivalent call
		end
		return sessionId, nil
	end

	local v2

	local function newSetup(model, capture, sendChatOpenId: string?)
		return {
			generation = generation,
			model = model,
			experiment = if capture ~= nil then capture.experiment else experiment,
			abandoners = {},
			persistent = false,
			committed = false,
			done = false,
			chatOpenId = if FFlagBuildExperienceChatOpenId then sendChatOpenId else nil,
		}
	end

	local function canAbandon(p): boolean -- 2 equivalent calls inferred from this helper
		if p.persistent then
			return false
		end
		for k in p.abandoners do
			if not k() then
				return false
			end
		end
		return true
	end

	local function isReplaceable(p) -- 2 equivalent calls inferred from this helper
		return not p.committed and not p.done and canAbandon(p) -- inferred equivalent call
	end

	local function ensureCasSession(model, callback, capture, flag: boolean?, sendChatOpenId: string?)
		if
			not FFlagDataHydrationAccountReset
			or sessionScalarState2.getCasSessionId(false) ~= nil and sessionScalarState2.getInitialized(false)
		then
			return createCasSession(
				model,
				callback,
				capture,
				nil,
				if FFlagBuildExperienceChatOpenId then sendChatOpenId else nil
			)
		end
		local function callerCancelled() -- 3 equivalent calls inferred from this helper
			return callback ~= nil and callback()
		end

		if callerCancelled() then -- inferred equivalent call
			return nil, nil
		end

		local v = v2
		local flag2 = v == nil or v.generation ~= generation
		if flag2 then
			v = newSetup(model, capture, sendChatOpenId)
			v2 = v
		end
		local v3 = v
		local flag3 = sessionScalarState2.getCasSessionId(false) == nil
			and v3.model ~= nil
			and model ~= nil
			and model ~= v3.model
		local flag4 = sessionScalarState2.getCasSessionId(false) == nil
			and capture ~= nil
			and (v3.model ~= capture.tier or not sendConfiguration.sameExperiment(v3.experiment, capture.experiment))

		if not flag2 and (flag3 or flag4) and isReplaceable(v3) then -- inferred equivalent call
			flag2 = true
			v3 = newSetup(model, capture, sendChatOpenId)
			v2 = v3
		elseif flag3 then
			return nil, { stage = "session_new", message = "session creation already started with a different model" }
		elseif flag4 then
			return nil, {
				stage = "session_new",
				message = "session creation already started with a different send configuration",
			}
		end
		if flag and callback ~= nil then
			v3.abandoners[callerCancelled] = true
		else
			v3.persistent = true
		end
		if flag2 then
			task.spawn(function()
				local success, result, v = pcall(createCasSession, model, nil, capture, function(): boolean
					if canAbandon(v3) then -- inferred equivalent call
						return true
					end
					v3.committed = true
					return false
				end, v3.chatOpenId)
				v3.sessionId = if success then result else nil
				v3.error = if success then v else { stage = "session_new", message = tostring(result) }
				v3.done = true
				if v2 == v3 then
					v2 = nil
				end
			end)
		end
		while not v3.done and not callerCancelled() do -- inferred equivalent call
			task.wait()
		end

		if callerCancelled() or v3.sessionId ~= nil and v3.sessionId ~= sessionScalarState2.getCasSessionId(false) then -- inferred equivalent call
			return nil, nil
		end
		return v3.sessionId, v3.error
	end

	local function prepareSession(data)
		local sendChatOpenId = if FFlagBuildExperienceChatOpenId then getSendChatOpenId() else nil -- inferred equivalent call

		local capture
		if data ~= nil and data.sendConfiguration ~= nil then
			capture = sendConfiguration.capture(data.sendConfiguration.tier, data.sendConfiguration.experiment)
		end

		local model
		if capture ~= nil then
			model = capture.tier
		elseif data ~= nil then
			model = data.model
		end

		assert(capture == nil or data == nil or data.model == nil or data.model == model, "conflicting model tiers")

		local thisGeneration = generation
		local function isCancelled() -- 3 equivalent calls inferred from this helper
			return thisGeneration ~= generation or data ~= nil and data.isCancelled ~= nil and data.isCancelled()
		end

		if isCancelled() then -- inferred equivalent call
			return nil, nil
		end

		if capture == nil then
			captureSessionNewExperiment() -- inferred equivalent call
		end
		local casSessionId = sessionScalarState2.getCasSessionId(false)
		if casSessionId == nil then
			if
				v2 ~= nil
				and v2.generation == thisGeneration
				and model ~= nil
				and model ~= v2.model
				and not isReplaceable(v2) -- inferred equivalent call
			then
				return
					nil,
					{ stage = "session_new", message = "session creation already started with a different model" }
			end

			return ensureCasSession(
				model,
				if data ~= nil then data.isCancelled else nil,
				capture,
				capture ~= nil,
				sendChatOpenId
			)
		end
		local casSession, v = ensureCasSession(nil, isCancelled, capture, nil, sendChatOpenId)
		if isCancelled() then -- inferred equivalent call
			return nil, nil
		end
		if casSession == nil then
			return nil, v
		end
		local session = loadSession(casSessionId, nil, isCancelled)
		if isCancelled() then -- inferred equivalent call
			return nil, nil
		end
		if session.status ~= "succeeded" then
			local fundingError
			local fundingDetails
			if FFlagDataHydrationAccountReset then
				fundingError, fundingDetails = getFundingError(session)
			end

			return nil, {
				stage = "session_load",
				message = session.error,
				errorCode = session.errorCode,
				fundingReason = fundingError,
				fundingDetails = fundingDetails,
				requestFailure =
					if FFlagBuildExperiencePromptFailureTelemetry then classifyRequestFailure(session) else nil,
			}
		end

		noteHistorySequenceIds(historyPageUtils.getSessionLoadHistory(session.result)) -- inferred equivalent call
		return casSessionId, nil
	end

	local sendPrompt2 = sendPrompt.createSendPrompt({
		ensureInitialized = ensureInitialized,
		ensureCasSession = ensureCasSession,
		getSendChatOpenId = getSendChatOpenId,
		getLatestObservedHistorySequenceId = function()
			return sessionScalarState2.getLatestObservedHistorySequenceId(false)
		end,
		noteTurnSequenceIds = noteTurnSequenceIds,
		startPollingTurnFromHistory = historyPolling2.startPollingTurnFromHistory,
		getAssistantTurnSequence = function()
			return sessionScalarState2.getAssistantTurnSequence(false)
		end,
		incrementAssistantTurnSequence = sessionScalarState2.incrementAssistantTurnSequence,

		sessionPrompt = function(self, player)
			local experiment = if FFlagDataHydrationAccountReset and player ~= nil
				then player.experiment
				elseif experimentOverride.isEnabled() then experimentOverride.getPromptExperiment(getExperimentKey()) -- inferred equivalent call
				else nil

			local sessionPrompt = deps.sessionPrompt({
				sessionId = self.sessionId,
				prompt = self.prompt,
				model = if FFlagDataHydrationAccountReset then self.model else nil,
				_meta = self._meta,
				experiment = experiment,
			})
			if FFlagDataHydrationAccountReset then
				local key = experimentOverride.getKey(self.sessionId)

				if experiment ~= nil then
					return sessionPrompt, function()
						if
							(sessionPrompt.isCurrentOwner == nil or sessionPrompt.isCurrentOwner())
							and sendConfiguration.sameExperiment(
								experimentOverride.getPromptExperiment(key),
								experiment
							)
						then
							experimentOverride.consumePending(key)
						end
					end
				end
				return sessionPrompt, nil
			end
			if experiment ~= nil then
				experimentOverride.consumePending(getExperimentKey()) -- inferred equivalent call
			end
			return sessionPrompt, nil
		end,
		setActiveStop = function(activeStop)
			currentActiveStop = activeStop
		end,
	})

	local function getActiveTurnHandle()
		local casSessionId = sessionScalarState2.getCasSessionId(false)
		if casSessionId == nil then
			return nil
		end
		return deps.getActiveTurnHandle(casSessionId)
	end

	local function submitActiveToolResult(content, flag: boolean?, turnId: number?, referenceId: string?)
		local casSessionId = sessionScalarState2.getCasSessionId(false)
		if casSessionId == nil then
			return nil
		end
		return deps.submitToolResult({
			sessionId = casSessionId,
			turnId = turnId,
			referenceId = referenceId,
			content = content,
			isError = flag ~= nil and flag,
		})
	end

	local function stopActiveTurn()
		if currentActiveStop ~= nil then
			currentActiveStop()
		end
	end

	return {
		getModels = sessionScalarState2.getModels,
		hasObservedModels = sessionScalarState2.hasObservedModels,
		getQueueCapability = sessionScalarState2.getQueueCapability,
		prepareSession = if FFlagDataHydrationAccountReset then prepareSession else nil,
		universeId = universeId,
		placeId = placeId,
		getCasSessionId = function()
			return sessionScalarState2.getCasSessionId(false)
		end,
		setCasSessionId = setCasSessionIdInternal,
		setPendingExperimentKey = function(pendingExperimentKey: string?)
			currentPendingExperimentKey = pendingExperimentKey
			if FFlagDataHydrationAccountReset and experimentOverride.isEnabled() then
				experimentOverride.move(
					pendingExperimentKey,
					experimentOverride.getKey(sessionScalarState2.getCasSessionId(false))
				)
			end
		end,
		hasLoadedHistory = function()
			return sessionScalarState2.getHasLoadedHistory(false)
		end,
		markHistoryLoaded = sessionScalarState2.markHistoryLoaded,
		getNextHistoryPageToken = function()
			return sessionScalarState2.getNextHistoryPageToken(false)
		end,
		getMergedHistory = signal,
		ingestRealtimeUpdate = ingestRealtimeUpdate,
		mergeHistoryPage = mergeHistoryPage,
		refreshSession = historyLoader2.refreshSession,
		loadOlderHistory = historyLoader2.loadOlderHistory,
		requestOlderHistoryWhile = historyLoader2.requestOlderHistoryWhile,
		sendPrompt = function(player)
			if not FFlagDataHydrationAccountReset or player.sendConfiguration == nil then
				captureSessionNewExperiment() -- inferred equivalent call
			end
			return sendPrompt2.sendPrompt(player)
		end,
		stopActiveTurn = stopActiveTurn,
		submitActiveToolResult = submitActiveToolResult,
		getActiveTurnHandle = getActiveTurnHandle,
		startPollingActiveTurn = function(casSessionId)
			local casSessionId2 = sessionScalarState2.getCasSessionId(false)
			if casSessionId2 == nil then
				return function() end
			end
			return historyPolling2.startPollingActiveTurn(casSessionId2, casSessionId)
		end,
	}
end

return createChatSession