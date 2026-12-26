-- 34 of 35 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local HttpService = game:GetService("HttpService")

local LuauPolyfill = require(parent.LuauPolyfill)
local Array = LuauPolyfill.Array
local Object = LuauPolyfill.Object
local Set = LuauPolyfill.Set
local Map = LuauPolyfill.Map

local isCallable = require(Package.luaUtils.isCallable)
local objectKeysForEach = require(Package.luaUtils.objectKeysForEach)

local RegExp = require(parent.LuauRegExp)

local Policies2 = {}

local makeFieldFunctionOptions
local makeMergeObjectsFunction
local keyArgsFnFromSpecifier
local keyFieldsFnFromSpecifier
local makeAliasMap
local computeKeyObject

local GraphQL = require(parent.GraphQL)

local Trie = require(Package.wry.trie).Trie
local jsutilsInvariant = require(Package.jsutils.invariant)
local invariant = jsutilsInvariant.invariant
local InvariantError = jsutilsInvariant.InvariantError

local utilities = require(script.Parent.Parent.Parent.utilities)

local getFragmentFromSelection = utilities.getFragmentFromSelection
local isField = utilities.isField
local getTypenameFromResult = utilities.getTypenameFromResult
local storeKeyNameFromField = utilities.storeKeyNameFromField

local argumentsObjectFromField = utilities.argumentsObjectFromField

local isReference = utilities.isReference
local getStoreKeyName = utilities.getStoreKeyName
local canUseWeakMap = utilities.canUseWeakMap
local isNonNullObject = utilities.isNonNullObject
local stringifyForDisplay = utilities.stringifyForDisplay

local helpers = require(script.Parent.helpers)

local hasOwn = require(Package.luaUtils.hasOwnProperty)
local fieldNameFromStoreName = helpers.fieldNameFromStoreName
local storeValueIsStoreObject = helpers.storeValueIsStoreObject
local selectionSetMatchesResult = helpers.selectionSetMatchesResult
local TypeOrFieldNameRegExp = helpers.TypeOrFieldNameRegExp
local cacheSlot = require(script.Parent.reactiveVars).cacheSlot

local common = require(script.Parent.Parent.core.types.common)

local writeToStore_types = require(script.Parent.writeToStore_types)

local canonicalStringify = require(script.Parent["object-canon"]).canonicalStringify

getStoreKeyName:setStringify(canonicalStringify)

local policies_types = require(script.Parent.policies_types)

local function argsFromFieldSpecifier(spec) -- 3 equivalent calls inferred from this helper
	if spec.args ~= nil then
		return spec.args
	end
	return if spec.field then argumentsObjectFromField(spec.field, spec.variables) else nil
end

local function defaultDataIdFromObject(_self, ref, context): string?
	local __typename, id, _id = ref.__typename, ref.id, ref._id

	if type(__typename) == "string" then
		if context then
			if id ~= nil then
				context.keyObject = { id = id }
			elseif _id ~= nil then
				context.keyObject = { _id = _id }
			else
				context.keyObject = nil
			end
		end
		if id == nil then
			id = _id
		end
		if id ~= nil then
			local idType = type(id)

			return string.format(
				"%s:%s",
				__typename,
				if idType == "number" or idType == "string" then id else HttpService:JSONEncode(id)
			)
		end
	end

	return nil
end
Policies2.defaultDataIdFromObject = defaultDataIdFromObject
local function nullKeyFieldsFn(_)
	return nil
end
local function simpleKeyArgsFn(_, p)
	return p.fieldName
end

local function mergeTrueFn(_, p, p2, object)
	return object:mergeObjects(p, p2)
end
local function mergeFalseFn(_, _, p)
	return p
end

local Policies = {}
Policies.__index = Policies

