-- 6 of 7 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there; others: the main chunk

local MergeDeep = {}

local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local LuauPolyfill = require(parent.LuauPolyfill)
local Set = LuauPolyfill.Set

local NONE = newproxy(true)
getmetatable(NONE).__tostring = function(): string
	return "Value.None"
end

local isNonNullObject = require(script.Parent.objects).isNonNullObject
local hasOwnProperty = require(Package.luaUtils.hasOwnProperty)
local objectKeysForEach = require(Package.luaUtils.objectKeysForEach)

local mergeDeepArray

function MergeDeep.mergeDeep(...)
	return mergeDeepArray({ ... })
end

local DeepMerger = {}

function mergeDeepArray(sources)
	local target = sources[1] or {}

	local count = #sources
	if count > 1 then
		local merger = DeepMerger.new()
		for i = 2, count do
			target = merger:merge(target, sources[i])
		end
	end
	return target
end
MergeDeep.mergeDeepArray = mergeDeepArray

DeepMerger.__index = DeepMerger

function DeepMerger.new(reconciler)
	local self = setmetatable({}, DeepMerger)

	local function defaultReconciler(self, target, source, property)
		return self:merge(target[property], source[property])
	end
	if reconciler == nil then
		reconciler = defaultReconciler
	end
	self.reconciler = reconciler

	self.isObject = isNonNullObject
	self.pastCopies = Set.new()

	return self
end

function DeepMerger:merge(target, source, ...)
	local context = table.pack(...)

	if isNonNullObject(source) and isNonNullObject(target) then
		objectKeysForEach(source, function(sourceKey)
			if hasOwnProperty(target, sourceKey) then
				local targetValue = target[sourceKey]
				if source[sourceKey] ~= targetValue then
					local result = self:reconciler(target, source, sourceKey, table.unpack(context))

					if result ~= targetValue then
						target = self:shallowCopyForMerge(target)
						target[sourceKey] = result
					end
				end
			else
				target = self:shallowCopyForMerge(target)
				target[sourceKey] = source[sourceKey]
			end

			if target[sourceKey] == NONE then
				target[sourceKey] = nil
			end
		end)

		return target
	end

	return source
end

function DeepMerger:shallowCopyForMerge(value)
	if isNonNullObject(value) and not self.pastCopies:has(value) then
		value = table.clone(value)

		self.pastCopies:add(value)
	end
	return value
end

DeepMerger.None = NONE

MergeDeep.DeepMerger = DeepMerger

return MergeDeep