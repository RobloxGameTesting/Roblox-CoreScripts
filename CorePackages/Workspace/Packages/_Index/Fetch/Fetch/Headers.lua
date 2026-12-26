local parent = script.Parent.Parent

local LuauPolyfill = require(parent.LuauPolyfill)
local Array = LuauPolyfill.Array

local Headers = {}
Headers.__index = Headers

function Headers.new(options)
	local self = {}

	local headerList

	if Array.isArray(options) then
		headerList = {}
		for _, option in options do
			headerList[option[1]] = option[2]
		end
	else
		headerList = options or {}
	end

	self.headerList = headerList
	self.guard = "none"

	setmetatable(self, Headers)
	return self
end

function Headers:append(key: string, p: string)
	if self.guard == "immutable" then
		error("TypeError: tried to append header to immutable Headers object")
	end

	self.headerList[key] = p
end

function Headers:delete(key: string)
	if self.guard == "immutable" then
		error("TypeError: tried to delete key on immutable Headers object")
	end

	if not self:has(key) then
		return
	end

	self.headerList[key] = nil
end

function Headers:get(key: string)
	return self.headerList[key]
end

function Headers:has(key: string): boolean
	return self.headerList[key] ~= nil
end

function Headers:set(key: string, value: string)
	if self.guard == "immutable" then
		error("TypeError: tried to set key on immutable Headers object")
	end
	self.headerList[key] = value
end

function Headers:__iter()
	return next, self.headerList
end

return { Headers = Headers }