function Policies.new(config)
	local self = (setmetatable({}, Policies))

	self.typePolicies = {}
	self.toBeAdded = {}

	self.supertypeMap = Map.new(nil)

	self.fuzzySubtypes = Map.new(nil)

	self.cache = nil
	self.rootIdsByTypename = {}
	self.rootTypenamesById = {}
	self.usingPossibleTypes = false

	self.config = config
	self.config = Object.assign({ dataIdFromObject = defaultDataIdFromObject }, config)
	self.cache = self.config.cache
	self:setRootTypename("Query")
	self:setRootTypename("Mutation")
	self:setRootTypename("Subscription")

	if config.possibleTypes then
		self:addPossibleTypes(config.possibleTypes)
	end
	if config.typePolicies then
		self:addTypePolicies(config.typePolicies)
	end

	return self
end

function Policies:identify(object, selectionSet, fragmentMap)
	local typename
	if selectionSet and fragmentMap then
		typename = getTypenameFromResult(object, selectionSet, fragmentMap)
	else
		typename = object.__typename
	end

	if typename == self.rootTypenamesById.ROOT_QUERY then
		return { "ROOT_QUERY" }
	end

	local context = { typename = typename, selectionSet = selectionSet, fragmentMap = fragmentMap }

	local id

	local policy = typename and self:getTypePolicy(typename)

	local keyFn

	if policy and policy.keyFn then
		keyFn = policy.keyFn
	else
		keyFn = self.config.dataIdFromObject
	end

	while keyFn do
		local specifierOrId = keyFn(policy, object, context)

		if type(specifierOrId) == "table" then
			keyFn = keyFieldsFnFromSpecifier(specifierOrId)
		else
			id = specifierOrId
			break
		end
	end

	local id = if id then tostring(id) else nil

	return if context.keyObject then { id, context.keyObject } else { id }
end

function Policies:addTypePolicies(typePolicies)
	objectKeysForEach(typePolicies, function(typename)
		local ref = typePolicies[typename]
		local queryType = ref.queryType
		local mutationType = ref.mutationType
		local subscriptionType = ref.subscriptionType
		local incoming = Object.assign({}, ref, {
			queryType = Object.None,
			mutationType = Object.None,
			subscriptionType = Object.None,
		})

		if queryType then
			self:setRootTypename("Query", typename)
		end
		if mutationType then
			self:setRootTypename("Mutation", typename)
		end
		if subscriptionType then
			self:setRootTypename("Subscription", typename)
		end

		if hasOwn(self.toBeAdded, typename) then
			table.insert(self.toBeAdded[typename], incoming)
		else
			self.toBeAdded[typename] = { incoming }
		end
	end)
end

function Policies:updateTypePolicy(typename: string, incoming)
	local existing = self:getTypePolicy(typename)
	local keyFields, fields = incoming.keyFields, incoming.fields

	local function setMerge(existing, merge) -- 2 equivalent calls inferred from this helper
		if isCallable(merge) then
			existing.merge = merge
		elseif merge == true then
			existing.merge = mergeTrueFn
		elseif merge == false then
			existing.merge = mergeFalseFn
		else
			existing.merge = existing.merge
		end
	end

	setMerge(existing, incoming.merge) -- inferred equivalent call

	if keyFields == false then
		existing.keyFn = nullKeyFieldsFn
	else
		local keyFieldsType = type(keyFields)
		if keyFieldsType == "table" then
			existing.keyFn = keyFieldsFnFromSpecifier(keyFields)
		elseif keyFieldsType == "function" then
			existing.keyFn = keyFields
		else
			existing.keyFn = existing.keyFn
		end
	end

	if fields then
		objectKeysForEach(fields, function(fieldName)
			local existing = self:getFieldPolicy(typename, fieldName, true)
			local incoming = fields[fieldName]

			if type(incoming) == "function" then
				existing.read = incoming
			else
				local keyArgs, read, merge = incoming.keyArgs, incoming.read, incoming.merge

				if keyArgs == false then
					existing.keyFn = simpleKeyArgsFn
				else
					local keyArgsType = type(keyArgs)
					if keyArgsType == "table" then
						existing.keyFn = keyArgsFnFromSpecifier(keyArgs)
					elseif keyArgsType == "function" then
						existing.keyFn = keyArgs
					else
						existing.keyFn = existing.keyFn
					end
				end

				if type(read) == "function" then
					existing.read = read
				end
				setMerge(existing, merge) -- inferred equivalent call
			end

			if existing.read and existing.merge then
				existing.keyFn = existing.keyFn or simpleKeyArgsFn
			end
		end)
	end
