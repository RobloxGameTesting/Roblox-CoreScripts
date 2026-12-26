-- 21 of 21 functions are the same as in FocusNavigation 2.2.0 (Roblox/focus-navigation, MIT) and take their names from there

local Packages = script.Parent.Parent
local EventPropagationService = require(Packages.EventPropagation)
local Utils = require(Packages.FocusNavigationUtils)
local SafeFlags = require(Packages.SafeFlags)

local getFFlagFocusNavigationRefocusSuppression = SafeFlags.createGetFFlag("FocusNavigationRefocusSuppression")

local createSignal = Utils.createSignal
local shallowEqual = Utils.shallowEqual
local getAncestors = Utils.getAncestors
local warn = Utils.mockableWarn
local isValidFocusTarget = require(script.Parent.isValidFocusTarget)

local types = require(script.Parent.types)

local FocusNavigationService = ({})
FocusNavigationService.__index = FocusNavigationService

function FocusNavigationService.new(engineInterface, options)
	local activeEventMapSignal, fireActiveEventMapSignal = createSignal({})
	local focusedGuiObjectSignal, fireFocusedGuiObjectSignal = createSignal(engineInterface.getSelection())
	local eventDispatchedSignal, fireEventDispatchedSignal = createSignal(nil)

	local self = setmetatable({
		_eventPropagationService = EventPropagationService.new(),
		_engineInterface = engineInterface,
		_eventMapByInstance = setmetatable({}, { __mode = "k" }),
		_focusBehaviorByInstance = setmetatable({}, { __mode = "k" }),
		_engineEventConnections = {},
		_silentFocusTarget = nil,
		_silentBlurTarget = nil,

		_shouldSuppressContainerRefocus = if options then options.shouldSuppressContainerRefocus else nil,

		_fireActiveEventMapSignal = fireActiveEventMapSignal,
		_fireFocusedGuiObjectSignal = fireFocusedGuiObjectSignal,
		_fireEventDispatchedSignal = fireEventDispatchedSignal,
		activeEventMap = activeEventMapSignal,
		focusedGuiObject = focusedGuiObjectSignal,
		eventDispatched = eventDispatchedSignal,
	}, FocusNavigationService)

	self:_connectToInputEvents()

	return self
end

function FocusNavigationService:_fireInputEvent(focusedGuiObject, input, wasProcessed: boolean?)
	local event = self.activeEventMap:getValue()[input.KeyCode]

	if event then
		local eventData = {
			Delta = input.Delta,
			KeyCode = input.KeyCode,
			Position = input.Position,
			UserInputState = input.UserInputState,
			UserInputType = input.UserInputType,
			wasProcessed = wasProcessed,
		}
		self._eventPropagationService:propagateEvent(focusedGuiObject, event, eventData, {
			synthetic = false,
			silent = false,
		})
		self._fireEventDispatchedSignal({
			eventName = event,
			target = focusedGuiObject,
			eventData = eventData,
			synthetic = false,
		})
	end
end

function FocusNavigationService:_connectToInputEvents()
	local function forwardInputEvent(input, wasProcessed)
		local currentFocus = self._engineInterface.getSelection()
		if currentFocus then
			self:_fireInputEvent(currentFocus, input, wasProcessed)
		end
	end
	table.insert(self._engineEventConnections, self._engineInterface.InputBegan:Connect(forwardInputEvent))
	table.insert(self._engineEventConnections, self._engineInterface.InputChanged:Connect(forwardInputEvent))
	table.insert(self._engineEventConnections, self._engineInterface.InputEnded:Connect(forwardInputEvent))

	local function onFocusChanged()
		local previousFocus = self.focusedGuiObject:getValue()
		local nextFocus = self._engineInterface.getSelection()

		if previousFocus then
			local silent = self._silentBlurTarget == previousFocus
			self._eventPropagationService:propagateEvent(previousFocus, "blur", nil, {
				synthetic = false,
				silent = silent,
			})
			self._silentBlurTarget = nil
		end
		self._fireFocusedGuiObjectSignal(nextFocus)
		if nextFocus then
			local silent = nextFocus == self._silentFocusTarget
			self._eventPropagationService:propagateEvent(nextFocus, "focus", nil, {
				synthetic = false,
				silent = silent,
			})
			self._silentFocusTarget = nil
		end
		self:_updateActiveEventMap(previousFocus)
	end
	table.insert(self._engineEventConnections, self._engineInterface.SelectionChanged:Connect(onFocusChanged))
