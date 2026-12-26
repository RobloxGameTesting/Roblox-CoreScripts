-- 5 of 5 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there

local rootWorkspace = script.Parent.Parent.Parent
local LuauPolyfill = require(rootWorkspace.LuauPolyfill)

local SourceModule = require(script.Parent.source)

local TokenKindModule = require(script.Parent.tokenKind)

local Location = {}
Location.__index = Location

function Location.new(startToken, endToken, source)
	local self = {}
	self.start = startToken.start

	self._end = endToken._end
	self.startToken = startToken
	self.endToken = endToken
	self.source = source

	return setmetatable(self, Location)
end

function Location:toJSON()
	return { start = self.start, _end = self._end }
end

local Token = {}
Token.__index = Token

function Token.new(kind, start: number, _end: number, line: number, column: number, prev, value: string?)
	local self = {}
	self.kind = kind
	self.start = start
	self._end = _end
	self.line = line
	self.column = column
	self.value = value
	self.prev = prev
	self.next = nil

	return setmetatable(self, Token)
end

function Token:toJSON()
	return {
		kind = self.kind,
		value = self.value,
		line = self.line,
		column = self.column,
	}
end

local function isNode(maybeNode): boolean
	return typeof(maybeNode) == "table" and typeof(maybeNode.kind) == "string"
end

return {
	Location = Location,
	Token = Token,
	isNode = isNode,
}