end

function Policies:setRootTypename(which: string, typename_: string?)
	local typename = typename_
	if typename == nil then
		typename = which
	end
	local rootId = "ROOT_" .. string.upper(which)
	local old = self.rootTypenamesById[rootId]
	if typename ~= old then
		local isOldTypename = not old or old == which
		if not isOldTypename then
			invariant(isOldTypename, ("Cannot change root %s __typename more than once"):format(which))
		end

		if old then
			self.rootIdsByTypename[old] = nil
		end

		self.rootIdsByTypename[typename] = rootId

		self.rootTypenamesById[rootId] = typename
	end
end

function Policies:addPossibleTypes(possibleTypes)
	self.usingPossibleTypes = true

	objectKeysForEach(possibleTypes, function(supertype)
		self:getSupertypeSet(supertype, true)

		Array.forEach(possibleTypes[supertype], function(subtype)
			self:getSupertypeSet(subtype, true):add(supertype)

			local match = TypeOrFieldNameRegExp:exec(subtype)
			if not match or match[1] ~= subtype then
				self.fuzzySubtypes:set(subtype, RegExp.new(subtype))
			end
		end)
	end)
end

function Policies:getTypePolicy(typename: string)
	if not hasOwn(self.typePolicies, typename) then
		self.typePolicies[typename] = {}

		local policy = self.typePolicies[typename]
		policy.fields = {}

		local supertypes = self.supertypeMap:get(typename)

		if supertypes and supertypes.size > 0 then
			supertypes:forEach(function(supertype)
				local ref = self:getTypePolicy(supertype)

				local fields = ref.fields
				local rest = Object.assign(table.clone(ref), { fields = Object.None })

				Object.assign(policy, rest)
				Object.assign(policy.fields, fields)
			end)
		end
	end

	local inbox = self.toBeAdded[typename]

	if inbox and #inbox > 0 then
		Array.forEach(Array.splice(inbox, 1), function(incoming)
			self:updateTypePolicy(typename, incoming)
		end)
	end

	return self.typePolicies[typename]
end

function Policies:getFieldPolicy(typename: string?, fieldName: string, createIfMissing: boolean)
	if typename then
		local fieldPolicies = self:getTypePolicy(typename).fields
		if fieldPolicies[fieldName] then
			return fieldPolicies[fieldName]
		end
		if createIfMissing then
			fieldPolicies[fieldName] = {}
			return fieldPolicies[fieldName]
		end
		return nil
	end

	return nil
end

function Policies:getSupertypeSet(subtype: string, createIfMissing: boolean)
	local supertypeSet = self.supertypeMap:get(subtype)

	if not supertypeSet and createIfMissing then
		supertypeSet = Set.new()
		self.supertypeMap:set(subtype, supertypeSet)
	end
	return supertypeSet
end

