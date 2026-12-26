-- 16 of 17 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent.Parent
local packageParent = Package.Parent

local LuauPolyfill = require(packageParent.LuauPolyfill)
local Array = LuauPolyfill.Array
local Object = LuauPolyfill.Object
local Boolean = LuauPolyfill.Boolean
local Set = LuauPolyfill.Set
local WeakMap = LuauPolyfill.WeakMap

local HttpService = game:GetService("HttpService")
local NULL = require(Package.utilities).NULL

local assertSelectionSetForIdValue

local ReadFromStore = {}

local GraphQL = require(packageParent.GraphQL)

local optimism = require(Package.optimism)
local wrap = optimism.wrap

local jsutilsInvariant = require(Package.jsutils.invariant)
local invariant = jsutilsInvariant.invariant
local InvariantError = jsutilsInvariant.InvariantError

local utilities = require(script.Parent.Parent.Parent.utilities)
local isField = utilities.isField
local resultKeyNameFromField = utilities.resultKeyNameFromField

local isReference = utilities.isReference
local makeReference = utilities.makeReference

local createFragmentMap = utilities.createFragmentMap

local shouldInclude = utilities.shouldInclude
local addTypenameToDocument = utilities.addTypenameToDocument
local getDefaultValues = utilities.getDefaultValues
local getFragmentDefinitions = utilities.getFragmentDefinitions
local getMainDefinition = utilities.getMainDefinition
local getQueryDefinition = utilities.getQueryDefinition
local mergeDeepArray = utilities.mergeDeepArray
local getFragmentFromSelection = utilities.getFragmentFromSelection
local maybeDeepFreeze = utilities.maybeDeepFreeze
local isNonNullObject = utilities.isNonNullObject
local canUseWeakMap = utilities.canUseWeakMap
local Cache = require(script.Parent.Parent.core.types.Cache)

local types = require(script.Parent.types)

local entityStore = require(script.Parent.entityStore)
local maybeDependOnExistenceOfEntity = entityStore.maybeDependOnExistenceOfEntity
local supportsResultCaching = entityStore.supportsResultCaching

local getTypenameFromStoreObject = require(script.Parent.helpers).getTypenameFromStoreObject
local policies2 = require(script.Parent.policies)

local common = require(script.Parent.Parent.core.types.common)
local MissingFieldError = common.MissingFieldError

local objectcanon = require(script.Parent["object-canon"])
local canonicalStringify = objectcanon.canonicalStringify
local ObjectCanon = objectcanon.ObjectCanon

local function missingFromInvariant(err, context)
	return MissingFieldError.new(err.message, Array.slice(context.path), context.query, context.variables)
end

local function execSelectionSetKeyArgs(options) -- 2 equivalent calls inferred from this helper
	return {
		options.selectionSet,
		options.objectOrReference,
		options.context,

		options.context.canonizeResults,
	}
end

local StoreReader = {}
StoreReader.__index = StoreReader

function StoreReader:resetCanon()
	self.canon = ObjectCanon.new()
end

local function makeSelectionSetCacheKey(_self, selectionSet, parent, context, canonizeResults)
	if supportsResultCaching(context.store) then
		return context.store:makeCacheKey(
			selectionSet,
			isReference(parent) and parent.__ref or parent,
			context.varString,
			canonizeResults
		)
	end
	return nil
end

local function makeSubSelectedCacheKey(_self, ref)
	local field, array, context = ref.field, ref.array, ref.context
	if supportsResultCaching(context.store) then
		return context.store:makeCacheKey(field, array, context.varString)
	end
	return nil
end

