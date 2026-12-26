-- 21 of 22 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there; others: the main chunk

local __DEV__ = _G.__DEV__

local WriteToStore = {}

local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local LuauPolyfill = require(parent.LuauPolyfill)
local Boolean = LuauPolyfill.Boolean
local Object = LuauPolyfill.Object
local Map = LuauPolyfill.Map
local Set = LuauPolyfill.Set
local Array = LuauPolyfill.Array

local NULL = require(Package.utilities).NULL

local HttpService = game:GetService("HttpService")

local GraphQL = require(parent.GraphQL)

local jsutilsInvariant = require(Package.jsutils.invariant)
local invariant = jsutilsInvariant.invariant
local InvariantError = jsutilsInvariant.InvariantError

local equal = require(Package.jsutils.equal)

local objectKeysForEach = require(Package.luaUtils.objectKeysForEach)

local utilities = require(Package.utilities)
local createFragmentMap = utilities.createFragmentMap

local getFragmentFromSelection = utilities.getFragmentFromSelection
local getDefaultValues = utilities.getDefaultValues
local getFragmentDefinitions = utilities.getFragmentDefinitions
local getOperationDefinition = utilities.getOperationDefinition
local getTypenameFromResult = utilities.getTypenameFromResult
local makeReference = utilities.makeReference
local isField = utilities.isField
local resultKeyNameFromField = utilities.resultKeyNameFromField
local isReference = utilities.isReference
local shouldInclude = utilities.shouldInclude
local cloneDeep = utilities.cloneDeep
local addTypenameToDocument = utilities.addTypenameToDocument

local types = require(script.Parent.types)

local helpers = require(script.Parent.helpers)
local makeProcessedFieldsMerger = helpers.makeProcessedFieldsMerger
local fieldNameFromStoreName = helpers.fieldNameFromStoreName
local storeValueIsStoreObject = helpers.storeValueIsStoreObject

local entityStore = require(script.Parent.entityStore)

local Cache = require(script.Parent.Parent.core.types.Cache)

local canonicalStringify = require(script.Parent["object-canon"]).canonicalStringify

local writeToStore_types = require(script.Parent.writeToStore_types)

local warnAboutDataLoss
local getChildMergeTree
local maybeRecycleChildMergeTree
local mergeMergeTrees
local mergeTreeIsEmpty

local StoreWriter = {}
StoreWriter.__index = StoreWriter

function StoreWriter.new(cache, reader)
	local self = setmetatable({}, StoreWriter)
	self.cache = cache
	self.reader = reader
	return self
end

function StoreWriter:writeToStore(store, writeOpts)
	local query = writeOpts.query
	local result = writeOpts.result
	local dataId = writeOpts.dataId
	local variables = writeOpts.variables
	local overwrite = writeOpts.overwrite
	local operationDefinition = getOperationDefinition(query)
	local merger = makeProcessedFieldsMerger()

	variables = Object.assign(getDefaultValues(operationDefinition), variables)

	local context = {
		store = store,
		written = {},

		merge = function(fields, p)
			return merger:merge(fields, p)
		end,
		variables = variables,
		varString = canonicalStringify(variables),
		fragmentMap = createFragmentMap(getFragmentDefinitions(query)),

		overwrite = overwrite or false,

		incomingById = Map.new(nil),
		clientOnly = false,
	}

	local ref = self:processSelectionSet({
		result = result or {},
		dataId = dataId,
		selectionSet = operationDefinition.selectionSet,
		mergeTree = { map = Map.new(nil) },
		context = context,
	})

	if not isReference(ref) then
		error(InvariantError.new(("Could not identify object %s"):format(HttpService:JSONEncode(result))))
	end

	context.incomingById:forEach(function(incoming, dataId_)
		local fields = incoming.fields
		local mergeTree, selections = incoming.mergeTree, incoming.selections

		local entityRef = makeReference(dataId_)

		if mergeTree.map.size > 0 then
			local applied = self:applyMerges(mergeTree, entityRef, fields, context)
			if isReference(applied) then
				return
			end

			fields = applied
		end

		if __DEV__ and not context.overwrite then
			local fieldsWithSelectionSets
			local function hasSelectionSet(storeFieldName: string) -- 1 equivalent call inferred from this helper
				return fieldsWithSelectionSets:has(fieldNameFromStoreName(storeFieldName))
			end
			fieldsWithSelectionSets = Set.new()
			selections:forEach(function(selection)
				if isField(selection) and selection.selectionSet then
					fieldsWithSelectionSets:add(selection.name.value)
				end
			end)

			local function hasMergeFunction(storeFieldName: string): boolean -- 1 equivalent call inferred from this helper
				local childTree = mergeTree.map:get(storeFieldName)
				return childTree ~= nil and childTree.info ~= nil and childTree.info.merge ~= nil
			end

			objectKeysForEach(fields, function(storeFieldName)
				if hasSelectionSet(storeFieldName) and not hasMergeFunction(storeFieldName) then -- inferred equivalent call
					warnAboutDataLoss(entityRef, fields, storeFieldName, context.store)
				end
			end)
		end

		store:merge(dataId_, fields)
	end)

	store:retain(ref.__ref)

	return ref