function Policies:fragmentMatches(fragment, typename: string?, result, variables): boolean
	if not fragment.typeCondition then
		return true
	end

	if not typename then
		return false
	end

	local supertype = fragment.typeCondition.name.value

	if typename == supertype then
		return true
	end

	if self.usingPossibleTypes and self.supertypeMap:has(supertype) then
		local typenameSupertypeSet = self:getSupertypeSet(typename, true)
		local workQueue = { typenameSupertypeSet }
		local function maybeEnqueue(subtype: string) -- 1 equivalent call inferred from this helper
			local supertypeSet = self:getSupertypeSet(subtype, false)

			if supertypeSet and supertypeSet.size > 0 and Array.indexOf(workQueue, supertypeSet) < 1 then
				table.insert(workQueue, supertypeSet)
			end
		end

		local needToCheckFuzzySubtypes = result ~= nil and self.fuzzySubtypes.size > 0

		local checkingFuzzySubtypes = false

		for i, _ in workQueue do
			local supertypeSet = workQueue[i]

			if supertypeSet:has(supertype) then
				if not typenameSupertypeSet:has(supertype) then
					if checkingFuzzySubtypes then
						invariant.warn(("Inferring subtype %s of supertype %s"):format(typename, supertype))
					end

					typenameSupertypeSet:add(supertype)
				end
				return true
			end

			supertypeSet:forEach(maybeEnqueue)

			if not needToCheckFuzzySubtypes or i ~= #workQueue then
				continue
			end
			if not selectionSetMatchesResult(fragment.selectionSet, result, variables) then
				continue
			end

			needToCheckFuzzySubtypes = false
			checkingFuzzySubtypes = true

			Array.forEach(self.fuzzySubtypes:entries(), function(entry): number
				local regExp, fuzzyString = entry[2], entry[1]

				local match = regExp:exec(typename)

				if match and match[1] == typename then
					maybeEnqueue(fuzzyString) -- inferred equivalent call
				end

				return 1
			end)
		end
	end

	return false
end

function Policies:hasKeyArgs(typename: string?, fieldName: string): boolean
	local policy = self:getFieldPolicy(typename, fieldName, false)

	return policy ~= nil and policy.keyFn ~= nil
end

function Policies:getStoreFieldName(fieldSpec)
	local typename, fieldName = fieldSpec.typename, fieldSpec.fieldName
	local policy = self:getFieldPolicy(typename, fieldName, false)
	local storeFieldName

	local keyFn = if policy then policy.keyFn else nil

	if keyFn and typename then
		local context = {
			typename = typename,
			fieldName = fieldName,
			field = fieldSpec.field or nil,

			variables = fieldSpec.variables,
		}
		local args = argsFromFieldSpecifier(fieldSpec) -- inferred equivalent call

		while keyFn do
			local specifierOrString = keyFn(args, context)

			if type(specifierOrString) == "table" then
				keyFn = keyArgsFnFromSpecifier(specifierOrString)
			else
				storeFieldName = specifierOrString or fieldName
				break
			end
		end
	end

	if storeFieldName == nil then
		if fieldSpec.field then
			storeFieldName = storeKeyNameFromField(fieldSpec.field, fieldSpec.variables)
		else
			storeFieldName = getStoreKeyName(fieldName, argsFromFieldSpecifier(fieldSpec)) -- inferred equivalent call
		end
	end

	if storeFieldName == false then
		return fieldName
	end

	if fieldName == fieldNameFromStoreName(storeFieldName) then
		return storeFieldName
	end
	return fieldName .. ":" .. storeFieldName
end

function Policies:readField(options, context)
	local objectOrReference = options.from
	if not objectOrReference then
		return
	end

	if not options.field and not options.fieldName then
		return
	end

	if options.typename == nil then
		local typename = context.store:getFieldValue(objectOrReference, "__typename")

		if typename then
			options.typename = typename
		end
	end

	local storeFieldName = self:getStoreFieldName(options)
	local fieldName = fieldNameFromStoreName(storeFieldName)
	local existing = context.store:getFieldValue(objectOrReference, storeFieldName)
	local policy = self:getFieldPolicy(options.typename, fieldName, false)

	local read = if policy then policy.read else nil

	if read then
		local readOptions = makeFieldFunctionOptions(
			self,
			objectOrReference,
			options,
			context,
			context.store:getStorage(
				if objectOrReference.__ref then objectOrReference.__ref else objectOrReference,
				storeFieldName
			)
		)

		return (cacheSlot:withValue(self.cache, read, { existing, readOptions }))
	end

	return existing
end

