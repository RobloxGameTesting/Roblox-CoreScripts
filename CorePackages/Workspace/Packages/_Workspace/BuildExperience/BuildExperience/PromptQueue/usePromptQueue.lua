local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local PromptQueueLog = require(script.Parent.PromptQueueLog)
local PromptQueueSenderTypes = require(script.Parent.PromptQueueSenderTypes)
local PromptQueueTypes = require(script.Parent.PromptQueueTypes)
local PromptQueueUiTypes = require(script.Parent.PromptQueueUiTypes)
local createServerQueuePersistence = require(script.Parent.createServerQueuePersistence)
local createServerQueueSendNow = require(script.Parent.createServerQueueSendNow)
local resolvePromptQueueUserId = require(script.Parent.resolvePromptQueueUserId)
local serverQueueItems = require(script.Parent.serverQueueItems)
local serverQueueStoreRegistry = require(script.Parent.serverQueueStoreRegistry)
local usePromptQueueComposerBridge = require(script.Parent.usePromptQueueComposerBridge)
local createServerQueueTelemetry = require(BuildExperience.Telemetry.createServerQueueTelemetry)
local FFlagBuildExperiencePromptQueueEdit = require(BuildExperience.Flags.FFlagBuildExperiencePromptQueueEdit)
local FFlagBuildExperiencePromptQueueSteer = require(BuildExperience.Flags.FFlagBuildExperiencePromptQueueSteer)

local serverQueueMode = CreatorAgentChat.ServerQueue.serverQueueMode

local currents = {
	edit = "Couldn't edit. Try again.",
	send_now = "Couldn't send now. Try again.",
	resume = "Couldn't resume. Try again.",
}

local signal = Signals.createSignal(nil)
local signal2 = Signals.createSignal(nil)

local function defaultDelay(duration: number, callback)
	local thread = task.delay(duration, callback)
	return function()
		pcall(task.cancel, thread)
	end
end

local function useExpiringFlag(seconds: number, delay)
	local state, setState = React.useState(false)
	local ref = React.useRef(0)
	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(true)
	React.useEffect(function()
		ref3.current = true
		return function()
			ref3.current = false
			if ref2.current ~= nil then
				ref2.current()
				ref2.current = nil
			end
		end
	end, {})
	local callback = React.useCallback(function(flag: boolean)
		ref.current += 1
		local current = ref.current
		if ref2.current ~= nil then
			ref2.current()
			ref2.current = nil
		end
		if not ref3.current then
			return
		end
		setState(flag)
		if flag then
			ref2.current = delay(seconds, function()
				if ref.current == current and ref3.current then
					ref2.current = nil
					setState(false)
				end
			end)
		end
	end, { seconds, delay })
	return state, callback
end

local function trimMessage(text: string) -- 3 equivalent calls inferred from this helper
	return (string.gsub(text, "^%s*(.-)%s*$", "%1"))
end

local function defaultCreateStore(name, log) -- 1 equivalent call inferred from this helper
	return function(userId: number, sessionId: string)
		local serverQueuePersistence = createServerQueuePersistence({
			userId = userId,
			sessionId = sessionId,
			log = log,
		})
		local queueTransport = CreatorAgentChat.ServerQueue.createQueueTransport(name, {
			sessionId = sessionId,
			application = "build-on-mobile",
		})
		local serverQueueStore = CreatorAgentChat.ServerQueue.createServerQueueStore({
			transport = queueTransport,
			persistence = serverQueuePersistence,
			log = log,
		})
		return { store = serverQueueStore, persistence = serverQueuePersistence }
	end
end

local function toRestoredItem(data, clientCopy)
	local queueItem = serverQueueItems.toQueueItem({
		id = data.id,
		text = data.text,
		resources = data.resources,
		images = data.images,
	})
	if clientCopy ~= nil then
		queueItem.images = if #clientCopy.images > 0 then clientCopy.images else nil
		if #clientCopy.resourceAttachments > 0 then
			queueItem.resourceAttachments = clientCopy.resourceAttachments
		else
			queueItem.resourceAttachments = nil
		end
	end
	return queueItem
end

