local DateTime = DateTime

local WhatsNew = script:FindFirstAncestor("WhatsNew")
local parent = WhatsNew.Parent

local Enums = require(WhatsNew.Enums)
local EntryStorage = require(WhatsNew.storage.EntryStorage)
local FFlagWhatsNewCompleteOnOpenAction = require(WhatsNew.Flags.FFlagWhatsNewCompleteOnOpenAction)
local Signals = require(parent.Signals)
local Types = require(WhatsNew.Types)
local WhatsNewTelemetry = require(WhatsNew.telemetry.WhatsNewTelemetry)
local LoadWhatsNewRegistry = require(WhatsNew.registry.LoadWhatsNewRegistry)
local ScopeActions = require(WhatsNew.registry.ScopeActions)

local function createIdleState(screenScopeId: string)
	return {
		screenScopeId = screenScopeId,
		activeTourType = nil,
		globalTotalSteps = 0,
		globalStepIndex = nil,
		currentScopeTour = nil,
		currentEntry = nil,
		currentTipIndex = 0,
		scopeStack = {},
		surface = Enums.WhatsNewSurface.Idle,
	}
end

local function hasBeenSeen(id: string): boolean -- 1 equivalent call inferred from this helper
	local entries = EntryStorage.getEntries()
	local entry = entries[id]
	return entry ~= nil and entry.seen ~= nil
end

local function isEligibleForNewSession(tourTip) -- 3 equivalent calls inferred from this helper
	return tourTip.toShow and not hasBeenSeen(tourTip.id) -- inferred equivalent call
end

local function countEligibleTips(p) -- 3 equivalent calls inferred from this helper
	local sum = 0
	for _, tourTip in p.tourTips do
		if isEligibleForNewSession(tourTip) then -- inferred equivalent call
			sum += tourTip.stepCount
		end
	end
	return sum
end

local function tourHasEligibleRootTips(scopeTree): boolean -- 1 equivalent call inferred from this helper
	for _, tourTip in scopeTree.tourTips do
		if isEligibleForNewSession(tourTip) then -- inferred equivalent call
			return true
		end
	end
	return false
end

local function findFirstEligibleTipIndex(p) -- 4 equivalent calls inferred from this helper
	for k, tourTip in p.tourTips do
		if isEligibleForNewSession(tourTip) then -- inferred equivalent call
			return k
		end
	end
	return nil
end

local function findNextVisibleTipIndexFrom(scopeTour, start: number): number? -- 3 equivalent calls inferred from this helper
	for i = start, #scopeTour.tourTips do
		if scopeTour.tourTips[i].toShow then
			return i
		end
	end
	return nil
end

local function findPreviousVisibleTipIndexFrom(currentScopeTour, start: number): number? -- 1 equivalent call inferred from this helper
	for i = start, 1, -1 do
		if currentScopeTour.tourTips[i].toShow then
			return i
		end
	end
	return nil
end

local function findGatewayTipByOpenActionKey(scopeTree, openActionKey: string)
	for _, tourTip in scopeTree.tourTips do
		local gateway = tourTip.gateway
		if gateway ~= nil and gateway.openActionKey == openActionKey then
			return tourTip
		end
		if gateway ~= nil then
			local gatewayTip = findGatewayTipByOpenActionKey(gateway.scope, openActionKey)
			if gatewayTip ~= nil then
				return gatewayTip
			end
		end
	end
	return nil
end

local function findCloseActionKeyForScope(scopeTree, id: string)
	for _, tourTip in scopeTree.tourTips do
		local gateway = tourTip.gateway
		if gateway ~= nil then
			if gateway.scope.id == id then
				return gateway.closeActionKey
			end
			local closeActionKey = findCloseActionKeyForScope(gateway.scope, id)
			if closeActionKey ~= nil then
				return closeActionKey
			end
		end
	end
	return nil
end