end

function FocusNavigationService:_cancelHandler(target, eventName)
	if eventName ~= "blur" and eventName ~= "focus" then
		self._eventPropagationService:propagateEvent(target, eventName, {
			KeyCode = Enum.KeyCode.None,
			UserInputType = Enum.UserInputType.None,
			UserInputState = Enum.UserInputState.Cancel,
		}, { synthetic = false, silent = false })
	end
end

function FocusNavigationService:_updateActiveEventMap(previousFocus)
	local activeEventMap = {}
	local currentFocus = self._engineInterface.getSelection()
	if currentFocus then
		local ancestorList = getAncestors(currentFocus)

		local mappedEvents = {}
		for i = #ancestorList, 1, -1 do
			local ancestor = ancestorList[i]
			local ancestorEventMap = self._eventMapByInstance[ancestor]
			if ancestorEventMap then
				for keyCode, eventName in ancestorEventMap do
					mappedEvents[keyCode] = eventName

					activeEventMap[keyCode] = nil
				end
			end
			local handlers = self._eventPropagationService:getRegisteredEventHandlers(ancestor)
			if handlers then
				for keyCode, eventName in mappedEvents do
					if handlers[eventName] then
						activeEventMap[keyCode] = eventName
					end
				end
			end
		end
	end

	local lastEventMap = self.activeEventMap:getValue()
	if not shallowEqual(lastEventMap, activeEventMap) then
		if previousFocus then
			for key, eventName in lastEventMap do
				if not activeEventMap[key] then
					self:_cancelHandler(previousFocus, eventName)
				end
			end
		end
		self._fireActiveEventMapSignal(activeEventMap)
	end
end

function FocusNavigationService:registerEventMap(guiObject, eventMap)
	local updatedEventMap = self._eventMapByInstance[guiObject] or {}
	for keyCode, name in eventMap do
		if updatedEventMap[keyCode] and updatedEventMap[keyCode] ~= name and _G.__DEV__ then
			warn(
				string.format(
					"New event will replace existing registered event mapped to %s:\n\t     new event: %s\n\texisting event: %s",
					tostring(keyCode),
					name,
					updatedEventMap[keyCode]
				)
			)
		end

		updatedEventMap[keyCode] = name
	end
	self._eventMapByInstance[guiObject] = updatedEventMap
	self:_updateActiveEventMap()
end

function FocusNavigationService:deregisterEventMap(guiObject, eventMap)
	local updatedEventMap = self._eventMapByInstance[guiObject] or {}
	for keyCode, name in eventMap do
		if updatedEventMap[keyCode] == name then
			updatedEventMap[keyCode] = nil
		elseif _G.__DEV__ then
			warn(
				string.format(
					"Cannot deregister non-matching event input %s:\n\t  provided event: %s\n\tregistered event: %s",
					tostring(keyCode),
					name,
					updatedEventMap[keyCode]
				)
			)
		end
	end

	self._eventMapByInstance[guiObject] = updatedEventMap
	self:_updateActiveEventMap(self.focusedGuiObject:getValue())
end

function FocusNavigationService:registerEventHandler(guiObject, eventName: string, eventHandler, phase)
	self._eventPropagationService:registerEventHandler(guiObject, eventName, eventHandler, phase)
	self:_updateActiveEventMap()
end

function FocusNavigationService:deregisterEventHandler(guiObject, eventName: string, eventHandler, phase)
	self:_cancelHandler(guiObject, eventName)
	self._eventPropagationService:deregisterEventHandler(guiObject, eventName, eventHandler, phase)
	self:_updateActiveEventMap(self.focusedGuiObject:getValue())
end

function FocusNavigationService:registerEventHandlers(guiObject, eventHandlers)
	self._eventPropagationService:registerEventHandlers(guiObject, eventHandlers)
	self:_updateActiveEventMap()
end

function FocusNavigationService:deregisterEventHandlers(guiObject, eventHandlers)
	for eventName, _ in eventHandlers do
		self:_cancelHandler(guiObject, eventName)
	end

	self._eventPropagationService:deregisterEventHandlers(guiObject, eventHandlers)
	self:_updateActiveEventMap(self.focusedGuiObject:getValue())
