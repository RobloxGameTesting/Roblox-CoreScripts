-- 10 of 11 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local LuauPolyfill = require(parent.LuauPolyfill)
local Array = LuauPolyfill.Array
local Set = LuauPolyfill.Set
local WeakMap = LuauPolyfill.WeakMap
local Map = LuauPolyfill.Map

local Object = require(Package.luaUtils.Object)

local HttpService = game:GetService("HttpService")

local ObjectCanon2 = {}
local trie = require(Package.wry.trie)
local Trie = trie.Trie

local utilities = require(script.Parent.Parent.Parent.utilities)
local canUseWeakMap = utilities.canUseWeakMap

local isObjectOrArray = utilities.isNonNullObject

local sortedEncode = require(Package.luaUtils.sortedEncode).sortedEncode

local resetCanonicalStringify

local stringifyCanon
local stringifyCache

local function shallowCopy(value) -- 1 equivalent call inferred from this helper
	return table.clone(value)
end

local function isArrayLike(value): boolean -- 1 equivalent call inferred from this helper
	if #value == 0 and not next(value) then
		return true
	end

	if #value > 1 then
		return true
	end

	return false
end

local ObjectCanon = {}

ObjectCanon.__index = ObjectCanon

function ObjectCanon.new()
	local self = setmetatable({}, ObjectCanon)

	self.known = Set.new()
	self.pool = Trie.new(canUseWeakMap)
	self.passes = WeakMap.new()

	self.keysByJSON = Map.new(nil)

	self.empty = self:admit({})

	return self
end

function ObjectCanon:isKnown(value)
	return isObjectOrArray(value) and self.known:has(value)
end

function ObjectCanon:pass(value)
	if isObjectOrArray(value) then
		local copy = shallowCopy(value) -- inferred equivalent call
		self.passes:set(copy, value)
		return copy
	end

	return value
end

function ObjectCanon:admit(value)
	if isObjectOrArray(value) then
		local original = self.passes:get(value)

		if original then
			return original
		end

		if Object.getPrototypeOf(value) == nil then
			if isArrayLike(value) then -- inferred equivalent call
				if self.known:has(value) then
					return value
				end

				local array = Array.map(value, self.admit, self)

				local node = self.pool:lookupArray(array)

				if not node.array then
					node.array = array
					self.known:add(node.array)

					if _G.__DEV__ then
						Object.freeze(array)
					end
				end

				return node.array
			end
			if self.known:has(value) then
				return value
			end
			local proto = Object.getPrototypeOf(value)
			local array = { proto }
			local keys = self:sortedKeys(value)
			table.insert(array, keys.json)
			local firstValueIndex = #array
			Array.forEach(keys.sorted, function(key)
				table.insert(array, self:admit(value[key]))
			end)

			local node = self.pool:lookupArray(array)

			if not node.object then
				node.object = Object.create(proto)
				local obj = node.object
				self.known:add(obj)
				Array.forEach(keys.sorted, function(key, i)
					obj[key] = array[firstValueIndex + i]
				end)

				if _G.__DEV__ then
					Object.freeze(obj)
				end
			end

			return node.object
		end
	end

	return value
end

function ObjectCanon:sortedKeys(obj)
	local keys = Object.keys(obj)
	local node = self.pool:lookupArray(keys)

	if not node.keys then
		Array.sort(keys)
		local json = HttpService:JSONEncode(keys)

		node.keys = self.keysByJSON:get(json)

		if not node.keys then
			node.keys = {
				sorted = keys,
				json = json,
			}
			self.keysByJSON:set(json, node.keys)
		end
	end

	return node.keys
end

ObjectCanon2.ObjectCanon = ObjectCanon

local canonicalStringify = Object.assign(
	setmetatable({}, {
		__call = function(_self, value)
			if isObjectOrArray(value) then
				if stringifyCanon == nil then
					resetCanonicalStringify()
				end
				local canonical = stringifyCanon:admit(value)
				local json = stringifyCache:get(canonical)
				if json == nil then
					local currentStringifyCache = stringifyCache

					json = sortedEncode(canonical)
					currentStringifyCache:set(canonical, json)
				end

				return json
			end
			return HttpService:JSONEncode(value)
		end,
	}),
	{
		reset = function(_)
			return resetCanonicalStringify()
		end,
	}
)
ObjectCanon2.canonicalStringify = canonicalStringify

function resetCanonicalStringify()
	stringifyCanon = ObjectCanon.new()
	stringifyCache = WeakMap.new()
end

return ObjectCanon2