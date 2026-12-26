local NotificationsOrchestrator = script:FindFirstAncestor("NotificationsOrchestrator")
local parent = NotificationsOrchestrator.Parent

local Signals = require(parent.Signals)
local SignalsUtils = require(parent.SignalsUtils)
local createSessionScopedSignal = SignalsUtils.createSessionScopedSignal
local LocalUserIdStore = require(parent.LocalUserIdStore).LocalUserIdStore

local OrchestratorDebugLogger = require(NotificationsOrchestrator.Internal.OrchestratorDebugLogger)
local ExposureTracker = require(NotificationsOrchestrator.Internal.ExposureTracker)

local FFlagEnableNotificationsOrchestratorUnifiedLogging = require(NotificationsOrchestrator.Flags.FFlagEnableNotificationsOrchestratorUnifiedLogging)
local evaluate = require(NotificationsOrchestrator.Internal.evaluate)
local SlotGroupBySlotId = require(NotificationsOrchestrator.Config.SlotGroupBySlotId)
local SlotConfigBySlotId = require(NotificationsOrchestrator.Config.SlotConfigBySlotId)
local getSlotConfig = SlotConfigBySlotId.getSlotConfig
local slotConfigBySlotId = SlotConfigBySlotId.SlotConfigBySlotId
local getSlotGroupConfig = require(NotificationsOrchestrator.Config.SlotGroupConfigByGroupId).getSlotGroupConfig
local Types = require(NotificationsOrchestrator.Types)

local RunService = game:GetService("RunService")

local function sendReportLog(p) -- 10 equivalent calls inferred from this helper
	pcall(function()
		local sendNotificationReportUnifiedEvent = require(NotificationsOrchestrator.Analytics.sendNotificationReportUnifiedEvent)
		sendNotificationReportUnifiedEvent.send(p)
	end)
end

local function reportLogFromEntry(data, eventType: string, reason: string?, actionId: string?) -- 7 equivalent calls inferred from this helper
	return {
		slot = data.slotId,
		eventType = eventType,
		reason = reason,
		actionId = actionId,
		handle = data.handle,
		lifecycleKey = data.lifecycleKey,
		source = data.source,
		itemId = data.itemId,
		itemType = data.itemType,
	}
end

