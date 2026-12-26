-- 11 of 12 functions are the same as in EventPropagation 2.2.0 (Roblox/focus-navigation, MIT) and take their names from there; others: propagateEvent

local Packages = script.Parent.Parent
local Utils = require(Packages.FocusNavigationUtils)
local getAncestors = Utils.getAncestors
local warn = Utils.mockableWarn

local Event = require(script.Parent.eventPropagationEvent)

local DEBUG = _G.__DEBUG_EVENT_PROPAGATION__

local function describeFunction(fn): string
	return table.concat(table.pack(debug.info(fn, "sln")), " ")
end

local function getEventsFromRegistry(registry, key) -- 2 equivalent calls inferred from this helper
	return registry[key]
end

local function getEventPhasesFromRegistry(registry, instance, eventName: string) -- 2 equivalent calls inferred from this helper
	local events = getEventsFromRegistry(registry, instance) -- inferred equivalent call
	return if events then events[eventName] else nil
end

local function getEventHandler(registry, instance, eventName: string, phase) -- 4 equivalent calls inferred from this helper
	local eventPhases = getEventPhasesFromRegistry(registry, instance, eventName) -- inferred equivalent call
	return if eventPhases ~= nil then eventPhases[phase] else nil
end

local EventPropagationService = {}
EventPropagationService.__index = EventPropagationService

function EventPropagationService:registerEventHandler(instance, eventName: string, eventHandler, phase)
	if DEBUG then
		print("+++ register handler", eventName, tostring(instance), phase or "Bubble")
	end

	local resolvedPhase = phase or "Bubble"
	self.eventHandlerRegistry[instance] = self.eventHandlerRegistry[instance] or {}
	self.eventHandlerRegistry[instance][eventName] = self.eventHandlerRegistry[instance][eventName] or {}
	if _G.__DEV__ then
		local existing = self.eventHandlerRegistry[instance][eventName][resolvedPhase]
		if existing then
			warn(
				string.format(
					"New handler bound to the %s phase of '%s' will override an existing handler:\n\tprevious handler: %s\n\t     new handler: %s",
					resolvedPhase,
					eventName,
					table.concat(table.pack(debug.info(eventHandler, "sln")), " "),
					describeFunction(existing)
				)
			)
		end
	end
	self.eventHandlerRegistry[instance][eventName][resolvedPhase] = eventHandler
end

function EventPropagationService:registerEventHandlers(instance, map)
	if not self.eventHandlerRegistry[instance] then
		self.eventHandlerRegistry[instance] = {}
	end
	for eventName, v in map do
		self:registerEventHandler(instance, eventName, v.handler, v.phase)
	end
end

function EventPropagationService:deregisterEventHandlers(instance, map)
	if not self.eventHandlerRegistry[instance] then
		return
	end
	for eventName, v in map do
		self:deregisterEventHandler(instance, eventName, v.handler, v.phase)
	end
end

function EventPropagationService:deregisterEventHandler(instance, eventName: string, handler, phase)
	if DEBUG then
		print("--- deregister handler", eventName, tostring(instance), phase or "Bubble")
	end
	local resolvedPhase = phase or "Bubble"
	local eventPhases = getEventPhasesFromRegistry(self.eventHandlerRegistry, instance, eventName) -- inferred equivalent call
	if eventPhases and eventPhases[resolvedPhase] then
		if _G.__DEV__ then
			local existing = eventPhases[resolvedPhase]
			if existing ~= handler then
				warn(
					string.format(
						"Deregistering non-matching event handler bound to the %s phase of '%s':\n\tprevious handler: %s\n\t     new handler: %s",
						resolvedPhase,
						eventName,
						if type(handler) == "function" then table.concat(table.pack(debug.info(handler, "sln")), " ") else tostring(handler),
						if type(existing) == "function" then table.concat(table.pack(debug.info(existing, "sln")), " ") else tostring(existing)
					)
				)
			end
		end
		eventPhases[resolvedPhase] = nil
	elseif _G.__DEV__ then
		warn(
			string.format(
				"Cannot deregister unregistered event handler bound to the %s phase of '%s'",
				resolvedPhase,
				eventName
			)
		)
	end
end

function EventPropagationService:getRegisteredEventHandlers(instance)
	local bound = getEventsFromRegistry(self.eventHandlerRegistry, instance) -- inferred equivalent call
	if bound then
		local registeredHandlers = {}

		for name, events in bound do
			registeredHandlers[name] = next(events) ~= nil
		end

		return registeredHandlers
	end
	return nil
end

function EventPropagationService:propagateEvent(instance, eventName: string, eventData, options)
	local options2 = options or {}
	local synthetic = options2.synthetic or false
	local silent = options2.silent or false

	local function runEventHandler(currentAncestor, phase)
		local eventHandler = getEventHandler(self.eventHandlerRegistry, currentAncestor, eventName, phase) -- inferred equivalent call
		if eventHandler then
			local event = Event.new(instance, currentAncestor, eventName, phase, synthetic, eventData)
			eventHandler(event)

			return event.cancelled
		end
		return false
	end

	local ancestors = if silent then { instance } else getAncestors(instance)

	if DEBUG then
		print(">>> capture event", eventName, "for", tostring(instance))
	end

	for i = #ancestors, 1, -1 do
		local cancelled
		local ancestor = ancestors[i]
		local eventHandler = getEventHandler(self.eventHandlerRegistry, ancestor, eventName, "Capture") -- inferred equivalent call
		if eventHandler then
			local event = Event.new(instance, ancestor, eventName, "Capture", synthetic, eventData)
			eventHandler(event)

			cancelled = event.cancelled
		else
			cancelled = false
		end

		if cancelled then
			return
		end
	end

	local cancelled
	local eventHandler = getEventHandler(self.eventHandlerRegistry, instance, eventName, "Target") -- inferred equivalent call
	if eventHandler then
		local event = Event.new(instance, instance, eventName, "Target", synthetic, eventData)
		eventHandler(event)

		cancelled = event.cancelled
	else
		cancelled = false
	end

	if cancelled then
		return
	end

	if DEBUG then
		print("<<< bubble event", eventName, "from", tostring(instance))
	end

	for i = 1, #ancestors do
		local cancelled2
		local ancestor = ancestors[i]
		local eventHandler2 = getEventHandler(self.eventHandlerRegistry, ancestor, eventName, "Bubble") -- inferred equivalent call
		if eventHandler2 then
			local event = Event.new(instance, ancestor, eventName, "Bubble", synthetic, eventData)
			eventHandler2(event)

			cancelled2 = event.cancelled
		else
			cancelled2 = false
		end

		if cancelled2 then
			return
		end
	end
end

function EventPropagationService.new()
	local eventHandlerRegistry = setmetatable({}, { __mode = "k" })

	local self = { eventHandlerRegistry = eventHandlerRegistry }
	setmetatable(self, EventPropagationService)
	return self
end

return EventPropagationService