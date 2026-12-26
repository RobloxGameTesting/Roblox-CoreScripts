-- 40 of 41 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there; others: the main chunk

local EntityStore2 = {}

local Package = script.Parent.Parent.Parent
local packageParent = Package.Parent

local LuauPolyfill = require(packageParent.LuauPolyfill)
local Array = LuauPolyfill.Array
local Boolean = LuauPolyfill.Boolean
local instanceOf = LuauPolyfill.instanceof
local Object = LuauPolyfill.Object
local Set = LuauPolyfill.Set
local isCallable = require(Package.luaUtils.isCallable)
local objectKeysForEach = require(Package.luaUtils.objectKeysForEach)

local optimism = require(Package.optimism)
local dep = optimism.dep

local jsutilsInvariant = require(Package.jsutils.invariant)
local invariant = jsutilsInvariant.invariant

local equal = require(Package.jsutils.equal)

local trie = require(Package.wry.trie)
local Trie = trie.Trie

local utilities = require(script.Parent.Parent.Parent.utilities)
local isReference = utilities.isReference

local makeReference = utilities.makeReference
local DeepMerger = utilities.DeepMerger
local maybeDeepFreeze = utilities.maybeDeepFreeze
local canUseWeakMap = utilities.canUseWeakMap
local isNonNullObject = utilities.isNonNullObject

local types = require(script.Parent.types)

local helpers = require(script.Parent.helpers)
local hasOwn = helpers.hasOwn
local fieldNameFromStoreName = helpers.fieldNameFromStoreName

local policies2 = require(script.Parent.policies)

local Cache = require(script.Parent.Parent.core.types.Cache)

local common = require(script.Parent.Parent.core.types.common)

local DELETE = {}

local function delModifier()
	return DELETE
end

local INVALIDATE = {}

local Layer
local Stump
local makeDepKey
local storeObjectReconciler
local supportsResultCaching

local EntityStore = {}
EntityStore.__index = EntityStore

function EntityStore.new(policies, group)
	local self = (setmetatable({}, EntityStore))
	self.policies = policies
	self.group = group
	self.data = {}

	self.rootIds = {}

	self.refs = {}

	function self.getFieldValue(_self, objectOrReference, storeFieldName: string)
		return (maybeDeepFreeze(
			if isReference(objectOrReference) then self:get(objectOrReference.__ref, storeFieldName) else objectOrReference and objectOrReference[storeFieldName]
		))
	end

	function self.canRead(_self, objOrRef)
		if isReference(objOrRef) then
			return self:has(objOrRef.__ref)
		end
		return typeof(objOrRef) == "table"
	end

	function self.toReference(_self, objOrIdOrRef, mergeIntoStore)
		if type(objOrIdOrRef) == "string" then
			return makeReference(objOrIdOrRef)
		end

		if isReference(objOrIdOrRef) then
			return objOrIdOrRef
		end

		local id = table.unpack(self.policies:identify(objOrIdOrRef), 1, 1)

		if id then
			local ref = makeReference(id)

			if mergeIntoStore then
				self:merge(id, objOrIdOrRef)
			end
			return ref
		end
	end

	return self
end

function EntityStore:addLayer(_: string, _)
	error("not implemented abstract method")
end

function EntityStore:removeLayer(_: string)
	error("not implemented abstract method")
end

function EntityStore:toObject()
	return table.clone(self.data)
end

function EntityStore:has(__ref: string): boolean
	return self:lookup(__ref, true) ~= nil
end

function EntityStore:get(dataId: string, fieldName: string)
	self.group:depend(dataId, fieldName)
	if hasOwn(self.data, dataId) then
		local storeObject = self.data[dataId]
		if Boolean.toJSBoolean(storeObject) and hasOwn(storeObject, fieldName) then
			return storeObject[fieldName]
		end
	end

	if fieldName == "__typename" and hasOwn(self.policies.rootTypenamesById, dataId) then
		return self.policies.rootTypenamesById[dataId]
	end

	if instanceOf(self, Layer) then
		return self.parent:get(dataId, fieldName)
	end
	return nil
end

function EntityStore:lookup(dataId: string, dependOnExistence: boolean?)
	if dependOnExistence then
		self.group:depend(dataId, "__exists")
	end

	if hasOwn(self.data, dataId) then
		return self.data[dataId]
	end

	if instanceOf(self, Layer) then
		return self.parent:lookup(dataId, dependOnExistence)
	end

	if self.policies.rootTypenamesById[dataId] then
		return {}
	end

	return nil
end