function StoreReader.new(config)
	local self = (setmetatable({}, StoreReader))

	self.knownResults = WeakMap.new()

	self.config = Object.assign(table.clone(config), { addTypename = config.addTypename ~= false })

	self.canon = config.canon or ObjectCanon.new()

	self.executeSelectionSet = wrap(
		function(_self, options)
			local canonizeResults = options.context.canonizeResults
			local peekArgs = execSelectionSetKeyArgs(options) -- inferred equivalent call
			peekArgs[4] = not canonizeResults

			local other = self.executeSelectionSet:peek(table.unpack(peekArgs))

			if other ~= nil then
				if canonizeResults then
					return Object.assign(table.clone(other), {
						result = self.canon:admit(other.result),
					})
				end

				return other
			end

			maybeDependOnExistenceOfEntity(options.context.store, options.enclosingRef.__ref)

			return self:execSelectionSetImpl(options)
		end,
		{
			max = self.config.resultCacheMaxSize,
			keyArgs = function(_, ...)
				return execSelectionSetKeyArgs(...) -- inferred equivalent call
			end,

			makeCacheKey = makeSelectionSetCacheKey,
		},
		self
	)

	self.executeSubSelectedArray = wrap(
		function(_self, options)
			maybeDependOnExistenceOfEntity(options.context.store, options.enclosingRef.__ref)
			return self:execSubSelectedArrayImpl(options)
		end,
		{
			max = self.config.resultCacheMaxSize,

			makeCacheKey = makeSubSelectedCacheKey,
		},
		self
	)

	return self
end

function StoreReader:diffQueryAgainstStore(ref)
	local store = ref.store
	local query = ref.query
	local rootId = ref.rootId
	local variables = ref.variables
	local returnPartialData = ref.returnPartialData
	local canonizeResults = ref.canonizeResults
	if rootId == nil then
		rootId = "ROOT_QUERY"
	end
	if returnPartialData == nil then
		returnPartialData = true
	end
	if canonizeResults == nil then
		canonizeResults = true
	end

	local policies = self.config.cache.policies

	variables = Object.assign({}, getDefaultValues(getQueryDefinition(query)), variables)

	local rootRef = makeReference(rootId)
	local execResult = self:executeSelectionSet({
		selectionSet = getMainDefinition(query).selectionSet,
		objectOrReference = rootRef,
		enclosingRef = rootRef,
		context = {
			store = store,
			query = query,
			policies = policies,
			variables = variables,
			varString = canonicalStringify(variables),
			canonizeResults = canonizeResults,
			fragmentMap = createFragmentMap(getFragmentDefinitions(query)),
			path = {},
		},
	})

	local hasMissingFields = execResult.missing and #execResult.missing > 0

	if hasMissingFields and not returnPartialData then
		error(execResult.missing[1])
	end

	return {
		result = execResult.result,
		missing = execResult.missing,
		complete = not hasMissingFields,
	}
end

function StoreReader:isFresh(result, parent, selectionSet, context): boolean
	if supportsResultCaching(context.store) and self.knownResults:get(result) == selectionSet then
		local latest = self.executeSelectionSet:peek(
			selectionSet,
			parent,
			context,
			self.canon:isKnown(result)
		)

		if latest and result == latest.result then
			return true
		end
	end
	return false
end

