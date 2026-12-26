-- 5 of 5 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there

local rootWorkspace = script.Parent.Parent.Parent.Parent

local LuauPolyfill = require(rootWorkspace.LuauPolyfill)

local exports = {}

local function defaultMakeData()
	return {}
end

local Trie = {}
Trie.__index = Trie

function Trie.new(weakness_: boolean?, makeData_)
	local weakness = weakness_
	local makeData = makeData_
	if weakness == nil then
		weakness = true
	end
	if makeData == nil then
		makeData = defaultMakeData
	end
	local self = setmetatable({}, Trie)

	self.weakness = weakness
	self.makeData = makeData

	return self
end

function Trie:lookup(...)
	local array = { ... }
	return self:lookupArray(array)
end

function Trie:lookupArray(array)
	local node = self

	for _, key in array do
		node = node:getChildTrie(key)
	end

	if not node.data then
		node.data = self.makeData(table.clone(array))
	end

	return node.data
end

function Trie:getChildTrie(key)
	local map

	if self.weakness then
		if self.weak == nil then
			self.weak = setmetatable({}, { __mode = "k" })
		end
		map = self.weak
	else
		if self.strong == nil then
			self.strong = {}
		end
		map = self.strong
	end
	local child = map[key]

	if not child then
		child = Trie.new(self.weakness, self.makeData)
		map[key] = child
	end
	return child
end

exports.Trie = Trie

return exports