local function createNotificationsStore()
	local dict = {}
	local activesByHandle = {}
	local byQueueKey = {}
	local count = 0
	local submissionOrder = 0
	local lastUserId = LocalUserIdStore.getCurrentUserId(false)

	local lastInExperienceShopOpen = false

	local function resetQueuesIfSessionChanged() -- 4 equivalent calls inferred from this helper
		local currentUserId = LocalUserIdStore.getCurrentUserId(false)
		if currentUserId == lastUserId then
			return
		end
		lastUserId = currentUserId
		table.clear(activesByHandle)
		table.clear(byQueueKey)
	end

	local function slotSignals(key) -- 4 equivalent calls inferred from this helper
		local entry = dict[key]
		if entry ~= nil then
			return entry
		end
		local sessionScopedSignal, setActive = createSessionScopedSignal(nil)
		local v = {
			getActive = sessionScopedSignal,
			setActive = setActive,
		}
		dict[key] = v
		return v
	end

	local function getActiveForSlot(p)
		return slotSignals(p).getActive -- inferred equivalent call
	end

	local function slotGroup(slotId) -- 2 equivalent calls inferred from this helper
		return SlotGroupBySlotId[slotId]
	end

	local function queueKeyForSlot(slotId): string -- 1 equivalent call inferred from this helper
		local slotGroup2 = slotGroup(slotId) -- inferred equivalent call
		if slotGroup2 ~= nil then
			return `group:{slotGroup2}`
		end
		return `slot:{slotId}`
	end

	local function getQueue(queueKey: string) -- 1 equivalent call inferred from this helper
		local entry = byQueueKey[queueKey]
		if entry ~= nil then
			return entry
		end
		local v = {
			active = nil,
			waiting = {},
		}
		byQueueKey[queueKey] = v
		return v
	end

	local function publish(active)
		local payload = active.payload
		if payload == nil then
			slotSignals(active.slotId).setActive(nil) -- inferred equivalent call
			return
		end
		slotSignals(active.slotId).setActive({ -- inferred equivalent call
			handle = active.handle,
			payload = payload,
		})
	end

	local function removeFromWaiting(waiting, value)
		for index, item in waiting do
			if item == value then
				table.remove(waiting, index)
				return
			end
		end
	end

	local function requestFrequency(data) -- 1 equivalent call inferred from this helper
		local lifecyclePolicy = data.lifecyclePolicy
		return if lifecyclePolicy ~= nil then lifecyclePolicy.frequency else nil
	end

	local function resolveFrequency(data)
		local frequency = requestFrequency(data) -- inferred equivalent call
		if frequency ~= nil then
			return frequency
		end

		local entry = slotConfigBySlotId[data.slotId]
		if entry ~= nil then
			local lifecycle = entry.lifecycle
			local frequency2 = if lifecycle ~= nil then lifecycle.frequency else nil
			if frequency2 ~= nil then
				return frequency2
			end
		end

		local slotGroup2 = slotGroup(data.slotId) -- inferred equivalent call
		if slotGroup2 ~= nil then
			return getSlotGroupConfig(slotGroup2).frequency
		end

		if entry ~= nil then
			return nil
		end

		local lifecycle = getSlotConfig(data.slotId).lifecycle
		return if lifecycle ~= nil then lifecycle.frequency else nil
	end

	local function resolveWindow(frequency) -- 1 equivalent call inferred from this helper
		local window = if frequency ~= nil then frequency.window else nil
		if window ~= nil then
			return window
		end
		return "forever"
	end

	local function isEligible(lifecycleKey, p, window) -- 3 equivalent calls inferred from this helper
		return evaluate(p, window, function()
			return ExposureTracker.getExposure(lifecycleKey, window)
		end, ExposureTracker.now())
	end

	local function describeWindow(window) -- 3 equivalent calls inferred from this helper
		if typeof(window) == "table" then
			return `rolling:{window.seconds}s`
		end
		return window
	end

	local function takeHighestPriority(waiting)
		local foundItem
		for i = #waiting, 1, -1 do
			local item = waiting[i]
			if lastInExperienceShopOpen and item.suppressWhileInExperienceShopOpen then
				activesByHandle[item.handle] = nil
				table.remove(waiting, i)
				if FFlagEnableNotificationsOrchestratorUnifiedLogging then
					sendReportLog(reportLogFromEntry(item, "suppressed")) -- inferred equivalent call
				end
			elseif isEligible(item.lifecycleKey, item.frequency, item.window) then -- inferred equivalent call
				local foundItem2 = foundItem
				local flag = foundItem2 == nil
					or item.priority > foundItem2.priority
					or item.priority == foundItem2.priority and item.submissionOrder < foundItem2.submissionOrder
				if flag then
					foundItem = item
				end
			else
				OrchestratorDebugLogger.logLazy(function(): string
					local frequency = item.frequency
					local maxImpressions = if frequency ~= nil then frequency.maxImpressions else nil
					local cooldownSeconds = if frequency ~= nil then frequency.cooldownSeconds else nil
					local count = ExposureTracker.getCount(item.lifecycleKey, item.window)
					return `drop ineligible: handle={item.handle} slotId={item.slotId} lifecycleKey={item.lifecycleKey} count={count} maxImpressions={maxImpressions} cooldownSeconds={cooldownSeconds} window={describeWindow(item.window)}` -- inferred equivalent call
				end)
				activesByHandle[item.handle] = nil
				table.remove(waiting, i)
				if FFlagEnableNotificationsOrchestratorUnifiedLogging then
					sendReportLog(reportLogFromEntry(item, "promoteDropped", "frequency")) -- inferred equivalent call
				end
			end
		end

		if foundItem == nil then
			return nil
		end
		removeFromWaiting(waiting, foundItem)
		return foundItem
	end

	local function removeEntry(active)
		activesByHandle[active.handle] = nil
		local entry = byQueueKey[active.queueKey]
		if entry == nil then
			OrchestratorDebugLogger.logLazy(function()
				return `remove: handle={active.handle} slotId={active.slotId} lifecycleKey={active.lifecycleKey} queue=missing`
			end)
			return
		end

		if entry.active ~= active then
			removeFromWaiting(entry.waiting, active)
			OrchestratorDebugLogger.logLazy(function()
				return `remove waiting: handle={active.handle} slotId={active.slotId} lifecycleKey={active.lifecycleKey}`
			end)
			return
		end

		entry.active = nil
		slotSignals(active.slotId).setActive(nil) -- inferred equivalent call
		local active2 = takeHighestPriority(entry.waiting)
		if active2 ~= nil then
			OrchestratorDebugLogger.logLazy(function()
				return `remove active: handle={active.handle} slotId={active.slotId} lifecycleKey={active.lifecycleKey} promote={active2.handle}`
			end)
			entry.active = active2
			publish(active2)
			return
		end

		OrchestratorDebugLogger.logLazy(function()
			return `remove active: handle={active.handle} slotId={active.slotId} lifecycleKey={active.lifecycleKey} slot=empty`
		end)
	end

	local function submit(data): string?
		resetQueuesIfSessionChanged() -- inferred equivalent call
		local enableOnStudio = data.enableOnStudio ~= nil and data.enableOnStudio
		if not enableOnStudio and RunService:IsStudio() then
			OrchestratorDebugLogger.logLazy(function()
				return `submit discarded: slotId={data.slotId} lifecycleKey={data.lifecycleKey} reason=studio`
			end)
			return nil
		end

		if lastInExperienceShopOpen and data.suppressWhileInExperienceShopOpen then
			OrchestratorDebugLogger.logLazy(function()
				return `submit discarded: slotId={data.slotId} lifecycleKey={data.lifecycleKey} reason=shopOpen`
			end)
			if FFlagEnableNotificationsOrchestratorUnifiedLogging then
				sendReportLog({ -- inferred equivalent call
					slot = data.slotId,
					eventType = "suppressed",
					lifecycleKey = data.lifecycleKey,
					source = data.source,
					itemId = data.itemId,
					itemType = data.itemType,
				})
			end
			return nil
		end

		OrchestratorDebugLogger.logLazy(function()
			return `submit: slotId={data.slotId} lifecycleKey={data.lifecycleKey}`
		end)

		local frequency = resolveFrequency(data)
		local window = resolveWindow(frequency) -- inferred equivalent call
		if not isEligible(data.lifecycleKey, frequency, window) then -- inferred equivalent call
			OrchestratorDebugLogger.logLazy(function(): string
				local maxImpressions = if frequency ~= nil then frequency.maxImpressions else nil
				local cooldownSeconds = if frequency ~= nil then frequency.cooldownSeconds else nil
				local count = ExposureTracker.getCount(data.lifecycleKey, window)
				return `submit discarded: slotId={data.slotId} lifecycleKey={data.lifecycleKey} count={count} maxImpressions={maxImpressions} cooldownSeconds={cooldownSeconds} window={describeWindow(window)}` -- inferred equivalent call
			end)
			if FFlagEnableNotificationsOrchestratorUnifiedLogging then
				sendReportLog({ -- inferred equivalent call
					slot = data.slotId,
					eventType = "submitDropped",
					reason = "frequency",
					lifecycleKey = data.lifecycleKey,
					source = data.source,
					itemId = data.itemId,
					itemType = data.itemType,
				})
			end
			return nil
		end

		count += 1
		submissionOrder += 1
		local handle = tostring(count)
		local active = {
			handle = handle,
			slotId = data.slotId,
			lifecycleKey = data.lifecycleKey,
			window = window,
			frequency = frequency,
			priority = if data.priority ~= nil then data.priority else 0,
			payload = data.slotDisplayPayload,
			source = if FFlagEnableNotificationsOrchestratorUnifiedLogging then data.source else nil,
			itemId = if FFlagEnableNotificationsOrchestratorUnifiedLogging then data.itemId else nil,
			itemType = if FFlagEnableNotificationsOrchestratorUnifiedLogging then data.itemType else nil,
			submissionOrder = submissionOrder,
			queueKey = queueKeyForSlot(data.slotId), -- inferred equivalent call
			suppressWhileInExperienceShopOpen = data.suppressWhileInExperienceShopOpen,
		}
		activesByHandle[handle] = active

		local queue = getQueue(active.queueKey) -- inferred equivalent call
		if queue.active ~= nil then
			local activeHandle = queue.active.handle
			OrchestratorDebugLogger.logLazy(function()
				return `submit queued: handle={handle} slotId={active.slotId} lifecycleKey={active.lifecycleKey} behind={activeHandle}`
			end)
			table.insert(queue.waiting, active)
			if FFlagEnableNotificationsOrchestratorUnifiedLogging then
				sendReportLog(reportLogFromEntry(active, "queued")) -- inferred equivalent call
			end
			return handle
		end

		OrchestratorDebugLogger.logLazy(function()
			return `submit shown: handle={handle} slotId={active.slotId} lifecycleKey={active.lifecycleKey}`
		end)
		queue.active = active
		publish(active)
		return handle
	end

	local function setInExperienceShopOpen(inExperienceShopOpen: boolean)
		resetQueuesIfSessionChanged() -- inferred equivalent call
		if lastInExperienceShopOpen == inExperienceShopOpen then
			return
		end
		lastInExperienceShopOpen = inExperienceShopOpen
		if not inExperienceShopOpen then
			return
		end

		local actives = {}
		for _, active in activesByHandle do
			if active.suppressWhileInExperienceShopOpen then
				table.insert(actives, active)
			end
		end

		for _, active in actives do
			if activesByHandle[active.handle] ~= nil then
				removeEntry(active)
				if FFlagEnableNotificationsOrchestratorUnifiedLogging then
					sendReportLog(reportLogFromEntry(active, "suppressed")) -- inferred equivalent call
				end
			end
		end
	end

	local function revoke(key)
		resetQueuesIfSessionChanged() -- inferred equivalent call
		OrchestratorDebugLogger.logLazy(function()
			return `revoke: handle={key}`
		end)
		local active = activesByHandle[key]
		if active == nil then
			OrchestratorDebugLogger.logLazy(function()
				return `revoke ignored: handle={key}`
			end)
			return
		end
		removeEntry(active)
		if FFlagEnableNotificationsOrchestratorUnifiedLogging then
			sendReportLog(reportLogFromEntry(active, "revoked")) -- inferred equivalent call
		end
	end

	local function report(slot, lifecycleKey, data)
		resetQueuesIfSessionChanged() -- inferred equivalent call
		OrchestratorDebugLogger.logLazy(function()
			return `report: slot={slot} key={lifecycleKey} event={data.type}`
		end)

		if data.type == "suppressed" then
			if FFlagEnableNotificationsOrchestratorUnifiedLogging then
				sendReportLog({ -- inferred equivalent call
					slot = slot,
					eventType = "suppressed",
					lifecycleKey = lifecycleKey,
				})
			end
			return
		end
		local active = activesByHandle[lifecycleKey]
		if active == nil or active.slotId ~= slot then
			OrchestratorDebugLogger.logLazy(function()
				return `report ignored: slot={slot} key={lifecycleKey} event={data.type}`
			end)
			return
		end

		local flag = false
		if data.type == "viewed" then
			ExposureTracker.record(active.lifecycleKey, active.window)

			local frequency = active.frequency
			local maxImpressions = if frequency ~= nil then frequency.maxImpressions else nil

			local maxImpressions2 = if maxImpressions ~= nil then maxImpressions + 1 else nil
			if
				maxImpressions2 ~= nil
				and not isEligible(active.lifecycleKey, { maxImpressions = maxImpressions2 }, active.window) -- inferred equivalent call
			then
				OrchestratorDebugLogger.logLazy(function(): string
					local count = ExposureTracker.getCount(active.lifecycleKey, active.window)
					return `maxImpressions reached: handle={active.handle} slotId={active.slotId} lifecycleKey={active.lifecycleKey} count={count} maxImpressions={maxImpressions} window={describeWindow(active.window)}` -- inferred equivalent call
				end)
				removeEntry(active)
				flag = true
			end
		elseif data.type == "dismissed" then
			removeEntry(active)
		end

		if FFlagEnableNotificationsOrchestratorUnifiedLogging then
			local reason
			local actionId
			if data.type == "dismissed" then
				reason = data.reason
			elseif data.type == "activated" then
				actionId = data.actionId
			end
			sendReportLog(reportLogFromEntry(active, data.type, reason, actionId)) -- inferred equivalent call
			if flag then
				sendReportLog(reportLogFromEntry(active, "capReached")) -- inferred equivalent call
			end
		end
	end

	return {
		submit = submit,
		revoke = revoke,
		report = report,
		getActiveForSlot = getActiveForSlot,
		setInExperienceShopOpen = setInExperienceShopOpen,
	}
end

return createNotificationsStore