function Policies:getMergeFunction(parentTypename: string?, fieldName: string, childTypename: string?)
	local policy = self:getFieldPolicy(parentTypename, fieldName, false)

	local merge = policy and policy.merge

	if not merge and childTypename then
		local policy = self:getTypePolicy(childTypename)

		if policy then
			merge = policy.merge
		else
			merge = policy
		end
	end
	return merge
end

function Policies.runMergeFunction(self, existing, incoming, ref, context, storage)
	local field, typename, merge = ref.field, ref.typename, ref.merge

	if merge == mergeTrueFn then
		return makeMergeObjectsFunction(context.store)(ref, existing, incoming)
	end

	if merge == mergeFalseFn then
		return incoming
	end

	if context.overwrite then
		existing = nil
	end

	return merge(
		ref,
		existing,
		incoming,
		makeFieldFunctionOptions(
			self,
			nil,
			{ typename = typename, fieldName = field.name.value, field = field, variables = context.variables },
			context,
			storage or {}
		)
	)
end

Policies2.Policies = Policies

function makeFieldFunctionOptions(policies, objectOrReference, fieldSpec, context, storage)
	local storeFieldName = policies:getStoreFieldName(fieldSpec)
	local fieldName = fieldNameFromStoreName(storeFieldName)

	local variables = fieldSpec.variables or context.variables

	return {
		args = argsFromFieldSpecifier(fieldSpec), -- inferred equivalent call

		field = fieldSpec.field or nil,

		fieldName = fieldName,
		storeFieldName = storeFieldName,
		variables = variables,
		isReference = function(_, ...)
			return isReference(...)
		end,
		toReference = context.store.toReference,
		storage = storage,
		cache = policies.cache,
		canRead = context.store.canRead,
		readField = function(_self, fieldNameOrOptions, ...)
			local fieldNameOrOptionsType = type(fieldNameOrOptions)

			local arguments = {
				if fieldNameOrOptionsType == "table"
					then Object.assign(
						table.clone(fieldNameOrOptions),
						if fieldNameOrOptions.from == Object.None then { from = "<Object.None>" } else nil
					)
					else fieldNameOrOptions,

				select("#", ...) >= 1 and "<nil>" or nil,
			}

			local options

			if fieldNameOrOptionsType == "string" then
				options = {
					fieldName = fieldNameOrOptions,
					from = if select("#", ...) >= 1 then ... else objectOrReference,
				}
			elseif fieldNameOrOptionsType == "table" then
				options = Object.assign({}, fieldNameOrOptions)

				if not hasOwn(fieldNameOrOptions, "from") then
					options.from = objectOrReference
				end
			else
				invariant.warn(
					("Unexpected readField arguments: %s"):format(stringifyForDisplay(Array.from(arguments)))
				)

				return
			end

			if _G.__DEV__ and options.from == nil then
				invariant.warn(
					("Undefined 'from' passed to readField with arguments %s"):format(
						stringifyForDisplay(Array.from(arguments))
					)
				)
			end

			if options.variables == nil then
				options.variables = variables
			end
			return policies:readField(options, context)
		end,
		mergeObjects = makeMergeObjectsFunction(context.store),
	}
end

function makeMergeObjectsFunction(store)
	return function(self, existing, incoming)
		if Array.isArray(existing) or Array.isArray(incoming) then
			error(InvariantError.new("Cannot automatically merge arrays"))
		end

		if isNonNullObject(existing) and isNonNullObject(incoming) then
			local eType = store:getFieldValue(existing, "__typename")
			local iType = store:getFieldValue(incoming, "__typename")

			if eType ~= nil and iType ~= nil and eType ~= iType then
				return incoming
			end

			if isReference(existing) and storeValueIsStoreObject(incoming) then
				store:merge(existing.__ref, incoming)
				return existing
			end

			if storeValueIsStoreObject(existing) and isReference(incoming) then
				store:merge(existing, incoming.__ref)
				return incoming
			end

			if storeValueIsStoreObject(existing) and storeValueIsStoreObject(incoming) then
				return Object.assign({}, existing, incoming)
			end
		end

		return incoming
	end
