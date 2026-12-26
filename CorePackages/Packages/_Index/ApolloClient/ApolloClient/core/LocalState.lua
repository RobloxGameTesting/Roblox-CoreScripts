-- 23 of 24 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent
local parent = Package.Parent

local LuauPolyfill = require(parent.LuauPolyfill)
local Array = LuauPolyfill.Array
local Object = LuauPolyfill.Object
local Boolean = LuauPolyfill.Boolean
local String = LuauPolyfill.String
local Promise = require(parent.Promise)

local null = require(Package.utilities.globals.null)
local NULL = null.NULL

local LocalState2 = {}
local GraphQL = require(parent.GraphQL)

local visit = GraphQL.visit
local BREAK = GraphQL.BREAK
local invariant = require(Package.jsutils.invariant).invariant

local cache2 = require(script.Parent.Parent.cache)

local utilities = require(script.Parent.Parent.utilities)

local argumentsObjectFromField = utilities.argumentsObjectFromField
local buildQueryFromSelectionSet = utilities.buildQueryFromSelectionSet
local createFragmentMap = utilities.createFragmentMap
local getFragmentDefinitions = utilities.getFragmentDefinitions
local getMainDefinition = utilities.getMainDefinition
local hasDirectives = utilities.hasDirectives
local isField = utilities.isField
local isInlineFragment = utilities.isInlineFragment
local mergeDeep = utilities.mergeDeep
local mergeDeepArray = utilities.mergeDeepArray
local removeClientSetsFromDocument = utilities.removeClientSetsFromDocument
local resultKeyNameFromField = utilities.resultKeyNameFromField
local shouldInclude = utilities.shouldInclude
local ApolloClient_types = require(script.Parent.ApolloClient_types)

local types = require(script.Parent.types)

local core = require(script.Parent.Parent.link.core)

local cacheSlot = require(script.Parent.Parent.cache).cacheSlot

local LocalState = {}
LocalState.__index = LocalState

function LocalState.new(ref)
	local self = setmetatable({}, LocalState)
	local cache = ref.cache
	local client = ref.client
	local resolvers = ref.resolvers
	local fragmentMatcher = ref.fragmentMatcher

	self.cache = cache

	if client ~= nil then
		self.client = client
	end

	if resolvers ~= nil then
		self:addResolvers(resolvers)
	end

	if fragmentMatcher ~= nil then
		self:setFragmentMatcher(fragmentMatcher)
	end

	return self
end

function LocalState:addResolvers(resolvers)
	self.resolvers = Boolean.toJSBoolean(self.resolvers) and self.resolvers or {}
	if Array.isArray(resolvers) then
		Array.forEach(resolvers, function(resolver)
			self.resolvers = mergeDeep(self.resolvers, resolver)
		end)
	else
		self.resolvers = mergeDeep(self.resolvers, resolvers)
	end
end

function LocalState:setResolvers(resolvers)
	self.resolvers = {}
	self:addResolvers(resolvers)
end

function LocalState:getResolvers()
	return Boolean.toJSBoolean(self.resolvers) and self.resolvers or {}
end

function LocalState:runResolvers(ref)
	local document = ref.document
	local remoteResult = ref.remoteResult
	local context = ref.context
	local variables = ref.variables
	local onlyRunForcedResolvers = ref.onlyRunForcedResolvers
	if ref.onlyRunForcedResolvers == nil then
		onlyRunForcedResolvers = false
	end

	if Boolean.toJSBoolean(document) then
		return self:resolveDocument(
			document,
			remoteResult.data,
			context,
			variables,
			self.fragmentMatcher,
			onlyRunForcedResolvers
		):andThen(function(localResult)
			return Object.assign({}, remoteResult, { data = localResult.result })
		end)
	end

	return Promise.resolve(remoteResult)
end

function LocalState:setFragmentMatcher(fragmentMatcher)
	self.fragmentMatcher = fragmentMatcher
end

function LocalState:getFragmentMatcher()
	return self.fragmentMatcher
end

function LocalState:clientQuery(document)
	if hasDirectives({ "client" }, document) and Boolean.toJSBoolean(self.resolvers) then
		return document
	end

	return NULL
end

function LocalState:serverQuery(player)
	return removeClientSetsFromDocument(player)
end

function LocalState:prepareContext(context)
	local cache = self.cache
	return Object.assign({}, context, {
		cache = cache,
		getCacheKey = function(_, p)
			return cache:identify(p)
		end,
	})
end

function LocalState:addExportedVariables(document, variables, context)
	if variables == nil then
		variables = {}
	end
	if context == nil then
		context = {}
	end

	if Boolean.toJSBoolean(document) then
		local ref = self:buildRootValueFromCache(document, variables)
		return self:resolveDocument(
			document,
			Boolean.toJSBoolean(ref) and ref or {},
			self:prepareContext(context),
			variables
		):andThen(function(p)
			return Object.assign({}, variables, p.exportedVariables)
		end)
	end

	return Promise.resolve(Object.assign({}, variables))
end

function LocalState:shouldForceResolvers(document)
	local forceResolvers = false
	visit(document, {
		Directive = {
			enter = function(_self, node)
				if node.name.value == "client" and Boolean.toJSBoolean(node.arguments) then
					forceResolvers = Array.some(node.arguments, function(arg)
						return arg.name.value == "always"
							and arg.value.kind == "BooleanValue"
							and arg.value.value == true
					end)
					if forceResolvers then
						return BREAK
					end
				end
				return nil
			end,
		},
	})
	return forceResolvers
end

function LocalState:buildRootValueFromCache(document, variables)
	return self.cache:diff({
		query = buildQueryFromSelectionSet(document),
		variables = variables,
		returnPartialData = true,
		optimistic = false,
	}).result
