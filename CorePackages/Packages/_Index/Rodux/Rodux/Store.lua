-- 10 of 10 functions are the same as in Rodux 3.3.2 (Roblox/rodux, Apache-2.0) and take their names from there

local RunService = game:GetService("RunService")

local Signal = require(script.Parent.Signal)
local NoYield = require(script.Parent.NoYield)

local _, FFlagRoduxWeakFlushConnection = xpcall(function()
	return game:DefineFastFlag("RoduxWeakFlushConnection", false)
end, function()
	return true
end)

local rethrowErrorReporter = {
	reportReducerError = function(prevState, action, errorResult)
		error(string.format("Received error: %s\n\n%s", errorResult.message, errorResult.thrownValue))
	end,
	reportUpdateError = function(prevState, currentState, lastActions, errorResult)
		error(string.format("Received error: %s\n\n%s", errorResult.message, errorResult.thrownValue))
	end,
}

local function tracebackReporter(message)
	return debug.traceback(tostring(message))
end

local Store = {}

local storesPendingFlush = {}

Store._flushEvent = RunService.Heartbeat

Store._weakFlushConnection = FFlagRoduxWeakFlushConnection

Store.__index = Store

function Store.new(reducer, initialState, middlewares, errorReporter, devtools)
	assert(typeof(reducer) == "function", "Bad argument #1 to Store.new, expected function.")
	assert(middlewares == nil or typeof(middlewares) == "table", "Bad argument #3 to Store.new, expected nil or table.")
	assert(
		devtools == nil or typeof(devtools) == "table" and devtools.__className == "Devtools",
		"Bad argument #5 to Store.new, expected nil or Devtools object."
	)

	if middlewares ~= nil then
		for i = 1, #middlewares do
			assert(
				typeof(middlewares[i]) == "function",
				("Expected the middleware ('%s') at index %d to be a function."):format(tostring(middlewares[i]), i)
			)
		end
	end

	local self = {}
	self._source = string.match(debug.traceback(), "^.-\n(.-)\n")
	self._errorReporter = errorReporter or rethrowErrorReporter
	self._isDispatching = false
	self._lastState = nil
	self.changed = Signal.new(self)

	self._reducer = reducer
	function self._flushHandler(p)
		self.changed:fire(p, self._lastState)
	end

	if devtools then
		self._devtools = devtools

		devtools:_hookIntoStore(self)
	end

	local initAction = { type = "@@INIT" }
	self._actionLog = { initAction }
	local ok, result = xpcall(function()
		self._state = self._reducer(initialState, initAction)
	end, tracebackReporter)
	if not ok then
		self._errorReporter.reportReducerError(initialState, initAction, {
			message = "Caught error in reducer with init",
			thrownValue = result,
		})
		self._state = initialState
	end
	self._lastState = self._state

	self._mutatedSinceFlush = false
	self._connections = {}

	setmetatable(self, Store)

	if Store._weakFlushConnection then
		local weakSelf = setmetatable({ store = self }, { __mode = "v" })
		local connection
		connection = self._flushEvent:Connect(function()
			local store = weakSelf.store
			if store == nil then
				connection:Disconnect()
				return
			end
			store:flush()
		end)
		table.insert(self._connections, connection)
	else
		local connection = self._flushEvent:Connect(function()
			self:flush()
		end)
		table.insert(self._connections, connection)
	end

	if middlewares then
		local unboundDispatch = self.dispatch
		local function dispatch(...)
			return unboundDispatch(self, ...)
		end

		for i = #middlewares, 1, -1 do
			local middleware = middlewares[i]
			dispatch = middleware(dispatch, self)
		end

		function self.dispatch(_, ...)
			return dispatch(...)
		end
	end

	return self
end

function Store:getState()
	if self._isDispatching then
		error(("You may not call store:getState() while the reducer is executing. The reducer (%s) has already received the state as an argument. Pass it down from the top reducer instead of reading it from the store."):format(tostring(self._reducer)))
	end

	return self._state
end

function Store:dispatch(action)
	if typeof(action) ~= "table" then
		error(
			("Actions must be tables. Use custom middleware for %q actions."):format(typeof(action)),
			2
		)
	end

	if action.type == nil then
		error(
			"Actions may not have an undefined 'type' property. "
				.. "Have you misspelled a constant? \n" .. tostring(action),
			2
		)
	end

	if self._isDispatching then
		error("Reducers may not dispatch actions.")
	end

	local ok, result = pcall(function()
		self._isDispatching = true
		self._state = self._reducer(self._state, action)
		self._mutatedSinceFlush = true

		if Store._weakFlushConnection and self._connections ~= nil then
			storesPendingFlush[self] = true
		end
	end)

	self._isDispatching = false

	if not ok then
		self._errorReporter.reportReducerError(self._state, action, {
			message = "Caught error in reducer",
			thrownValue = result,
		})
	end

	if #self._actionLog == 3 then
		table.remove(self._actionLog, 1)
	end
	table.insert(self._actionLog, action)
end

function Store:destruct()
	for _, connection in ipairs(self._connections) do
		connection:Disconnect()
	end

	self._connections = nil
	storesPendingFlush[self] = nil
end

function Store:flush()
	if not self._mutatedSinceFlush then
		return
	end

	self._mutatedSinceFlush = false
	storesPendingFlush[self] = nil

	local state = self._state

	local ok, errorResult = xpcall(function()
		NoYield(self._flushHandler, state)
	end, tracebackReporter)

	if not ok then
		self._errorReporter.reportUpdateError(self._lastState, state, self._actionLog, {
			message = "Caught error flushing store updates",
			thrownValue = errorResult,
		})
	end

	self._lastState = state
end

return Store