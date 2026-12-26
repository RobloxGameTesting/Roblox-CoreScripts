-- 5 of 5 functions are the same as in Dash 3.3.1 (Roblox/dash, MIT) and take their names from there

local Dash = script.Parent
local Types = require(Dash.Types)
local class = require(Dash.class)
local format = require(Dash.format)
local join = require(Dash.join)

local Error = class("Error", function(name: string, message: string, tags)
	return {
		name = name,
		message = message or "An error occurred",
		tags = tags or {},
	}
end)

function Error:toString()
	return format("{}: {}\n{}", self.name, format(self.message, self.tags), self.stack)
end

function Error:joinTags(tags)
	return Error.new(self.name, self.message, join(self.tags, tags or {}))
end

function Error:throw(tags)
	local instance = self:joinTags(tags)
	instance.stack = debug.traceback()
	error(instance)
end

return Error