function EntityStore:merge(older, newer)
	local dataId

	if isReference(older) then
		older = older.__ref
	end

	if isReference(newer) then
		newer = newer.__ref
	end

	local existing

	if type(older) == "string" then
		dataId = older
		existing = self:lookup(dataId)
	else
		existing = older
	end

	local incoming

	if type(newer) == "string" then
		dataId = newer
		incoming = self:lookup(dataId)
	else
		incoming = newer
	end

	if not incoming then
		return
	end

	invariant(typeof(dataId) == "string", "store.merge expects a string ID")

	local merged = DeepMerger.new(storeObjectReconciler):merge(existing, incoming)

	self.data[dataId] = merged
	if merged ~= existing then
		self.refs[dataId] = nil

		if self.group.caching then
			local fieldsToDirty = {}

			if not existing then
				fieldsToDirty.__exists = 1
			end

			objectKeysForEach(incoming, function(storeFieldName)
				if not existing or existing[storeFieldName] ~= merged[storeFieldName] then
					fieldsToDirty[storeFieldName] = 1

					local fieldName = fieldNameFromStoreName(storeFieldName)
					if fieldName ~= storeFieldName and not self.policies:hasKeyArgs(merged.__typename, fieldName) then
						fieldsToDirty[fieldName] = 1
					end

					if merged[storeFieldName] == nil and not instanceOf(self, Layer) then
						merged[storeFieldName] = nil
					end
				end
			end)

			if
				fieldsToDirty.__typename
				and (not existing or not existing.__typename)
				and self.policies.rootTypenamesById[dataId] == merged.__typename
			then
				fieldsToDirty.__typename = nil
			end

			objectKeysForEach(fieldsToDirty, function(p)
				return self.group:dirty(dataId, p)
			end)
		end
	end
end

function EntityStore:modify(dataId: string, fields): boolean
	local storeObject = self:lookup(dataId)

	if storeObject then
		local changedFields = {}
		local needToMerge = false
		local allDeleted = true

		local sharedDetails = {
			DELETE = DELETE,
			INVALIDATE = INVALIDATE,
			isReference = function(_, ...)
				return isReference(...)
			end,
			toReference = self.toReference,
			canRead = self.canRead,
			readField = function(_self, fieldNameOrOptions, from)
				return self.policies:readField(
					typeof(fieldNameOrOptions) == "string" and {
						fieldName = fieldNameOrOptions,
						from = from or makeReference(dataId),
					} or fieldNameOrOptions,
					{ store = self }
				)
			end,
		}

		objectKeysForEach(storeObject, function(storeFieldName)
			local fieldName = fieldNameFromStoreName(storeFieldName)
			local fieldValue = storeObject[storeFieldName]
			if fieldValue == nil then
				return
			end
			local modify

			if isCallable(fields) then
				modify = fields
			else
				modify = fields[storeFieldName] or fields[fieldName]
			end

			if modify then
				local newValue
				if modify == delModifier then
					newValue = DELETE
				else
					newValue = modify(
						not isCallable(fields) and fields or nil,
						maybeDeepFreeze(fieldValue),
						Object.assign(table.clone(sharedDetails), {
							fieldName = fieldName,
							storeFieldName = storeFieldName,
							storage = self:getStorage(dataId, storeFieldName),
						})
					)
				end

				if newValue == INVALIDATE then
					self.group:dirty(dataId, storeFieldName)
				else
					if newValue == DELETE then
						newValue = DeepMerger.None
					end
					if newValue ~= fieldValue then
						changedFields[storeFieldName] = newValue
						needToMerge = true
						fieldValue = newValue
					end
				end
			end

			if fieldValue ~= nil and fieldValue ~= DeepMerger.None then
				allDeleted = false
			end
		end)

		if needToMerge then
			self:merge(dataId, changedFields)

			if allDeleted then
				if instanceOf(self, Layer) then
					self.data[dataId] = nil
				else
					self.data[dataId] = nil
				end
				self.group:dirty(dataId, "__exists")
			end

			return true
		end
	end
	return false
end

function EntityStore:delete(dataId: string, fieldName: string?, args)
	local storeObject = self:lookup(dataId)

	if storeObject then
		local typename = self:getFieldValue(storeObject, "__typename")

		local storeFieldName
		if fieldName and args then
			storeFieldName = self.policies:getStoreFieldName({
				typename = typename,
				fieldName = fieldName,
				args = args,
			})
		else
			storeFieldName = fieldName
		end

		return self:modify(dataId, if storeFieldName then { [storeFieldName] = delModifier } else delModifier)
	end

	return false
