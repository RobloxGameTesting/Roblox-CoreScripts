local parent = script.Parent.Parent
local Cryo = require(parent.Parent.Cryo)

local StateTable = {}

StateTable.__index = StateTable

local function validateStateTableItem(value, p) -- 5 equivalent calls inferred from this helper
	local typeName = typeof(value)
	assert(
		typeName == "string" or typeName == "userdata",
		string.format("%s '%s' must be a string or userdata but is a %s", p, tostring(value), typeName)
	)
end

function StateTable.new(name, currentState, currentContext, items)
	assert(typeof(name) == "string", "name must be a string")
	assert(#name > 0, "name must not be an empty string")
	validateStateTableItem(currentState, "initialState") -- inferred equivalent call

	assert(currentContext == nil or typeof(currentContext) == "table", "initialContext must be a table or nil")

	assert(typeof(items) == "table", "transitionTable must be a table")
	assert(typeof(items[currentState]) == "table", "initialState must be present in transitionTable")

	local self = {}
	setmetatable(self, StateTable)

	self.name = name
	self.currentState = currentState
	self.currentContext = currentContext or {}
	self.transitionTable = {}
	self.events = {}

	for k, item in pairs(items) do
		validateStateTableItem(k, "state") -- inferred equivalent call

		assert(typeof(item) == "table", string.format("state '%s' must map to a table", tostring(k)))

		local dict = {}
		for k2, value in pairs(item) do
			validateStateTableItem(k2, "event") -- inferred equivalent call

			assert(typeof(value) == "table", string.format("event '%s' must map to a table", tostring(k2)))

			local nextState = value.nextState
			local action = value.action

			if nextState ~= nil then
				validateStateTableItem(nextState, "nextState") -- inferred equivalent call

				assert(
					items[nextState] ~= nil,
					string.format("nextState '%s' does not exist in transitionTable", tostring(nextState))
				)
			end

			assert(action == nil or typeof(action) == "function", "action must be a function")

			dict[k2] = value

			if self.events[k2] == nil then
				self.events[k2] = function(p)
					return self:handleEvent(k2, p)
				end
			end
		end

		self.transitionTable[k] = dict
	end

	setmetatable(self.events, {
		__index = function(_, key)
			error(string.format("'%s' is not a valid event in StateTable '%s'", tostring(key), self.name), 2)
		end,
	})

	return self
end

function StateTable:handleEvent(key, p)
	validateStateTableItem(key, "event") -- inferred equivalent call

	assert(p == nil or typeof(p) == "table", "args must be nil or valid table")

	local currentState = self.currentState
	local transition = self.transitionTable[currentState]

	assert(transition ~= nil, "no transition events for current state")

	if transition[key] ~= nil then
		local entry = transition[key]
		local nextState = entry.nextState or currentState
		local action = entry.action

		local currentContext = self.currentContext
		if action ~= nil then
			local action2 = action(currentState, nextState, p, self.currentContext) or {}
			currentContext = Cryo.Dictionary.join(self.currentContext, action2)
			self.currentContext = currentContext
		end

		self.currentState = nextState

		if self.stateChangeHandler ~= nil then
			self.stateChangeHandler(currentState, nextState, currentContext)
		end
	end
end

function StateTable:onStateChange(stateChangeHandler)
	assert(
		stateChangeHandler == nil or typeof(stateChangeHandler) == "function",
		"stateChangeHandler must be nil or a function"
	)

	self.stateChangeHandler = stateChangeHandler
end

return StateTable