end

function FocusNavigationService:registerFocusBehavior(guiObject, behavior)
	if _G.__DEV__ then
		local registered = self._focusBehaviorByInstance[guiObject]
		if registered ~= nil then
			warn(
				string.format(
					"New focus behavior will replace existing registered focus behavior:\n\t     new behavior: %s\n\texisting behavior: %s",
					tostring(behavior),
					tostring(registered.behavior)
				)
			)
		end
	end
	local containerFocusBehaviorConnection = {
		behavior = behavior,
		connection = guiObject.SelectionChanged:Connect(function(amI, old, new)
			if new and (amI or new:IsDescendantOf(guiObject)) then
				if not old or not old:IsDescendantOf(guiObject) then
					local didRefocus = false
					local shouldSuppressContainerRefocus
					if getFFlagFocusNavigationRefocusSuppression() then
						shouldSuppressContainerRefocus = self._shouldSuppressContainerRefocus
							and self._shouldSuppressContainerRefocus()
					else
						shouldSuppressContainerRefocus = false
					end

					if not shouldSuppressContainerRefocus then
						for _, target in behavior.getTargets() do
							if isValidFocusTarget(target) then
								self:focusGuiObject(target, false)
								didRefocus = true
								break
							end
						end
					end

					if not didRefocus and behavior.onDescendantFocusChanged then
						behavior.onDescendantFocusChanged(new)
					end
				elseif behavior.onDescendantFocusChanged then
					behavior.onDescendantFocusChanged(new)
				end
			end
		end),
	}
	self._focusBehaviorByInstance[guiObject] = containerFocusBehaviorConnection
end

function FocusNavigationService:deregisterFocusBehavior(guiObject, behavior)
	local registered = self._focusBehaviorByInstance[guiObject]
	if _G.__DEV__ then
		if not registered then
			warn(
				string.format(
					"Cannot deregister an unregistered focus behavior:\n\t  provided behavior: %s",
					tostring(behavior)
				)
			)
		end
		if registered and registered.behavior ~= behavior then
			warn(
				string.format(
					"Cannot deregister non-matching focus behavior:\n\t  provided behavior: %s\n\tregistered behavior: %s",
					tostring(behavior),
					tostring(registered.behavior)
				)
			)
		end
	end

	if registered then
		registered.connection:Disconnect()
		self._focusBehaviorByInstance[guiObject] = nil
	end
end

function FocusNavigationService:focusGuiObject(guiObject, silent: boolean)
	if silent then
		self._silentBlurTarget = self._engineInterface.getSelection()
		self._silentFocusTarget = guiObject
	else
		self._silentBlurTarget = nil
		self._silentFocusTarget = nil
	end
	self._engineInterface.setSelection(guiObject)
end

function FocusNavigationService:teardown()
	for _, connection in self._engineEventConnections do
		connection:Disconnect()
	end
	for _, behaviorConnection in self._focusBehaviorByInstance do
		behaviorConnection.connection:Disconnect()
	end
end

function FocusNavigationService:canDispatchEvent(eventName: string, target): boolean
	if not target then
		return false
	end

	local ancestorList = getAncestors(target)

	for _, ancestor in ancestorList do
		local ancestorEventMap = self._eventMapByInstance[ancestor]
		if ancestorEventMap then
			for _, mappedEventName in ancestorEventMap do
				if mappedEventName == eventName then
					local handlers = self._eventPropagationService:getRegisteredEventHandlers(ancestor)
					if handlers and handlers[eventName] then
						return true
					end
				end
			end
		end
	end

	return false
end

function FocusNavigationService:dispatchSyntheticEvent(eventName: string, target, eventData): boolean
	if not target then
		if _G.__DEV__ then
			warn("dispatchSyntheticEvent: No target object")
		end
		return false
	end

	if not self:canDispatchEvent(eventName, target) then
		if _G.__DEV__ then
			warn('dispatchSyntheticEvent: Cannot dispatch event "' .. eventName .. '" on target')
		end
		return false
	end

	self._eventPropagationService:propagateEvent(target, eventName, eventData, {
		synthetic = true,
		silent = false,
	})
	self._fireEventDispatchedSignal({
		eventName = eventName,
		target = target,
		eventData = eventData,
		synthetic = true,
	})

	return true
end

return FocusNavigationService