end

local function keyObjEncode(object, specifier)
	assert(typeof(specifier) == "table", "specifier must be an array")
	if not next(specifier) then
		return "[]"
	end

	return "{" .. Array.join(
		Array.filter(
			Array.map(specifier, function(value, index)
				if Array.isArray(value) then
					return ""
				end

				if not object[value] then
					return ""
				end

				if index < #specifier then
					local arg
					if Array.isArray(specifier[index + 1]) then
						arg = keyObjEncode(object[value], specifier[index + 1])
					else
						arg = HttpService:JSONEncode(object[value])
					end

					return HttpService:JSONEncode(value) .. ":" .. arg
				end
				return HttpService:JSONEncode(value) .. ":" .. HttpService:JSONEncode(object[value])
			end),
			function(kind)
				return kind ~= ""
			end
		),
		","
	) .. "}"
end

function keyArgsFnFromSpecifier(specifier)
	return function(args, context)
		if args then
			return ("%s:%s"):format(
				context.fieldName,
				keyObjEncode(computeKeyObject(args, specifier, false), specifier)
			)
		end
		return context.fieldName
	end
end

function keyFieldsFnFromSpecifier(specifier)
	local trie = Trie.new(canUseWeakMap)
	return function(_self, object, context): string
		local aliasMap
		if context.selectionSet and context.fragmentMap then
			local info = trie:lookupArray({ context.selectionSet, context.fragmentMap })

			if not info.aliasMap then
				info.aliasMap = makeAliasMap(context.selectionSet, context.fragmentMap)
			end
			aliasMap = info.aliasMap
		end

		context.keyObject = computeKeyObject(object, specifier, true, aliasMap)
		local keyObject = context.keyObject

		return ("%s:%s"):format(context.typename or "null", keyObjEncode(keyObject, specifier))
	end
end

function makeAliasMap(selectionSet, fragmentMap)
	local map = {}

	local workQueue = Set.new({ selectionSet })
	for _, selectionSet in workQueue do
		Array.forEach(selectionSet.selections, function(selection)
			if isField(selection) then
				if selection.alias then
					local responseKey = selection.alias.value
					local storeKey = selection.name.value
					if storeKey ~= responseKey then
						local aliases

						if not map.aliases then
							map.aliases = {}
						end
						aliases = map.aliases

						aliases[storeKey] = responseKey
					end
				end

				if selection.selectionSet then
					local subsets

					if not map.subsets then
						map.subsets = {}
					end
					subsets = map.subsets

					subsets[selection.name.value] = makeAliasMap(selection.selectionSet, fragmentMap)
				end
			else
				local fragment = getFragmentFromSelection(selection, fragmentMap)

				if fragment then
					workQueue:add(fragment.selectionSet)
				end
			end
		end)
	end
	return map
end

function computeKeyObject(response, specifier, strict: boolean, aliasMap)
	local keyObj = {}
	local prevKey

	for _, specifier2 in specifier do
		if type(specifier2) == "table" then
			if type(prevKey) == "string" then
				local subsets = aliasMap and aliasMap.subsets

				local subset = subsets and subsets[prevKey]

				keyObj[prevKey] = computeKeyObject(response[prevKey], specifier2, strict, subset)
			end
		else
			local aliases = aliasMap and aliasMap.aliases

			local responseName
			if aliases and aliases[specifier2] then
				responseName = aliases[specifier2]
			else
				responseName = specifier2
			end

			if hasOwn(response, responseName) then
				prevKey = specifier2
				keyObj[prevKey] = response[responseName]
			else
				invariant(not strict, ("Missing field '%s' while computing key fields"):format(responseName))

				prevKey = nil
			end
		end
	end

	return keyObj
end

Policies2.None = Object.None

return Policies2