end

function EntityStore:evict(options)
	local evicted = false

	if options.id then
		if hasOwn(self.data, options.id) then
			evicted = self:delete(options.id, options.fieldName, options.args)
		end
		if instanceOf(self, Layer) then
			local res = self.parent:evict(options)

			evicted = res or evicted
		end

		if options.fieldName or evicted then
			self.group:dirty(options.id, options.fieldName or "__exists")
		end
	end

	return evicted
end

function EntityStore:clear()
	self:replace(nil)
end

function EntityStore:extract()
	local obj = self:toObject()
	local extraRootIds = {}
	self:getRootIdSet():forEach(function(id)
		if not hasOwn(self.policies.rootTypenamesById, id) then
			table.insert(extraRootIds, id)
		end
	end)

	if #extraRootIds > 0 then
		obj.__META = { extraRootIds = Array.sort(extraRootIds) }
	end
	return obj
end

function EntityStore:replace(newData)
	objectKeysForEach(self.data, function(dataId)
		if not newData or not hasOwn(newData, dataId) then
			self:delete(dataId)
		end
	end)

	if newData ~= nil then
		local __META = newData.__META
		local rest = Object.assign(table.clone(newData), { __META = Object.None })

		objectKeysForEach(rest, function(older)
			self:merge(older, rest[older])
		end)

		if __META ~= nil then
			Array.forEach(__META.extraRootIds, self.retain, self)
		end
	end
end

function EntityStore:getStorage(_, ...)
	error("not implemented abstract method")
end

function EntityStore:retain(rootId: string)
	self.rootIds[rootId] = (if Boolean.toJSBoolean(self.rootIds[rootId]) then self.rootIds[rootId] else 0) + 1

	return self.rootIds[rootId]
end

function EntityStore:release(rootId: string)
	if self.rootIds[rootId] > 0 then
		self.rootIds[rootId] -= 1

		local count = self.rootIds[rootId]

		if not Boolean.toJSBoolean(count) then
			self.rootIds[rootId] = nil
		end
		return count
	end
	return 0
end

function EntityStore:getRootIdSet(ids_)
	local ids = ids_
	if ids_ == nil then
		ids = Set.new()
	end
	Array.forEach(Object.keys(self.rootIds), ids.add, ids)
	if instanceOf(self, Layer) then
		self.parent:getRootIdSet(ids)
	else
		Array.forEach(Object.keys(self.policies.rootTypenamesById), ids.add, ids)
	end
	return ids
end

