-- 5 of 5 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there

local srcWorkspace = script.Parent.Parent
local rootWorkspace = srcWorkspace.Parent
local LuauPolyfill = require(rootWorkspace.LuauPolyfill)

local Array = LuauPolyfill.Array
local Boolean = LuauPolyfill.Boolean
local console = LuauPolyfill.console
local Error = LuauPolyfill.Error

local InvariantError = setmetatable({}, { __index = Error })
InvariantError.__index = InvariantError

function InvariantError.new(message_)
	local message = message_
	if message_ == nil then
		message = "Invariant Violation"
	end

	local error_
	if typeof(message) == "number" then
		error_ = ("%s: %s (see https://github.com/apollographql/invariant-packages)"):format(
			"Invariant Violation",
			tostring(message)
		)
	else
		error_ = message
	end

	local self = Error.new(error_)
	self.framesToPop = 1
	self.name = "Invariant Violation"

	return setmetatable(self, InvariantError)
end

local function invariant(condition, message: string?) -- 1 equivalent call inferred from this helper
	if not Boolean.toJSBoolean(condition) then
		error(InvariantError.new(message))
	end
end

local verbosityLevels = { "debug", "log", "warn", "error", "silent" }

local verbosityLevel = Array.indexOf(verbosityLevels, "log")

local function wrapConsoleMethod(name: string) -- 4 equivalent calls inferred from this helper
	return function(...)
		if Array.indexOf(verbosityLevels, name) >= verbosityLevel then
			local method = Boolean.toJSBoolean(console[name]) and console[name] or console.log
			return method(...)
		end
	end
end

return {
	invariant = setmetatable({
		debug = wrapConsoleMethod("debug"), -- inferred equivalent call
		log = wrapConsoleMethod("log"), -- inferred equivalent call
		warn = wrapConsoleMethod("warn"), -- inferred equivalent call
		error = wrapConsoleMethod("error"), -- inferred equivalent call
	}, {
		__call = function(self, condition, message: string?)
			invariant(condition, message) -- inferred equivalent call
		end,
	}),
	InvariantError = InvariantError,
	setVerbosity = function(level: string)
		local old = verbosityLevels[verbosityLevel]
		verbosityLevel = math.max(1, Array.indexOf(verbosityLevels, level))
		return old
	end,
}