end

function StoreWriter:processSelectionSet(ref_)
	local dataId = ref_.dataId
	local result = ref_.result
	local selectionSet = ref_.selectionSet
	local context = ref_.context

	local mergeTree = ref_.mergeTree

	local policies = self.cache.policies

	local policyIdentify = policies:identify(result, selectionSet, context.fragmentMap)
	local id, keyObject = table.unpack(policyIdentify, 1, 2)

	local dataId = dataId or id

	if type(dataId) == "string" then
		local sets

		if context.written[dataId] ~= nil then
			sets = context.written[dataId]
		else
			sets = {}
			context.written[dataId] = sets
		end
		local ref = makeReference(dataId)

		if Array.indexOf(sets, selectionSet) >= 1 then
			return ref
		end
		table.insert(sets, selectionSet)

		if self.reader ~= nil and self.reader:isFresh(result, ref, selectionSet, context) then
			return ref
		end
	end

	local incomingFields = {}

	if keyObject ~= nil then
		incomingFields = context.merge(incomingFields, keyObject)
	end

	local typename = dataId and policies.rootTypenamesById[dataId]
		or getTypenameFromResult(result, selectionSet, context.fragmentMap)
		or dataId and context.store:get(dataId, "__typename")

	if type(typename) == "string" then
		incomingFields.__typename = typename
	end

	local selections = Set.new(selectionSet.selections)

	for _, selection in selections do
		if not shouldInclude(selection, context.variables) then
			continue
		end

		if isField(selection) then
			local resultFieldKey = resultKeyNameFromField(selection)
			local value = result[resultFieldKey]

			local wasClientOnly = context.clientOnly

			context.clientOnly = wasClientOnly
				or selection.directives and Array.some(selection.directives, function(directive)
					return directive.name.value == "client"
				end)

			if value ~= nil then
				local storeFieldName = policies:getStoreFieldName({
					typename = typename,
					fieldName = selection.name.value,
					field = selection,
					variables = context.variables,
				})

				local childTree = getChildMergeTree(mergeTree, storeFieldName)

				local incomingValue = self:processFieldValue(value, selection, context, childTree)

				local childTypename

				if selection.selectionSet ~= nil then
					childTypename = context.store:getFieldValue(incomingValue, "__typename")

					if not childTypename and isReference(incomingValue) then
						local info = context.incomingById:get(incomingValue.__ref)
						if info ~= nil then
							childTypename = info.fields.__typename
						else
							childTypename = nil
						end
					end
				end

				local merge = policies:getMergeFunction(typename, selection.name.value, childTypename)

				if merge ~= nil then
					childTree.info = {
						field = selection,
						typename = typename,
						merge = merge,
					}
				else
					maybeRecycleChildMergeTree(mergeTree, storeFieldName)
				end

				incomingFields = context.merge(incomingFields, { [storeFieldName] = incomingValue })
			elseif not context.clientOnly and not addTypenameToDocument:added(selection) then
				invariant.error(
					string.sub(
						("Missing field '%s' while writing result %s"):format(
							resultKeyNameFromField(selection),
							HttpService:JSONEncode(result)
						),
						1,
						1000
					)
				)
			end

			context.clientOnly = wasClientOnly
		else
			local fragment = getFragmentFromSelection(selection, context.fragmentMap)

			if fragment and policies:fragmentMatches(fragment, typename, result, context.variables) then
				Array.forEach(fragment.selectionSet.selections, selections.add, selections)
			end
		end
	end

	if type(dataId) == "string" then
		local previous = context.incomingById:get(dataId)
		if previous then
			previous.fields = context.merge(previous.fields, incomingFields)
			previous.mergeTree = mergeMergeTrees(previous.mergeTree, mergeTree)

			previous.selections:forEach(selections.add, selections)
			previous.selections = selections
		else
			context.incomingById:set(dataId, {
				fields = incomingFields,
				mergeTree = mergeTree,
				selections = selections,
			})
		end
		return makeReference(dataId)
	end

	return incomingFields