function EntityStore:gc()
	local ids = self:getRootIdSet()
	local snapshot = self:toObject()

	for _, id in ids do
		if not hasOwn(snapshot, id) then
			continue
		end

		Array.forEach(Object.keys(self:findChildRefIds(id)), ids.add, ids)

		snapshot[id] = nil
	end

	local idsToRemove = Object.keys(snapshot)

	if Boolean.toJSBoolean(#idsToRemove) then
		local root = self

		while instanceOf(root, Layer) do
			root = root.parent
		end
		Array.forEach(idsToRemove, function(p)
			return root:delete(p)
		end)
	end
	return idsToRemove
end

function EntityStore:findChildRefIds(dataId: string)
	if not hasOwn(self.refs, dataId) then
		self.refs[dataId] = {}
		local found = self.refs[dataId]
		local root = self.data[dataId]

		if not root then
			return found
		end

		local workSet = Set.new({ root })

		for _, obj in workSet do
			if isReference(obj) then
				found[obj.__ref] = true
			end

			if isNonNullObject(obj) then
				objectKeysForEach(obj, function(key)
					local child = obj[key]

					if isNonNullObject(child) then
						workSet:add(child)
					end
				end)
			end
		end
	end

	return self.refs[dataId]
end

function EntityStore:makeCacheKey(...)
	return self.group.keyMaker:lookupArray({ ... })
end
EntityStore2.EntityStore = EntityStore

local CacheGroup = {}
CacheGroup.__index = CacheGroup
function CacheGroup.new(caching: boolean, parent)
	local self = setmetatable({}, CacheGroup)
	self.caching = caching
	self.parent = parent
	self.d = nil
	self:resetCaching()
	return self
end

function CacheGroup:resetCaching()
	self.d = if self.caching then dep() else nil

	self.keyMaker = Trie.new(canUseWeakMap)
end

function CacheGroup:depend(dataId: string, storeFieldName: string)
	if self.d then
		self.d(makeDepKey(dataId, storeFieldName))
		local fieldName = fieldNameFromStoreName(storeFieldName)
		if fieldName ~= storeFieldName then
			self.d(makeDepKey(dataId, fieldName))
		end

		if self.parent then
			self.parent:depend(dataId, storeFieldName)
		end
	end
end

function CacheGroup:dirty(dataId: string, storeFieldName: string)
	if self.d then
		self.d:dirty(
			makeDepKey(dataId, storeFieldName),
			storeFieldName == "__exists" and "forget" or "setDirty"
		)
	end
end

function makeDepKey(dataId: string, fieldName: string): string
	return fieldName .. "#" .. dataId
end

function EntityStore2.maybeDependOnExistenceOfEntity(store, entityId: string)
	if supportsResultCaching(store) then
		store.group:depend(entityId, "__exists")
	end
end

local EntityStore_Root = setmetatable({}, { __index = EntityStore })
EntityStore_Root.__index = EntityStore_Root

function EntityStore_Root.new(ref)
	local policies, resultCaching, seed = ref.policies, ref.resultCaching, ref.seed
	if ref.resultCaching == nil then
		resultCaching = true
	end

	local self = setmetatable(EntityStore.new(policies, CacheGroup.new(resultCaching)), EntityStore_Root)

	self.stump = Stump.new(self)
	self.storageTrie = Trie.new(canUseWeakMap)

	if seed then
		self:replace(seed)
	end
	return self
end

function EntityStore_Root:addLayer(p: string, callback)
	return self.stump:addLayer(p, callback)
end

function EntityStore_Root:removeLayer()
	return self
end

function EntityStore_Root:getStorage(...)
	return self.storageTrie:lookupArray({ ... })
end
EntityStore2.EntityStore_Root = EntityStore_Root

Layer = setmetatable({}, { __index = EntityStore })
Layer.__index = Layer

function Layer.new(id: string, parent, replay, group)
	local self = setmetatable(EntityStore.new(parent.policies, group), Layer)
	self.id = id
	self.parent = parent
	self.replay = replay
	self.group = group
	replay(self, self)
	return self
end

function Layer:addLayer(layerId: string, replay)
	return Layer.new(layerId, self, replay, self.group)
end

function Layer:removeLayer(layerId: string)
	local parent = self.parent:removeLayer(layerId)

	if layerId == self.id then
		if self.group.caching then
			objectKeysForEach(self.data, function(dataId)
				local ownStoreObject = self.data[dataId]
				local parentStoreObject = parent.lookup(parent, dataId)

				if not parentStoreObject then
					self:delete(dataId)
				elseif not ownStoreObject then
					self.group:dirty(dataId, "__exists")

					objectKeysForEach(parentStoreObject, function(p)
						self.group:dirty(dataId, p)
					end)
				elseif ownStoreObject ~= parentStoreObject then
					objectKeysForEach(ownStoreObject, function(storeFieldName)
						if not equal(ownStoreObject[storeFieldName], parentStoreObject[storeFieldName]) then
							self.group:dirty(dataId, storeFieldName)
						end
					end)
				end
			end)
		end

		return parent
	end

	if parent == self.parent then
		return self
	end

	return parent:addLayer(self.id, self.replay)
end

function Layer:toObject()
	return Object.assign({}, self.parent:toObject(), self.data)
end

function Layer:findChildRefIds(dataId: string)
	local fromParent = self.parent:findChildRefIds(dataId)
	local super = getmetatable(getmetatable(self)).__index

	return hasOwn(self.data, dataId) and Object.assign({}, fromParent, super.findChildRefIds(self, dataId))
		or fromParent
end

function Layer:getStorage(...)
	local parent = self.parent
	while parent.parent do
		parent = parent.parent
	end
	return parent:getStorage(...)
end

Stump = setmetatable({}, { __index = Layer })
Stump.__index = Stump

function Stump.new(root)
	local self = Layer.new("EntityStore.Stump", root, function() end, CacheGroup.new(root.group.caching, root.group))
	return setmetatable(self, Stump)
end

function Stump:removeLayer()
	return self
end

function Stump:merge(...)
	return self.parent:merge(...)
end

function storeObjectReconciler(_self, existingObject, incomingObject, property: string)
	local existingValue = existingObject[property]
	local incomingValue = incomingObject[property]

	if equal(existingValue, incomingValue) then
		return existingValue
	end
	return incomingValue
end

function supportsResultCaching(store): boolean
	return type(store) == "table" and type(store.group) == "table" and store.group.caching == true
end

EntityStore2.supportsResultCaching = supportsResultCaching

return EntityStore2