end

function LocalState:resolveDocument(
	document,
	rootValue,
	context,
	variables,
	fragmentMatcher,
	onlyRunForcedResolvers: boolean?
)
	if context == nil then
		context = {}
	end
	if variables == nil then
		variables = {}
	end
	if fragmentMatcher == nil then
		fragmentMatcher = function(): boolean
			return true
		end
	end
	if onlyRunForcedResolvers == nil then
		onlyRunForcedResolvers = false
	end

	local mainDefinition = getMainDefinition(document)
	local fragments = getFragmentDefinitions(document)
	local fragmentMap = createFragmentMap(fragments)

	local definitionOperation = mainDefinition.operation

	local defaultOperationType
	if Boolean.toJSBoolean(definitionOperation) then
		defaultOperationType = string.upper(string.sub(definitionOperation, 1, 1))
			.. String.slice(definitionOperation, 2)
	else
		defaultOperationType = "Query"
	end

	local cache, client = self.cache, self.client
	local execContext = {
		fragmentMap = fragmentMap,
		context = Object.assign({}, context, {
			cache = cache,
			client = client,
		}),
		variables = variables,
		fragmentMatcher = fragmentMatcher,
		defaultOperationType = defaultOperationType,
		exportedVariables = {},
		onlyRunForcedResolvers = onlyRunForcedResolvers,
	}

	return self:resolveSelectionSet(mainDefinition.selectionSet, rootValue, execContext):andThen(function(result)
		return { result = result, exportedVariables = execContext.exportedVariables }
	end)
end

function LocalState:resolveSelectionSet(selectionSet, rootValue, execContext)
	local fragmentMap = execContext.fragmentMap
	local context = execContext.context
	local variables = execContext.variables
	local resultsToMerge = { rootValue }

	local function execute(selection)
		if not Boolean.toJSBoolean(shouldInclude(selection, variables)) then
			return Promise.resolve(nil)
		end

		if isField(selection) then
			return self:resolveField(selection, rootValue, execContext):andThen(function(fieldResult)
				if typeof(fieldResult) ~= "nil" then
					table.insert(resultsToMerge, { [resultKeyNameFromField(selection)] = fieldResult })
				end
			end)
		end

		local fragment

		if isInlineFragment(selection) then
			fragment = selection
		else
			fragment = fragmentMap[selection.name.value]
			invariant(fragment, ("No fragment named %s"):format(selection.name.value))
		end

		if fragment and fragment.typeCondition ~= nil then
			local typeCondition = fragment.typeCondition.name.value
			if Boolean.toJSBoolean(execContext:fragmentMatcher(rootValue, typeCondition, context)) then
				return self:resolveSelectionSet(fragment.selectionSet, rootValue, execContext)
					:andThen(function(p)
						table.insert(resultsToMerge, p)
					end)
			end
		end
		return Promise.resolve(nil)
	end

	return Promise.all(Array.map(selectionSet.selections, execute)):andThen(function()
		return mergeDeepArray(resultsToMerge)
	end)
end

function LocalState:resolveField(field, rootValue, execContext)
	local variables = execContext.variables
	local fieldName = field.name.value
	local aliasedFieldName = resultKeyNameFromField(field)
	local aliasUsed = fieldName ~= aliasedFieldName
	local defaultResult = Boolean.toJSBoolean(rootValue[aliasedFieldName]) and rootValue[aliasedFieldName]
		or rootValue[fieldName]
	local resultPromise = Promise.resolve(defaultResult)

	if not execContext.onlyRunForcedResolvers or self:shouldForceResolvers(field) then
		local resolverType = Boolean.toJSBoolean(rootValue.__typename) and rootValue.__typename
			or execContext.defaultOperationType

		local resolverMap
		if Boolean.toJSBoolean(self.resolvers) then
			resolverMap = self.resolvers[tostring(resolverType)]
		else
			resolverMap = self.resolvers
		end

		if Boolean.toJSBoolean(resolverMap) then
			local resolve = resolverMap[if aliasUsed then fieldName else aliasedFieldName]

			if Boolean.toJSBoolean(resolve) then
				resultPromise = Promise.resolve(
					cacheSlot:withValue(self.cache, resolve, {
						rootValue,
						argumentsObjectFromField(field, variables),
						execContext.context,
						{ field = field, fragmentMap = execContext.fragmentMap },
					})
				)
			end
		end
	end

	return resultPromise:andThen(function(result)
		if result == nil then
			result = defaultResult
		end

		if field.directives ~= nil then
			Array.forEach(field.directives, function(directive)
				if directive.name.value == "export" and Boolean.toJSBoolean(directive.arguments) then
					Array.forEach(directive.arguments, function(arg)
						if arg.name.value == "as" and arg.value.kind == "StringValue" then
							execContext.exportedVariables[arg.value.value] = result
						end
					end)
				end
			end)
		end

		if not Boolean.toJSBoolean(field.selectionSet) then
			return result
		end

		if result == nil or result == NULL then
			return result
		end

		if Array.isArray(result) then
			return self:resolveSubSelectedArray(field, result, execContext)
		end

		if Boolean.toJSBoolean(field.selectionSet) then
			return self:resolveSelectionSet(field.selectionSet, result, execContext)
		end
		return nil
	end)
end

function LocalState:resolveSubSelectedArray(field, result, execContext)
	return Promise.all(Array.map(result, function(item)
		if item == NULL then
			return NULL
		end

		if Array.isArray(item) then
			return self:resolveSubSelectedArray(field, item, execContext)
		end

		if Boolean.toJSBoolean(field.selectionSet) then
			return self:resolveSelectionSet(field.selectionSet, item, execContext)
		end
		return nil
	end))
end

LocalState2.LocalState = LocalState

return LocalState2