function StoreReader:execSelectionSetImpl(ref)
	local selectionSet = ref.selectionSet
	local objectOrReference = ref.objectOrReference
	local enclosingRef = ref.enclosingRef
	local context = ref.context

	if
		objectOrReference.__ref
		and not context.policies.rootTypenamesById[objectOrReference.__ref]
		and not context.store:has(objectOrReference.__ref)
	then
		return {
			result = self.canon.empty,
			missing = { missingFromInvariant(
					InvariantError.new(
						("Dangling reference to missing %s object"):format(objectOrReference.__ref)
					),
					context
				) },
		}
	end

	local variables, policies, store = context.variables, context.policies, context.store
	local objectsToMerge = {}
	local finalResult = { result = NULL }
	local typename = store:getFieldValue(objectOrReference, "__typename")

	if self.config.addTypename and type(typename) == "string" and not policies.rootIdsByTypename[typename] then
		table.insert(objectsToMerge, { __typename = typename })
	end

	local function getMissing() -- 2 equivalent calls inferred from this helper
		if not finalResult.missing then
			finalResult.missing = {}
		end
		return finalResult.missing
	end

	local function handleMissing(result) -- 2 equivalent calls inferred from this helper
		if result.missing then
			local missing = getMissing() -- inferred equivalent call
			local resultMissing = result.missing

			for _, value in resultMissing do
				table.insert(missing, value)
			end
		end

		return result.result
	end

	local workSet = Set.new(selectionSet.selections)

	for _, selection in workSet do
		if not shouldInclude(selection, variables) then
			continue
		end

		if isField(selection) then
			local fieldValue = policies:readField({
				fieldName = selection.name.value,
				field = selection,
				variables = context.variables,
				from = objectOrReference,
			}, context)

			local resultName = resultKeyNameFromField(selection)
			table.insert(context.path, resultName)

			if fieldValue == nil then
				if not addTypenameToDocument:added(selection) then
					table.insert(
						getMissing(), -- inferred equivalent call
						missingFromInvariant(
							InvariantError.new(
								("Can't find field '%s' on %s"):format(
									selection.name.value,
									isReference(objectOrReference) and objectOrReference.__ref .. " object"
										or "object " .. HttpService:JSONEncode(objectOrReference)
								)
							),
							context
						)
					)
				end
			elseif Array.isArray(fieldValue) then
				fieldValue = handleMissing(self:executeSubSelectedArray({ -- inferred equivalent call
					field = selection,
					array = fieldValue,
					enclosingRef = enclosingRef,
					context = context,
				}))
			elseif not selection.selectionSet then
				if context.canonizeResults then
					fieldValue = self.canon:pass(fieldValue)
				end
			elseif fieldValue ~= NULL then
				fieldValue = handleMissing(self:executeSelectionSet({ -- inferred equivalent call
					selectionSet = selection.selectionSet,
					objectOrReference = fieldValue,
					enclosingRef = isReference(fieldValue) and fieldValue or enclosingRef,
					context = context,
				}))
			end

			if fieldValue ~= nil then
				table.insert(objectsToMerge, { [resultName] = fieldValue })
			end

			local isValidResult = table.remove(context.path) == resultName
			if not isValidResult then
				invariant(isValidResult)
			end
		else
			local fragment = getFragmentFromSelection(selection, context.fragmentMap)

			if fragment and policies:fragmentMatches(fragment, typename) then
				Array.forEach(fragment.selectionSet.selections, workSet.add, workSet)
			end
		end
	end

	local merged = mergeDeepArray(objectsToMerge)
	if context.canonizeResults then
		finalResult.result = self.canon:admit(merged)
	else
		finalResult.result = maybeDeepFreeze(merged)
	end

	self.knownResults:set(finalResult.result, selectionSet)

	return finalResult
end

function StoreReader:execSubSelectedArrayImpl(ref)
	local field = ref.field
	local array = ref.array
	local enclosingRef = ref.enclosingRef
	local context = ref.context

	local missing

	local function handleMissing(childResult, i: number)
		if childResult.missing then
			missing = missing or {}

			local refArr = childResult.missing
			for i_ = 1, #refArr do
				table.insert(missing, refArr[i_])
			end
		end

		invariant(table.remove(context.path) == i)

		return childResult.result
	end

	if field.selectionSet then
		array = Array.filter(array, function(item)
			return context.store:canRead(item)
		end)
	end

	array = Array.map(array, function(item, index: number)
		if item == NULL then
			return NULL
		end

		table.insert(context.path, index)

		if Array.isArray(item) and #item > 0 then
			return handleMissing(
				self:executeSubSelectedArray({
					field = field,
					array = item,
					enclosingRef = enclosingRef,
					context = context,
				}),
				index
			)
		end

		if Boolean.toJSBoolean(field.selectionSet) then
			return handleMissing(
				self:executeSelectionSet({
					selectionSet = field.selectionSet,
					objectOrReference = item,
					enclosingRef = isReference(item) and item or enclosingRef,
					context = context,
				}),
				index
			)
		end

		if _G.__DEV__ then
			assertSelectionSetForIdValue(context.store, field, item)
		end

		local isValidResult = table.remove(context.path) == index
		if not isValidResult then
			invariant(isValidResult)
		end

		return item
	end)

	return {
		result = if context.canonizeResults then self.canon:admit(array) else array,

		missing = missing,
	}
end

ReadFromStore.StoreReader = StoreReader

function assertSelectionSetForIdValue(store, field, fieldValue)
	if not field.selectionSet then
		local workSet = Set.new({ fieldValue })

		for _, value in workSet do
			if isNonNullObject(value) then
				invariant(
					not isReference(value),
					("Missing selection set for object of type %s returned for query field %s"):format(
						getTypenameFromStoreObject(store, value) or "nil",
						field.name.value
					)
				)
				Array.forEach(Object.values(value), workSet.add, workSet)
			end
		end
	end
end

return ReadFromStore