local function usePromptQueue(data, data2)
	SignalsReact.useSignalState(serverQueueMode.getUnavailableReason)
	local current =
		if data2.enabled ~= nil then data2.enabled else serverQueueMode.isActive(data.serverQueueCapability, false)
	local promptQueueSender = data.promptQueueSender
	local casSessionId = if current and promptQueueSender ~= nil then promptQueueSender.casSessionId else nil
	if casSessionId == "" then
		casSessionId = nil
	end
	local userId = React.useMemo(function()
		return data2.userId or resolvePromptQueueUserId()
	end, { data2.userId })
	local log = data2.log or PromptQueueLog.print
	local registry = data2.registry or serverQueueStoreRegistry.default
	local result = React.useMemo(
		function()
			if not current then
				return nil
			end
			if data2.getRpcStore ~= nil then
				return (data2.getRpcStore())
			end
			return (CreatorAgentChat.getCreatorAgentChatStore())
		end,
		{ current, data2.getRpcStore }
	)

	local telemetry = React.useMemo(function()
		return data2.telemetry or createServerQueueTelemetry({
			universeId = data2.universeId,
			conversationId = function()
				return casSessionId
			end,
		})
	end, { data2.telemetry, data2.universeId, casSessionId })
	local ref = React.useRef(telemetry)
	ref.current = telemetry
	local ref2 = React.useRef(current)
	ref2.current = current
	local function track(text: string, p) -- 15 equivalent calls inferred from this helper
		ref.current.track(text, p)
	end

	local state, setState = React.useState(nil)

	React.useEffect(function()
		if casSessionId == nil or result == nil then
			setState(nil)
			return
		end
		local currentCasSessionId = casSessionId
		local createStore = data2.createStore or defaultCreateStore(result, log) -- inferred equivalent call

		local result2 = registry.acquire(userId, currentCasSessionId, function()
			local store = createStore(userId, currentCasSessionId)
			return store.store, store
		end)
		setState(result2)
		return function()
			local flag = result2.holders == 1
			if flag then
				local state = result2.store.getState(false)
				if state.outboxCount > 0 or #state.items > 0 then
					track("abandoned", { count = tostring(#state.items), unsent = tostring(state.outboxCount) }) -- inferred equivalent call
				end
			end
			registry.release(result2)
			setState(nil)

			if flag and not ref2.current then
				local outboxCount = result2.store.getState(false).outboxCount
				if outboxCount > 0 then
					track("abandoned", { unsent = tostring(outboxCount), reason = "queue_off" }) -- inferred equivalent call
				end
				local extra = result2.extra
				extra.persistence.save({})
			end
		end
	end, { registry, userId, casSessionId, result, data2.createStore, log, setState })
	local store = if state ~= nil then state.store else nil
	local ref3 = React.useRef(store)
	ref3.current = store
	local signalState = SignalsReact.useSignalState(if store ~= nil then store.getState else signal)

	local ref4 = React.useRef(promptQueueSender)
	ref4.current = promptQueueSender
	local ref5 = React.useRef(data.isAssistantResponding)
	ref5.current = data.isAssistantResponding

	local current2 = signalState ~= nil
		and (#signalState.items > 0 or signalState.inflight ~= nil or signalState.outboxCount > 0)
	local ref6 = React.useRef(current2)
	ref6.current = current2

	local appLifecycle = data2.appLifecycle or game:GetService("AppLifecycleObserverService")
	local state2, setState2 = React.useState(true)
	React.useEffect(function()
		if store == nil then
			return
		end
		local onHideConnection = appLifecycle.OnHide:Connect(function()
			setState2(false)
		end)
		local onUnhideConnection = appLifecycle.OnUnhide:Connect(function()
			setState2(true)
			store.retryNow("unhide")
		end)

		store.retryNow("mount")
		return function()
			onHideConnection:Disconnect()
			onUnhideConnection:Disconnect()
		end
	end, { store, appLifecycle })

	local isVisible = state2 and data2.isVisible ~= false
	local isAssistantResponding = data.isAssistantResponding
	React.useEffect(function()
		if store == nil then
			return
		end
		store.setPollContext({ visible = isVisible, turnRunning = isAssistantResponding })
	end, { store, isVisible, isAssistantResponding })

	local ref7 = React.useRef(isAssistantResponding)
	React.useEffect(function()
		local fn
		if ref7.current and not isAssistantResponding and store ~= nil then
			store.refresh("turn_end")
			if ref6.current then
				fn = (data2.delay or defaultDelay)(2, function()
					store.refresh("turn_end_follow_up")
				end)
			end
		end
		ref7.current = isAssistantResponding
		return function()
			if fn ~= nil then
				fn()
			end
		end
	end, { store, isAssistantResponding, data2.delay })

	local ref8 = React.useRef(isAssistantResponding)
	React.useEffect(function()
		local fn
		if not ref8.current and isAssistantResponding and store ~= nil and ref6.current then
			store.refresh("turn_start")
			fn = (data2.delay or defaultDelay)(1.5, function()
				store.refresh("turn_start_follow_up")
			end)
		end
		ref8.current = isAssistantResponding
		return function()
			if fn ~= nil then
				fn()
			end
		end
	end, { store, isAssistantResponding, data2.delay })

	local current3 = SignalsReact.useSignalState(
		if result ~= nil and result.getRtnConnectionState ~= nil then result.getRtnConnectionState else signal2
	)

	local ref9 = React.useRef(current3)
	React.useEffect(function()
		local current = ref9.current
		ref9.current = current3
		if store ~= nil and current3 == "Connected" and current ~= nil and current ~= "Connected" then
			store.retryNow("rtn_reconnect")

			local refCurrent = ref4.current
			if refCurrent ~= nil and refCurrent.refreshHistory ~= nil then
				refCurrent.refreshHistory()
			end
		end
	end, { store, current3 })

	local promptQueueComposerBridge = usePromptQueueComposerBridge(data)
	local putBackInComposer = promptQueueComposerBridge.putBackInComposer
	local ref10 = React.useRef(nil)
	React.useEffect(function()
		if store == nil or casSessionId == nil then
			return
		end
		local serverQueueSendNow = createServerQueueSendNow({
			store = store,
			getSender = function()
				return ref4.current
			end,
			onQueueOff = function(p: string)
				CreatorAgentChat.ServerQueue.serverQueueMode.markUnavailable(`claim_{p}`)
				track("unavailable", { reason = `claim_{p}` }) -- inferred equivalent call
			end,
			delay = data2.delay,
			emit = function(text: string, p)
				track(string.lower((string.gsub(text, "^QUEUE_", ""))), p) -- inferred equivalent call
			end,
			log = log,
		})
		ref10.current = serverQueueSendNow
		return function()
			serverQueueSendNow.destroy()
			if ref10.current == serverQueueSendNow then
				ref10.current = nil
			end
		end
	end, { store, casSessionId, data2.delay, log })

	local current4 = if signalState ~= nil then #signalState.items + (signalState.inflight ~= nil and 1 or 0) else 0
	local ref11 = React.useRef(current4)
	local ref12 = React.useRef(false)
	React.useEffect(function()
		local current = ref11.current
		ref11.current = current4
		if current <= current4 then
			return
		end
		if ref12.current then
			ref12.current = false
			return
		end
		local refCurrent = ref4.current
		if refCurrent ~= nil and refCurrent.refreshHistory ~= nil and not ref5.current then
			log("[ServerQueue] the server took a prompt: reading the history")
			refCurrent.refreshHistory()
		end
	end, { current4, log })

	React.useEffect(function()
		if store == nil then
			return
		end
		return store.subscribeEvents(function(options)
			if options.kind == "rejected" and options.item ~= nil then
				local clientCopy = options.clientCopy
				local restoredItem = toRestoredItem(options.item, clientCopy)

				task.defer(putBackInComposer, { restoredItem })
				log(`[ServerQueue] restored_rejected outcome={options.outcome or "unknown"}`)
				track("enqueued", { rejected = options.outcome or "unknown" }) -- inferred equivalent call
			elseif options.kind == "disabled" then
				CreatorAgentChat.ServerQueue.serverQueueMode.markUnavailable(options.reason or "disabled")
				track("unavailable", { reason = options.reason or "disabled" }) -- inferred equivalent call
			elseif options.kind == "outbox_dropped" then
				log(`[ServerQueue] outbox_dropped outcome={options.outcome or "unknown"}`)
				track("outbox_dropped", { outcome = options.outcome or "unknown" }) -- inferred equivalent call
			end
		end)
	end, { store, putBackInComposer, log })

	local ref13 = React.useRef(nil)

	local callback = React.useCallback(function(p: string): boolean
		if store == nil then
			return false
		end
		local prompt = promptQueueComposerBridge.readPrompt(p)
		if prompt == nil then
			return false
		end

		local state = store.getState(false)
		local v = state.paused and #state.items == 0 and state.inflight == nil and state.outboxCount == 0
		local success, result = store.enqueue(
			serverQueueItems.toNewItem(
				prompt.text,
				prompt.images,
				prompt.resourceAttachments
			)
		)
		if not success then
			log(`[ServerQueue] queue_rejected reason={result or "unknown"}`)
			return false
		end
		promptQueueComposerBridge.clearComposer()
		if v then
			store.resume()
		end
		local current = ref13.current
		ref13.current = nil
		if current ~= nil and result ~= nil then
			store.move(result, current.index)
			if current.resumeAfter then
				store.resumeInOrder()
			end
		end
		track("enqueued", { pending = tostring(#store.getState(false).items) }) -- inferred equivalent call
		return true
	end, { store, promptQueueComposerBridge.readPrompt, promptQueueComposerBridge.clearComposer, log })

	local current5, setCurrent = React.useState(0)
	React.useEffect(function()
		local setQueueRefusalHandler = data.setQueueRefusalHandler
		if setQueueRefusalHandler == nil or store == nil then
			return
		end
		setQueueRefusalHandler(function()
			store.refresh("queue_nonempty")
			setCurrent(function(x: number)
				return x + 1
			end)
		end)
		return function()
			setQueueRefusalHandler(nil)
		end
	end, { store, data.setQueueRefusalHandler })
	local ref14 = React.useRef(0)
	React.useEffect(function()
		if current5 == ref14.current then
			return
		end
		ref14.current = current5
		callback(trimMessage(data.composerText:getValue())) -- inferred equivalent call
	end, { current5, callback, data.composerText })

	local canSendWhileResponding = data.canSendWhileResponding

	local ref15 = React.useRef(false)
	local wasLastSendQueued = React.useCallback(function()
		return ref15.current
	end, {})
	local onSend = React.useCallback(
		function(callback2)
			ref15.current = false

			if canSendWhileResponding then
				return data.sendMessage(callback2)
			end
			if isAssistantResponding or current2 then
				local current = callback(trimMessage(data.composerText:getValue())) -- inferred equivalent call
				ref15.current = current
				return current
			end
			return data.sendMessage(callback2)
		end,
		{
			data.composerText,
			data.sendMessage,
			canSendWhileResponding,
			isAssistantResponding,
			current2,
			callback,
		}
	)

	local callback2 = React.useCallback(function()
		return callback(trimMessage(data.composerText:getValue())) -- inferred equivalent call
	end, { callback, data.composerText })

	local onRemove = React.useCallback(function(path: string)
		if store ~= nil then
			ref12.current = true
			store.remove(path)
			track("removed", {}) -- inferred equivalent call
		end
	end, { store })

	local onMove = React.useCallback(function(p: string, p2: number)
		if store ~= nil then
			store.move(p, p2)
			track("reordered", {}) -- inferred equivalent call
		end
	end, { store })

	local ref16 = React.useRef(nil)

	local ref17 = React.useRef(false)

	local expiringFlag, callback3 = useExpiringFlag(4, data2.delay or defaultDelay)
	local ref18 = React.useRef(nil)
	local callback4 = React.useCallback(function(key: string)
		ref18.current = currents[key]
		callback3(true)
	end, { callback3 })

	local busy, setBusy = React.useState(nil)
	local ref19 = React.useRef(0)
	local ref20 = React.useRef(nil)
	local ref21 = React.useRef(true)
	React.useEffect(function()
		ref21.current = true
		return function()
			ref21.current = false
			if ref20.current ~= nil then
				ref20.current()
				ref20.current = nil
			end
		end
	end, {})
	local callback5 = React.useCallback(function()
		ref19.current += 1
		if ref20.current ~= nil then
			ref20.current()
			ref20.current = nil
		end
		if ref21.current then
			setBusy(nil)
		end
	end, {})
	local callback6 = React.useCallback(function(kind: string, itemId: string?)
		ref19.current += 1
		local current = ref19.current
		if ref20.current ~= nil then
			ref20.current()
		end
		setBusy({ kind = kind, itemId = itemId })
		local function arm() -- 1 equivalent call inferred from this helper
			ref20.current = (data2.delay or defaultDelay)(15, function()
				if ref19.current ~= current then
					return
				end

				local refCurrent = ref10.current
				if kind == "send_now" and refCurrent ~= nil and refCurrent.isInFlight() then
					arm()
					return
				end

				if kind == "send_now" then
					ref16.current = nil
				end
				callback4(kind)
				callback5()
			end)
		end
		arm() -- inferred equivalent call
	end, { callback5, callback4, data2.delay })

	local expiringFlag2, callback7 = useExpiringFlag(20, data2.delay or defaultDelay)
	local ref22 = React.useRef(nil)
	local ref23 = React.useRef(false)

	local expiringFlag3, callback8 = useExpiringFlag(8, data2.delay or defaultDelay)

	local ref24 = React.useRef(false)

	React.useEffect(function()
		return function()
			callback7(false)
			callback8(false)
			callback3(false)
			ref22.current = nil
			ref13.current = nil
			ref16.current = nil
			callback5()
		end
	end, { store, callback7, callback8, callback3, callback5 })

	local v = if data2.editEnabled ~= nil then data2.editEnabled else FFlagBuildExperiencePromptQueueEdit
	local isComposerFilled = promptQueueComposerBridge.isComposerFilled

	React.useEffect(function()
		local current = ref13.current
		if current == nil then
			return
		end
		if isComposerFilled then
			current.sawComposerFilled = true
		elseif current.sawComposerFilled then
			ref13.current = nil
		end
	end, { isComposerFilled })

	local callback9 = React.useCallback(
		function(id: string)
			if store == nil then
				return
			end
			if isComposerFilled then
				log(`[ServerQueue] edit_refused id={id} reason=composer_filled`)
				return
			end
			callback6("edit", id)
			local state = store.getState(false)
			local foundKey = 1
			for k, item in state.items do
				if item.id == id then
					foundKey = k
				end
			end
			local resumeAfter = not state.paused
			local function take() -- 2 equivalent calls inferred from this helper
				store.takeForEdit(id, function(data, p)
					callback5()
					if data == nil then
						log(`[ServerQueue] edit_refused id={id} outcome={p}`)
						callback4("edit")
						if resumeAfter then
							store.resume()
						end
						return
					end
					putBackInComposer({ toRestoredItem(data, store.getClientCopy(id)) })

					if #state.items <= 1 then
						if resumeAfter then
							store.resume()
						end
					else
						ref13.current = { index = foundKey, resumeAfter = resumeAfter, sawComposerFilled = false }
					end
					track("edited", {}) -- inferred equivalent call
					promptQueueComposerBridge.focusComposer()
				end)
			end
			if resumeAfter then
				store.pause("stopped", function(_: string)
					take() -- inferred equivalent call
				end)
			else
				take() -- inferred equivalent call
			end
		end,
		{
			store,
			isComposerFilled,
			putBackInComposer,
			promptQueueComposerBridge.focusComposer,
			log,
			callback6,
			callback5,
			callback4,
		}
	)

	local v2
	if data2.steerEnabled ~= nil then
		v2 = data2.steerEnabled
	else
		v2 = FFlagBuildExperiencePromptQueueSteer
	end

	local paused = signalState ~= nil and signalState.paused
	local canStop = promptQueueSender ~= nil and promptQueueSender.stop ~= nil and promptQueueSender.canStop == true
	local canStop2 = v2
		and store ~= nil
		and promptQueueSender ~= nil
		and not canSendWhileResponding
		and (isAssistantResponding and canStop or paused and not isAssistantResponding)

	local function fn(current: string, depth: number)
		if ref16.current ~= current then
			return
		end
		local refCurrent = ref10.current
		if refCurrent ~= nil and refCurrent.send(current, ref17.current) then
			ref16.current = nil
			return
		end
		if depth >= 20 then
			ref16.current = nil
			return
		end
		(data2.delay or defaultDelay)(0.5, function()
			fn(current, depth + 1)
		end)
	end
	local callback10 = React.useCallback(function(current: string)
		local refCurrent = ref4.current
		if not canStop2 or store == nil or refCurrent == nil then
			return
		end
		local current6 = ref5.current
		if current6 and refCurrent.stop == nil then
			return
		end

		local flag = false
		local state = store.getState(false)
		for _, item in state.items do
			if item.id == current then
				flag = item.isPending ~= true
				break
			end
		end
		if not flag then
			log(`[ServerQueue] send_now_refused id={current} reason=not_confirmed`)
			return
		end
		callback6("send_now", current)
		store.move(current, 1)
		ref17.current = not store.getState(false).paused
		ref16.current = current

		if current6 and ref17.current then
			ref22.current = current
			ref23.current = false
			ref24.current = false
			callback7(true)
		end
		track("send_now", {}) -- inferred equivalent call
		if current6 then
			refCurrent.stop()
		else
			fn(current, 1)
		end
	end, { canStop2, store, callback6, callback7, log })
	React.useEffect(function()
		local current = ref16.current
		if current == nil or isAssistantResponding then
			return
		end
		fn(current, 1)
	end, { isAssistantResponding, store })

	React.useEffect(function()
		if busy == nil then
			return
		end
		if busy.kind == "send_now" then
			local flag = busy.itemId ~= nil and signalState ~= nil
			if flag and signalState ~= nil then
				for _, item in signalState.items do
					if item.id == busy.itemId then
						flag = false
						break
					end
				end
			end
			local current = ref10.current
			local flag2 = ref16.current == nil and (current == nil or not current.isInFlight())
			if flag or flag2 then
				if not flag then
					callback4("send_now")
				end
				callback5()
			end
		elseif busy.kind == "resume" and signalState ~= nil and not signalState.paused then
			callback5()

			if #signalState.items > 0 and signalState.inflight == nil and not ref5.current then
				callback8(true)
			end
		end
	end, { busy, signalState, callback5, callback8, callback4 })

	React.useEffect(function()
		if not expiringFlag3 then
			return
		end
		if
			signalState == nil
			or signalState.inflight ~= nil
			or isAssistantResponding
			or #signalState.items == 0
			or signalState.paused
		then
			callback8(false)
		end
	end, { expiringFlag3, signalState, isAssistantResponding, callback8 })

	React.useEffect(function()
		local current = ref22.current
		if not expiringFlag2 or current == nil or signalState == nil then
			return
		end
		if signalState.paused then
			if signalState.pauseReason ~= "stopped" then
				callback7(false)
				return
			end
			ref23.current = true
		elseif ref23.current then
			callback7(false)
			return
		end
		local found = false
		for _, item in signalState.items do
			if item.id == current then
				found = true
				break
			end
		end
		if not found then
			if isAssistantResponding then
				ref24.current = true
			elseif ref24.current then
				callback7(false)
			end
			return
		end
		local refCurrent = ref10.current
		if ref16.current == nil and (refCurrent == nil or not refCurrent.isInFlight()) then
			callback7(false)
		end
	end, { expiringFlag2, signalState, isAssistantResponding, callback7 })

	local callback11 = React.useCallback(function()
		if store ~= nil then
			callback6("resume", nil)
			store.resume()
			track("resumed", {}) -- inferred equivalent call
		end
	end, { store, callback6 })

	local pauseReason = if signalState ~= nil and signalState.paused then signalState.pauseReason or "unknown" else nil
	local ref25 = React.useRef(pauseReason)
	React.useEffect(function()
		if pauseReason ~= nil and ref25.current ~= pauseReason then
			track("paused", { reason = pauseReason }) -- inferred equivalent call
		end
		ref25.current = pauseReason
	end, { pauseReason })

	React.useEffect(function()
		if store ~= nil then
			track("mode", { mode = "server" }) -- inferred equivalent call
		end
	end, { store })

	if promptQueueSender == nil or store == nil or signalState == nil then
		return nil
	end
	local flag = pauseReason ~= nil and not (expiringFlag2 and pauseReason == "stopped")

	local items = {}
	for number, item in signalState.items do
		table.insert(items, {
			id = item.id,
			number = number,
			text = item.text,
			attachmentCount = serverQueueItems.countAttachments(item),
			isPending = if item.isPending then true else nil,
		})
	end
	return {
		items = items,
		onRemove = onRemove,
		queuesWhileResponding = not canSendWhileResponding,
		onQueue = if (isAssistantResponding or current2) and not canSendWhileResponding then callback2 else nil,
		onEdit = if v then callback9 else nil,
		isEditDisabled = v and isComposerFilled,
		onSteer = if canStop2 then callback10 else nil,
		onMove = onMove,
		onSend = onSend,
		wasLastSendQueued = wasLastSendQueued,
		paused = if flag then { reason = signalState.pauseReason } else nil,
		onResume = if flag then callback11 else nil,
		busy = busy,
		notice = if expiringFlag then ref18.current else nil,
		isDispatching = if signalState.inflight ~= nil or expiringFlag3 then true else nil,
	}
end

return usePromptQueue