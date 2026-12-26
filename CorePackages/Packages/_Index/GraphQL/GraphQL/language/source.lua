-- 1 of 2 functions is the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and takes its names from there; others: the main chunk

local parent = script.Parent
local parent2 = parent.Parent

local inspect = require(parent2.jsutils.inspect).inspect
local devAssert = require(parent2.jsutils.devAssert).devAssert
local instanceOf = require(parent2.jsutils.instanceOf)

local Source = {}
Source.__index = Source

function Source.new(body: string, _name: string?, _locationOffset)
	local locationOffset = _locationOffset or { line = 1, column = 1 }

	devAssert(typeof(body) == "string", "Body must be a string. Received: " .. inspect(body) .. ".")

	local self = {}
	self.body = body
	self.name = _name or "GraphQL request"

	self.locationOffset = locationOffset
	devAssert(
		self.locationOffset.line > 0,
		"line in locationOffset is 1-indexed and must be positive."
	)
	devAssert(
		self.locationOffset.column > 0,
		"column in locationOffset is 1-indexed and must be positive."
	)

	return setmetatable(self, Source)
end

function Source:__tostring(): string
	return "{table Source}"
end

function isSource(p)
	return instanceOf(p, Source)
end

return {
	Source = Source,
	isSource = isSource,
}