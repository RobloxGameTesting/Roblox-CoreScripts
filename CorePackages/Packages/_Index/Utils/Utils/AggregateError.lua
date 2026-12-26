local parent = script.Parent.Parent
local LuauPolyfill = require(parent.LuauPolyfill)
local Array = LuauPolyfill.Array
local Object = LuauPolyfill.Object

local Error = LuauPolyfill.Error

local AggregateError = {}

local class = (setmetatable({}, { __index = Error }))

class.__index = class
function class.new(errors, p: string?)
	local v = if p ~= nil then p else ""

	local self = setmetatable(Error.new(v), class)

	self.errors = errors

	self.name = "AggregateError"

	Error.captureStackTrace(self, class.new)

	return self
end

local function call(_, errors, p: string?)
	return class.new(errors, p)
end

AggregateError.AggregateError = setmetatable(class, { __call = call })

function AggregateError.isAggregateError(p)
	return Array.indexOf(Object.keys(p), "errors") ~= -1 and Array.isArray(p.errors)
end

return AggregateError