end

function StoreWriter:processFieldValue(value, field, context, mergeTree)
	if not field.selectionSet or value == NULL then
		if __DEV__ then
			return cloneDeep(value)
		end
		return value
	end

	if Array.isArray(value) then
		return Array.map(value, function(item, name)
			local value = self:processFieldValue(item, field, context, getChildMergeTree(mergeTree, name))
			maybeRecycleChildMergeTree(mergeTree, name)
			return value
		end)
	end

	return self:processSelectionSet({
		result = value,
		selectionSet = field.selectionSet,
		context = context,
		mergeTree = mergeTree,
	})
end

function StoreWriter:applyMerges(mergeTree, existing, incoming, context, getStorageArgs)
	if mergeTree.map.size > 0 and not isReference(incoming) then
		local ref = not Array.isArray(incoming) and (isReference(existing) or storeValueIsStoreObject(existing))
		local existing2 = if ref then existing else nil
		local incoming2 = incoming

		if existing2 ~= nil and not getStorageArgs then
			if isReference(existing2) then
				getStorageArgs = { existing2.__ref }
			else
				getStorageArgs = { existing2 }
			end
		end

		local changedFields

		local function getValue(from, name) -- 2 equivalent calls inferred from this helper
			if Array.isArray(from) then
				if typeof(name) == "number" then
					return from[name]
				end
				return nil
			end

			return context.store:getFieldValue(from, tostring(name))
		end

		mergeTree.map:forEach(function(childTree, storeFieldName)
			local eVal = getValue(existing2, storeFieldName) -- inferred equivalent call
			local iVal = getValue(incoming2, storeFieldName) -- inferred equivalent call

			if iVal == nil then
				return
			end
			if getStorageArgs ~= nil then
				table.insert(getStorageArgs, storeFieldName)
			end
			local aVal = self:applyMerges(childTree, eVal, iVal, context, getStorageArgs)
			if aVal ~= iVal then
				changedFields = changedFields or Map.new(nil)

				changedFields:set(storeFieldName, aVal)
			end
			if getStorageArgs ~= nil then
				invariant(table.remove(getStorageArgs, #getStorageArgs) == storeFieldName)
			end
		end)

		if changedFields ~= nil then
			incoming = table.clone(incoming2)

			changedFields:forEach(function(p, key)
				incoming[key] = p
			end)
		end
	end

	if mergeTree.info then
		return self.cache.policies:runMergeFunction(
			existing,
			incoming,
			mergeTree.info,
			context,
			Boolean.toJSBoolean(getStorageArgs) and context.store:getStorage(table.unpack(getStorageArgs)) or nil
		)
	end

	return incoming
end
WriteToStore.StoreWriter = StoreWriter

local emptyMergeTreePool = {}

function getChildMergeTree(ref, name)
	local map = ref.map
	if not map:has(name) then
		map:set(name, table.remove(emptyMergeTreePool, #emptyMergeTreePool) or {
			map = Map.new(nil),
		})
	end
	return (map:get(name))
end

function mergeMergeTrees(left, right)
	if left == right or right == nil or mergeTreeIsEmpty(right) then
		return left
	end

	if left == nil or mergeTreeIsEmpty(left) then
		return right
	end

	local info
	if left.info and right.info then
		info = Object.assign(table.clone(left.info), right.info)
	else
		info = left.info or right.info
	end

	local needToMergeMaps = if left.map.size > 0 then right.map.size else left.map.size

	local map
	if needToMergeMaps > 0 then
		map = Map.new()
	elseif left.map.size > 0 then
		map = left.map
	else
		map = right.map
	end

	local merged = { info = info, map = map }

	if needToMergeMaps > 0 then
		local remainingRightKeys = Set.new(right.map:keys())

		left.map:forEach(function(leftTree, key)
			merged.map:set(key, mergeMergeTrees(leftTree, right.map:get(key)))
			remainingRightKeys:delete(key)
		end)

		remainingRightKeys:forEach(function(key)
			merged.map:set(
				key,
				mergeMergeTrees(right.map:get(key), left.map:get(key))
			)
		end)
	end

	return merged
end

function mergeTreeIsEmpty(tree): boolean
	return not tree or not (tree.info or tree.map.size > 0)
end

function maybeRecycleChildMergeTree(ref, name)
	local map = ref.map

	local childTree = map:get(name)

	if childTree ~= nil and mergeTreeIsEmpty(childTree) then
		table.insert(emptyMergeTreePool, childTree)
		map:delete(name)
	end
end

local warnings = Set.new()

function warnAboutDataLoss(existingRef, incomingObj, storeFieldName: string, store)
	local function getChild(objOrRef) -- 2 equivalent calls inferred from this helper
		local child = store:getFieldValue(objOrRef, storeFieldName)
		return typeof(child) == "table" and child
	end
	local existing = getChild(existingRef) -- inferred equivalent call
	if not existing then
		return
	end
	local incoming = getChild(incomingObj) -- inferred equivalent call
	if not incoming then
		return
	end

	if isReference(existing) then
		return
	end

	if equal(existing, incoming) then
		return
	end

	if Array.every(Object.keys(existing), function(p)
		return store:getFieldValue(incoming, p) ~= nil
	end) then
		return
	end

	local ref = store:getFieldValue(existingRef, "__typename")
	local parentType = Boolean.toJSBoolean(ref) and ref or store:getFieldValue(incomingObj, "__typename")

	local fieldName = fieldNameFromStoreName(storeFieldName)
	local typeDotName = ("%s.%s"):format(parentType, fieldName)

	if warnings:has(typeDotName) then
		return
	end
	warnings:add(typeDotName)

	local childTypenames = {}

	if not Array.isArray(existing) and not Array.isArray(incoming) then
		Array.forEach({ existing, incoming }, function(child)
			local typename = store:getFieldValue(child, "__typename")
			if typeof(typename) == "string" and not Array.includes(childTypenames, typename) then
				table.insert(childTypenames, typename)
			end
		end)
	end
	invariant.warn(
		("Cache data may be lost when replacing the %s field of a %s object.\n\n\tTo address this problem (which is not a bug in Apollo Client), %sdefine a custom merge function for the %s field, so InMemoryCache can safely merge these objects:\n\n\t  existing: %s\n\t  incoming: %s\n\n\tFor more information about these options, please refer to the documentation:\n\n\t  * Ensuring entity objects have IDs: https://go.apollo.dev/c/generating-unique-identifiers\n\t  * Defining custom merge functions: https://go.apollo.dev/c/merging-non-normalized-objects\n\t"):format(
			fieldName,
			parentType,
			if Boolean.toJSBoolean(#childTypenames) then "either ensure all objects of type " .. Array.join(childTypenames, " and ") .. " have an ID or a custom merge function, or " else "",
			typeDotName,
			string.sub(HttpService:JSONEncode(existing), 1, 1000),
			string.sub(HttpService:JSONEncode(incoming), 1, 1000)
		)
	)
end
return WriteToStore