local function getCloseActionKeyForFrame(p) -- 2 equivalent calls inferred from this helper
	local tourTip = p.parentScopeTour.tourTips[p.parentTipIndex]
	local gateway = tourTip.gateway
	assert(gateway ~= nil, `parent tip '{tourTip.id}' is missing gateway for scope stack frame`)
	return gateway.closeActionKey
end

local function popScopeStack(scopeStack) -- 1 equivalent call inferred from this helper
	local scope = scopeStack[#scopeStack]
	local clone = table.clone(scopeStack)
	table.remove(clone)
	return scope, clone
end

local function markEntrySeen(id: string) -- 4 equivalent calls inferred from this helper
	EntryStorage.markSeen(id, DateTime.now():ToIsoDate())
end

local function markTipsSeenFromCurrent(currentScopeTour, id: string, p)
	local flag = false

	local function runtimeStateForTip(currentEntry) -- 1 equivalent call inferred from this helper
		local clone = table.clone(p)
		clone.currentEntry = currentEntry
		return clone
	end

	for _, tourTip in currentScopeTour.tourTips do
		local flag2 = tourTip.id == id
		if flag2 then
			flag = true
		end
		if flag then
			markEntrySeen(tourTip.id) -- inferred equivalent call
			if not flag2 then
				WhatsNewTelemetry.logTourtipInteraction(
					WhatsNewTelemetry.InteractionType.SKIP,
					tourTip.id,
					nil,
					runtimeStateForTip(tourTip), -- inferred equivalent call
					WhatsNewTelemetry.SkipReason.TOUR_ENDED_EARLY
				)
			end
		end
	end
end

local function createWhatsNewStore()
	local rootTourMap
	local scopeActions
	local debounce = false

	local function assertInitialized() -- 1 equivalent call inferred from this helper
		assert(
			debounce and rootTourMap ~= nil and scopeActions ~= nil,
			"WhatsNew store not initialized. Call initialize first."
		)
	end

	local function getRootTourAndScopeActions() -- 7 equivalent calls inferred from this helper
		assertInitialized() -- inferred equivalent call
		return rootTourMap, scopeActions
	end

	local dict = {}
	local signal, fn = Signals.createSignal(createIdleState(""))

	local function resolveSurfaceForAnchor(anchorId: string) -- 2 equivalent calls inferred from this helper
		local entry = dict[anchorId]
		if entry ~= nil and entry.isReady then
			return Enums.WhatsNewSurface.TourTip
		end
		return Enums.WhatsNewSurface.WaitingForAnchor
	end

	local function refreshSurfaceForCurrentEntry()
		local result = signal(false)
		local currentEntry = result.currentEntry
		if currentEntry == nil then
			return
		end
		fn({
			scopeStack = result.scopeStack,
			screenScopeId = result.screenScopeId,
			activeTourType = result.activeTourType,
			globalTotalSteps = result.globalTotalSteps,
			globalStepIndex = result.globalStepIndex,
			currentScopeTour = result.currentScopeTour,
			currentEntry = currentEntry,
			currentTipIndex = result.currentTipIndex,
			surface = resolveSurfaceForAnchor(currentEntry.anchorId), -- inferred equivalent call
		})
	end

	local function showTipAt(currentScopeTour, currentTipIndex: number, currentEntry, data)
		local result = signal(false)
		fn({
			screenScopeId = data.screenScopeId or result.screenScopeId,
			activeTourType = if data.activeTourType ~= nil then data.activeTourType else result.activeTourType,
			globalTotalSteps = data.globalTotalSteps or result.globalTotalSteps,
			globalStepIndex = if data.globalStepIndex ~= nil then data.globalStepIndex else result.globalStepIndex,
			currentScopeTour = currentScopeTour,
			currentEntry = currentEntry,
			currentTipIndex = currentTipIndex,
			scopeStack = data.scopeStack or result.scopeStack,
			surface = resolveSurfaceForAnchor(currentEntry.anchorId), -- inferred equivalent call
		})
	end

	local function resetToIdle() -- 3 equivalent calls inferred from this helper
		fn(createIdleState(signal(false).screenScopeId))
	end

	local function stopTour()
		local result = signal(false)
		if result.surface ~= Enums.WhatsNewSurface.Idle then
			WhatsNewTelemetry.logTourLifecycle(
				WhatsNewTelemetry.LifecycleType.TOUR_STOPPED,
				result,
				WhatsNewTelemetry.StopReason.ABORT
			)
		end
		resetToIdle() -- inferred equivalent call
	end

	local flag = false

	local function invokeCloseAction(object, closeActionKey: string) -- 2 equivalent calls inferred from this helper
		flag = true
		local success, result = pcall(function()
			object:invoke(closeActionKey)
		end)
		flag = false
		if not success then
			error(result)
		end
	end

	local function exitNestedScope(scopeActions, scopeStack) -- 1 equivalent call inferred from this helper
		local item, clone = popScopeStack(scopeStack) -- inferred equivalent call
		invokeCloseAction(scopeActions, getCloseActionKeyForFrame(item)) -- inferred equivalent call

		return item, clone
	end

	local function markActiveScopeEndedEarly(input)
		if input.currentEntry ~= nil then
			WhatsNewTelemetry.logTourtipInteraction(
				WhatsNewTelemetry.InteractionType.DISMISS,
				input.currentEntry.id,
				WhatsNewTelemetry.Button.CLOSE,
				input
			)
		end

		local currentScopeTour = input.currentScopeTour
		local currentEntry = input.currentEntry
		if currentScopeTour ~= nil and currentEntry ~= nil then
			markTipsSeenFromCurrent(currentScopeTour, currentEntry.id, input)
		end

		WhatsNewTelemetry.logTourLifecycle(
			WhatsNewTelemetry.LifecycleType.TOUR_STOPPED,
			input,
			WhatsNewTelemetry.StopReason.DISMISS
		)
	end

	local function completeTour(p)
		local result = signal(false)
		if result.surface == Enums.WhatsNewSurface.Idle then
			return
		end

		local earlyDismiss = p ~= nil and p.earlyDismiss == true
		if earlyDismiss then
			markActiveScopeEndedEarly(result)
		end

		local scopeStack = result.scopeStack
		local _, scopeActions = getRootTourAndScopeActions() -- inferred equivalent call
		if #scopeStack > 0 then
			if not earlyDismiss then
				WhatsNewTelemetry.logTourLifecycle(WhatsNewTelemetry.LifecycleType.TOUR_COMPLETED, result)
			end

			while #scopeStack > 0 do
				local item
				item, scopeStack = exitNestedScope(scopeActions, scopeStack) -- inferred equivalent call

				local nextVisibleTipIndexFrom = findNextVisibleTipIndexFrom( -- inferred equivalent call
					item.parentScopeTour,
					item.parentTipIndex + 1
				)
				if nextVisibleTipIndexFrom ~= nil then
					showTipAt(
						item.parentScopeTour,
						nextVisibleTipIndexFrom,
						item.parentScopeTour.tourTips[nextVisibleTipIndexFrom],
						{
							scopeStack = scopeStack,
							globalStepIndex = item.parentGlobalStepIndex + 1,
							globalTotalSteps = item.parentGlobalTotalSteps,
						}
					)
					return
				end

				local currentEntry = item.parentScopeTour.tourTips[item.parentTipIndex]
				local v = {
					screenScopeId = result.screenScopeId,
					activeTourType = result.activeTourType,
					globalTotalSteps = item.parentGlobalTotalSteps,
					globalStepIndex = item.parentGlobalStepIndex,
					currentScopeTour = item.parentScopeTour,
					currentEntry = currentEntry,
					currentTipIndex = item.parentTipIndex,
					scopeStack = scopeStack,
					surface = result.surface,
				}
				WhatsNewTelemetry.logTourLifecycle(WhatsNewTelemetry.LifecycleType.TOUR_COMPLETED, v)
			end
			resetToIdle() -- inferred equivalent call

			return
		end

		if not earlyDismiss then
			WhatsNewTelemetry.logTourLifecycle(WhatsNewTelemetry.LifecycleType.TOUR_COMPLETED, result)
		end

		local currentScopeTour = result.currentScopeTour
		if currentScopeTour ~= nil and result.activeTourType ~= nil and result.screenScopeId ~= "" then
			local rootTourAndScopeActions = getRootTourAndScopeActions() -- inferred equivalent call
			local rootTourAndScopeAction = rootTourAndScopeActions[LoadWhatsNewRegistry.makeRootTourKey(
				result.screenScopeId,
				result.activeTourType
			)]
			if rootTourAndScopeAction ~= nil then
				local closeActionKey = findCloseActionKeyForScope(rootTourAndScopeAction.scopeTree, currentScopeTour.id)
				if closeActionKey ~= nil then
					invokeCloseAction(scopeActions, closeActionKey) -- inferred equivalent call
				end
			end
		end
		resetToIdle() -- inferred equivalent call
	end

	local function startTour(screenScopeId: string, activeTourType)
		local rootTourAndScopeActions = getRootTourAndScopeActions() -- inferred equivalent call
		local rootTourKey = LoadWhatsNewRegistry.makeRootTourKey(screenScopeId, activeTourType)
		local rootTourAndScopeAction = rootTourAndScopeActions[rootTourKey]
		if rootTourAndScopeAction == nil then
			return
		end

		local firstEligibleTipIndex = findFirstEligibleTipIndex(rootTourAndScopeAction.scopeTree) -- inferred equivalent call
		if firstEligibleTipIndex == nil then
			return
		end

		local tourTip = rootTourAndScopeAction.scopeTree.tourTips[firstEligibleTipIndex]
		showTipAt(rootTourAndScopeAction.scopeTree, firstEligibleTipIndex, tourTip, {
			screenScopeId = screenScopeId,
			activeTourType = activeTourType,
			globalTotalSteps = countEligibleTips(rootTourAndScopeAction.scopeTree), -- inferred equivalent call
			globalStepIndex = 0,
			scopeStack = {},
		})
		WhatsNewTelemetry.logTourLifecycle(
			WhatsNewTelemetry.LifecycleType.TOUR_STARTED,
			signal(false),
			nil,
			WhatsNewTelemetry.StartContext.ROOT
		)
	end

	local function tryStartTour(screenScopeId: string, tourType): boolean -- 1 equivalent call inferred from this helper
		local rootTourAndScopeActions = getRootTourAndScopeActions() -- inferred equivalent call
		local rootTourAndScopeAction = rootTourAndScopeActions[LoadWhatsNewRegistry.makeRootTourKey(
			screenScopeId,
			tourType
		)]
		if rootTourAndScopeAction ~= nil and tourHasEligibleRootTips(rootTourAndScopeAction.scopeTree) then -- inferred equivalent call
			startTour(screenScopeId, tourType)
			return true
		end
		return false
	end

	local function startEligibleTour(screenScopeId: string)
		getRootTourAndScopeActions() -- inferred equivalent call

		if signal(false).surface == Enums.WhatsNewSurface.Idle then
			fn(createIdleState(screenScopeId))
		end

		for _, tourType in Enums.TourTypeList do
			if tryStartTour(screenScopeId, tourType) then -- inferred equivalent call
				return
			end
		end
	end

	local function registerAnchor(anchorId: string, ref)
		local entry = dict[anchorId]
		if entry ~= nil and entry.ref == ref then
			return
		end

		if entry ~= nil and entry.ref.Parent ~= nil then
			warn(`WhatsNew anchor '{anchorId}' is already registered; replacing with new registration`)
		end

		dict[anchorId] = {
			ref = ref,
			isReady = false,
		}
		local result = signal(false)
		if result.currentEntry ~= nil and result.currentEntry.anchorId == anchorId then
			refreshSurfaceForCurrentEntry()
		end
	end

	local function getAnchorRef(key: string)
		local entry = dict[key]
		if entry == nil then
			return nil
		end
		return entry.ref
	end

	local function setAnchorReady(anchorId: string, isReady: boolean, ref)
		local entry = dict[anchorId]
		if entry == nil then
			return
		end
		if ref ~= nil and entry.ref ~= ref then
			return
		end
		entry.isReady = isReady
		local result = signal(false)
		if result.currentEntry ~= nil and result.currentEntry.anchorId == anchorId then
			refreshSurfaceForCurrentEntry()
		end
	end

	local function unregisterAnchor(anchorId: string, ref)
		local entry = dict[anchorId]
		if entry == nil then
			return
		end
		if ref ~= nil and entry.ref ~= ref then
			return
		end
		dict[anchorId] = nil
		local result = signal(false)
		if result.currentEntry ~= nil and result.currentEntry.anchorId == anchorId then
			refreshSurfaceForCurrentEntry()
		end
	end

	local debounce2 = false

	local function tryEnterNestedScope(scope): boolean
		if debounce2 then
			return false
		end

		local result = signal(false)

		if
			result.surface == Enums.WhatsNewSurface.Idle
			or result.currentEntry == nil
			or result.currentScopeTour == nil
			or result.globalStepIndex == nil
		then
			return false
		end

		local currentEntry = result.currentEntry
		local currentScopeTour = result.currentScopeTour
		local gateway = currentEntry.gateway
		if gateway == nil or scope.openActionKey ~= nil and gateway.openActionKey ~= scope.openActionKey then
			return false
		end

		local gatewayScope = gateway.scope
		local firstEligibleTipIndex = findFirstEligibleTipIndex(gatewayScope) -- inferred equivalent call
		if firstEligibleTipIndex == nil then
			return false
		end

		debounce2 = true
		local success, result2 = pcall(function()
			local clone = table.clone(result.scopeStack)
			table.insert(clone, {
				parentTipIndex = result.currentTipIndex,
				parentScopeTour = currentScopeTour,
				parentGlobalStepIndex = result.globalStepIndex,
				parentGlobalTotalSteps = result.globalTotalSteps,
			})

			local tourTip = gatewayScope.tourTips[firstEligibleTipIndex]
			showTipAt(gatewayScope, firstEligibleTipIndex, tourTip, {
				scopeStack = clone,
				globalStepIndex = 0,
				globalTotalSteps = countEligibleTips(gatewayScope), -- inferred equivalent call
			})
			WhatsNewTelemetry.logTourLifecycle(
				WhatsNewTelemetry.LifecycleType.TOUR_STARTED,
				signal(false),
				nil,
				WhatsNewTelemetry.StartContext.GATEWAY
			)
		end)
		debounce2 = false
		if not success then
			error(result2)
		end
		return true
	end

	local function tryStartNestedFromIdle(openActionKey: string): boolean
		local result = signal(false)
		local screenScopeId = result.screenScopeId
		if screenScopeId == "" then
			return false
		end
		local rootTourAndScopeActions = getRootTourAndScopeActions() -- inferred equivalent call
		for _, activeTourType in Enums.TourTypeList do
			local rootTourAndScopeAction = rootTourAndScopeActions[LoadWhatsNewRegistry.makeRootTourKey(
				screenScopeId,
				activeTourType
			)]
			if rootTourAndScopeAction ~= nil then
				local gatewayTip = findGatewayTipByOpenActionKey(rootTourAndScopeAction.scopeTree, openActionKey)
				local gateway = if gatewayTip ~= nil then gatewayTip.gateway else nil
				if gateway ~= nil then
					local scope = gateway.scope
					local firstEligibleTipIndex = findFirstEligibleTipIndex(scope) -- inferred equivalent call
					if firstEligibleTipIndex ~= nil then
						local tourTip = scope.tourTips[firstEligibleTipIndex]
						showTipAt(scope, firstEligibleTipIndex, tourTip, {
							screenScopeId = screenScopeId,
							activeTourType = activeTourType,
							scopeStack = {},
							globalStepIndex = 0,
							globalTotalSteps = countEligibleTips(scope), -- inferred equivalent call
						})
						WhatsNewTelemetry.logTourLifecycle(
							WhatsNewTelemetry.LifecycleType.TOUR_STARTED,
							signal(false),
							nil,
							WhatsNewTelemetry.StartContext.IDLE
						)
						return true
					end
				end
			end
		end
		return false
	end

	local function notifyScopeOpened(openActionKey: string)
		local result = signal(false)
		if result.surface == Enums.WhatsNewSurface.Idle then
			tryStartNestedFromIdle(openActionKey)
			return
		end

		if result.currentEntry == nil then
			return
		end

		local currentEntry = result.currentEntry
		if FFlagWhatsNewCompleteOnOpenAction and currentEntry.completeOnOpenActionKey == openActionKey then
			markEntrySeen(currentEntry.id) -- inferred equivalent call
			local currentScopeTour = result.currentScopeTour
			local globalStepIndex = if result.globalStepIndex ~= nil then result.globalStepIndex + 1 else nil
			if currentScopeTour ~= nil and globalStepIndex ~= nil and globalStepIndex < result.globalTotalSteps then
				local nextVisibleTipIndexFrom = findNextVisibleTipIndexFrom( -- inferred equivalent call
					currentScopeTour,
					result.currentTipIndex + 1
				)
				if nextVisibleTipIndexFrom ~= nil then
					showTipAt(
						currentScopeTour,
						nextVisibleTipIndexFrom,
						currentScopeTour.tourTips[nextVisibleTipIndexFrom],
						{ globalStepIndex = globalStepIndex }
					)
					return
				end
			end
			completeTour()
			return
		end

		local gateway = currentEntry.gateway
		if gateway == nil or gateway.openActionKey ~= openActionKey then
			return
		end

		if result.currentScopeTour ~= nil and result.currentScopeTour.id == gateway.scope.id then
			return
		end

		if findFirstEligibleTipIndex(gateway.scope) == nil then -- inferred equivalent call
			return
		end

		markEntrySeen(currentEntry.id) -- inferred equivalent call
		tryEnterNestedScope({ openActionKey = openActionKey })
	end

	local function notifyScopeClosed(p: string)
		local result = signal(false)
		if flag or debounce2 or result.surface == Enums.WhatsNewSurface.Idle then
			return
		end

		local scopeStack = result.scopeStack
		local scope = scopeStack[#scopeStack]
		if scope ~= nil then
			if getCloseActionKeyForFrame(scope) ~= p then -- inferred equivalent call
				return
			end
			completeTour({ earlyDismiss = true })
			return
		end

		local currentScopeTour = result.currentScopeTour
		if currentScopeTour == nil or result.activeTourType == nil or result.screenScopeId == "" then
			return
		end
		local rootTourAndScopeActions = getRootTourAndScopeActions() -- inferred equivalent call
		local rootTourAndScopeAction = rootTourAndScopeActions[LoadWhatsNewRegistry.makeRootTourKey(
			result.screenScopeId,
			result.activeTourType
		)]
		if rootTourAndScopeAction == nil then
			return
		end

		local closeActionKey = findCloseActionKeyForScope(rootTourAndScopeAction.scopeTree, currentScopeTour.id)
		if closeActionKey ~= p then
			return
		end

		completeTour({ earlyDismiss = true })
	end

	local function next()
		local result = signal(false)
		if result.surface == Enums.WhatsNewSurface.Idle then
			return
		end

		assert(
			result.currentEntry ~= nil and result.currentScopeTour ~= nil and result.globalStepIndex ~= nil,
			"next() called with inconsistent active tour state"
		)

		local currentEntry = result.currentEntry

		markEntrySeen(currentEntry.id) -- inferred equivalent call
		WhatsNewTelemetry.logTourtipInteraction(
			WhatsNewTelemetry.InteractionType.CLICK,
			currentEntry.id,
			WhatsNewTelemetry.Button.NEXT,
			result
		)

		local currentScopeTour = result.currentScopeTour

		local globalStepIndex = result.globalStepIndex + 1
		if globalStepIndex >= result.globalTotalSteps then
			completeTour()
			return
		end

		local nextVisibleTipIndexFrom = findNextVisibleTipIndexFrom(currentScopeTour, result.currentTipIndex + 1) -- inferred equivalent call
		if nextVisibleTipIndexFrom ~= nil then
			showTipAt(currentScopeTour, nextVisibleTipIndexFrom, currentScopeTour.tourTips[nextVisibleTipIndexFrom], {
				globalStepIndex = globalStepIndex,
			})
			return
		end

		completeTour()
	end

	local function back()
		local result = signal(false)
		if result.surface == Enums.WhatsNewSurface.Idle then
			return
		end

		assert(
			result.currentEntry ~= nil and result.currentScopeTour ~= nil and result.globalStepIndex ~= nil,
			"back() called with inconsistent active tour state"
		)

		if result.globalStepIndex == 0 then
			return
		end

		WhatsNewTelemetry.logTourtipInteraction(
			WhatsNewTelemetry.InteractionType.CLICK,
			result.currentEntry.id,
			WhatsNewTelemetry.Button.BACK,
			result
		)

		local currentScopeTour = result.currentScopeTour
		local globalStepIndex = result.globalStepIndex - 1
		local previousVisibleTipIndexFrom = findPreviousVisibleTipIndexFrom( -- inferred equivalent call
			currentScopeTour,
			result.currentTipIndex - 1
		)
		if previousVisibleTipIndexFrom ~= nil then
			showTipAt(
				currentScopeTour,
				previousVisibleTipIndexFrom,
				currentScopeTour.tourTips[previousVisibleTipIndexFrom],
				{ globalStepIndex = globalStepIndex }
			)
			return
		end

		assert(false, "back() cannot resolve previous tip at globalStepIndex > 0 within current scope")
	end

	local function initialize(p)
		if debounce then
			return
		end
		rootTourMap = p.rootTourMap
		scopeActions = p.scopeActions
		assert(scopeActions ~= nil, "scopeActions is required")
		debounce = true
		scopeActions:startOpenStateWiring({
			notifyScopeOpened = notifyScopeOpened,
			notifyScopeClosed = notifyScopeClosed,
			getRuntimeStateSignal = signal,
		})
	end

	local function resetForTests()
		if scopeActions ~= nil then
			scopeActions:stopOpenStateWiring()
		end
		debounce = false
		rootTourMap = nil
		scopeActions = nil
		table.clear(dict)
		fn(createIdleState(""))
	end

	return {
		initialize = initialize,
		resetForTests = resetForTests,
		getRuntimeState = function()
			return signal(false)
		end,

		getRuntimeStateSignal = signal,
		getCurrentScope = function()
			return signal(false).currentScopeTour
		end,

		getCurrentEntry = function()
			return signal(false).currentEntry
		end,

		getGlobalStepIndex = function()
			return signal(false).globalStepIndex
		end,

		getGlobalTotalSteps = function()
			local result = signal(false)
			if result.activeTourType == nil then
				return 0
			end
			return result.globalTotalSteps
		end,

		registerAnchor = registerAnchor,
		getAnchorRef = getAnchorRef,
		setAnchorReady = setAnchorReady,
		unregisterAnchor = unregisterAnchor,
		startEligibleTour = startEligibleTour,
		startTour = startTour,
		stopTour = stopTour,
		next = next,
		back = back,
		notifyScopeOpened = notifyScopeOpened,
		notifyScopeClosed = notifyScopeClosed,
		completeTour = completeTour,
	}
end

return createWhatsNewStore