-- 7 of 7 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there

local srcWorkspace = script.Parent.Parent
local rootWorkspace = srcWorkspace.Parent

local LuauPolyfill = require(rootWorkspace.LuauPolyfill)
local Map = LuauPolyfill.Map

local exports = {}

local function defaultDispose() end

local Cache = {}
Cache.__index = Cache

function Cache.new(max_: number?, dispose_)
	local max, dispose = max_, dispose_
	if max == nil then
		max = math.huge
	end
	if dispose == nil then
		dispose = defaultDispose
	end

	local self = setmetatable({}, Cache)

	self.map = Map.new(nil)
	self.newest = nil
	self.oldest = nil

	self.max = max
	self.dispose = dispose

	return self
end

function Cache:has(p)
	return self.map:has(p)
end

function Cache:get(key)
	local node = self:getNode(key)

	if node then
		return node.value
	end
	return node
end

function Cache:getNode(key)
	local node = self.map:get(key)

	if node and node ~= self.newest then
		local older, newer = node.older, node.newer

		if newer then
			newer.older = older
		end

		if older then
			older.newer = newer
		end

		node.older = self.newest
		node.older.newer = node

		node.newer = nil
		self.newest = node

		if node == self.oldest then
			self.oldest = newer
		end
	end

	return node
end

function Cache:set(key, value)
	local node = self:getNode(key)

	if node then
		node.value = value
		return node.value
	end

	local node = {
		key = key,
		value = value,
		newer = nil,
		older = self.newest,
	}

	if self.newest then
		self.newest.newer = node
	end

	self.newest = node

	self.oldest = self.oldest or node

	self.map:set(key, node)
	return node.value
end

function Cache:clean()
	while self.oldest and self.map.size > self.max do
		self:delete(self.oldest.key)
	end
end

function Cache:delete(key): boolean
	local node = self.map:get(key)

	if node then
		if node == self.newest then
			self.newest = node.older
		end

		if node == self.oldest then
			self.oldest = node.newer
		end

		if node.newer then
			node.newer.older = node.older
		end

		if node.older then
			node.older.newer = node.newer
		end

		self.map:delete(key)
		self.dispose(node.value, key)

		return true
	end

	return false
end

exports.Cache = Cache

return exports