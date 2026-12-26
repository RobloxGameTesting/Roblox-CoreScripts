-- 35 of 36 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there; others: the main chunk

local parent2 = script.Parent.Parent.Parent
local parent3 = parent2.Parent

local LuauPolyfill = require(parent3.LuauPolyfill)
local Array = LuauPolyfill.Array
local Object = LuauPolyfill.Object
local Boolean = LuauPolyfill.Boolean
local String = LuauPolyfill.String

local Transform = {}

local GraphQL = require(parent3.GraphQL)

local visit = GraphQL.visit

local REMOVE = GraphQL.REMOVE
local invariant = require(parent2.jsutils.invariant).invariant

local getFromAST = require(script.Parent.getFromAST)
local checkDocument = getFromAST.checkDocument
local getOperationDefinition = getFromAST.getOperationDefinition
local getFragmentDefinition = getFromAST.getFragmentDefinition
local getFragmentDefinitions = getFromAST.getFragmentDefinitions
local getMainDefinition = getFromAST.getMainDefinition
local filterInPlace = require(script.Parent.Parent.common.filterInPlace).filterInPlace
local storeUtils = require(script.Parent.storeUtils)
local isField = storeUtils.isField
local isInlineFragment = storeUtils.isInlineFragment

local function createFragmentMap(fragments) -- 1 equivalent call inferred from this helper
	local symTable = {}
	Array.forEach(fragments, function(fragment)
		symTable[fragment.name.value] = fragment
	end)
	return symTable
end

local hasDirectivesInSelection
local removeArgumentsFromDocument
local removeFragmentSpreadFromDocument
local getAllFragmentSpreadsFromSelectionSet

local TYPENAME_FIELD = { kind = "Field", name = { kind = "Name", value = "__typename" } }

local function isEmpty(op, fragments) -- 1 equivalent call inferred from this helper
	return Array.every(op.selectionSet.selections, function(selection)
		return selection.kind == "FragmentSpread" and isEmpty(fragments[selection.name.value], fragments)
	end, nil)
end

local function nullIfDocIsEmpty(doc) -- 3 equivalent calls inferred from this helper
	if isEmpty( -- inferred equivalent call
		getOperationDefinition(doc) or getFragmentDefinition(doc),
		createFragmentMap(getFragmentDefinitions(doc)) -- inferred equivalent call
	) then
		return nil
	end

	return doc
end

local function getDirectiveMatcher(directives) -- 3 equivalent calls inferred from this helper
	return function(directive)
		return Array.some(directives, function(dir)
			return Boolean.toJSBoolean(dir.name) and dir.name == directive.name.value
				or Boolean.toJSBoolean(dir.test) and dir:test(directive)
		end)
	end
end

local function removeDirectivesFromDocument(directives, doc)
	local variablesInUse = {}
	local variablesToRemove = {}

	local fragmentSpreadsInUse = {}
	local fragmentSpreadsToRemove = {}

	local modifiedDoc = nullIfDocIsEmpty(visit(doc, { -- inferred equivalent call
		Variable = {
			enter = function(_self, node, _key, parent)
				if parent.kind ~= "VariableDefinition" then
					variablesInUse[node.name.value] = true
				end
				return nil
			end,
		},
		Field = {
			enter = function(_self, node)
				if
					Boolean.toJSBoolean(directives)
					and Boolean.toJSBoolean(node.directives)
					and Array.some(directives, function(directive)
						return directive.remove
					end)
					and node.directives
					and Array.some(node.directives, getDirectiveMatcher(directives)) -- inferred equivalent call
				then
					if node.arguments then
						Array.forEach(node.arguments, function(arg)
							if arg.value.kind == "Variable" then
								table.insert(variablesToRemove, { name = arg.value.name.value })
							end
						end)
					end

					if node.selectionSet then
						Array.forEach(
							getAllFragmentSpreadsFromSelectionSet(node.selectionSet),
							function(frag)
								table.insert(fragmentSpreadsToRemove, { name = frag.name.value })
							end
						)
					end

					return REMOVE
				end

				return nil
			end,
		},
		FragmentSpread = {
			enter = function(_, p)
				fragmentSpreadsInUse[p.name.value] = true
			end,
		},
		Directive = {
			enter = function(_self, node)
				if Boolean.toJSBoolean(getDirectiveMatcher(directives)(node)) then -- inferred equivalent call
					return REMOVE
				end
				return nil
			end,
		},
	}))

	if Boolean.toJSBoolean(modifiedDoc) and Boolean.toJSBoolean(#filterInPlace(variablesToRemove, function(p)
		return not not Boolean.toJSBoolean(p.name) and not variablesInUse[p.name]
	end)) then
		modifiedDoc = removeArgumentsFromDocument(variablesToRemove, modifiedDoc)
	end

	if Boolean.toJSBoolean(modifiedDoc) and Boolean.toJSBoolean(#filterInPlace(fragmentSpreadsToRemove, function(p)
		return not not Boolean.toJSBoolean(p.name) and not fragmentSpreadsInUse[p.name]
	end)) then
		modifiedDoc = removeFragmentSpreadFromDocument(fragmentSpreadsToRemove, modifiedDoc)
	end

	return modifiedDoc
end
Transform.removeDirectivesFromDocument = removeDirectivesFromDocument

local addTypenameToDocument = Object.assign(
	setmetatable({}, {
		__call = function(_self, doc)
			return visit(checkDocument(doc), {
				SelectionSet = {
					enter = function(_self, node, _key, parent)
						if Boolean.toJSBoolean(parent) and parent.kind == "OperationDefinition" then
							return
						end

						local selections = node.selections
						if not Boolean.toJSBoolean(selections) then
							return
						end

						local skip = Array.some(selections, function(selection)
							return isField(selection)
								and (
									selection.name.value == "__typename"
									or String.lastIndexOf(selection.name.value, "__", 1) == 1
								)
						end)

						if skip then
							return
						end

						if
							isField(parent)
							and Boolean.toJSBoolean(parent.directives)
							and Boolean.toJSBoolean(Array.some(parent.directives, function(directive)
								return directive.name.value == "export"
							end))
						then
							return
						end

						return Object.assign(
							{},
							node,
							{ selections = Array.concat({}, selections, { TYPENAME_FIELD }) }
						)
					end,
				},
			})
		end,
	}),
	{
		added = function(_, p): boolean
			return p == TYPENAME_FIELD
		end,
	}
)
Transform.addTypenameToDocument = addTypenameToDocument

local connectionRemoveConfig = {
	test = function(_self, directive): boolean
		local willRemove = directive.name.value == "connection"
		if
			willRemove
			and (not Boolean.toJSBoolean(directive.arguments) or Array.some(directive.arguments, function(argument)
				return argument.name.value == "key"
			end))
		then
			invariant.warn(
				"Removing an @connection directive even though it does not have a key. You may want to use the key parameter to specify a store key."
			)
		end

		return willRemove
	end,
}

function Transform.removeConnectionDirectiveFromDocument(doc)
	return removeDirectivesFromDocument({ connectionRemoveConfig }, checkDocument(doc))
end

local function hasDirectivesInSelectionSet(directives, selectionSet, nestedCheck: boolean?) -- 1 equivalent call inferred from this helper
	if nestedCheck == nil then
		nestedCheck = true
	end

	return selectionSet and selectionSet.selections and Array.some(selectionSet.selections, function(selection)
		return hasDirectivesInSelection(directives, selection, nestedCheck)
	end) or false
end

function hasDirectivesInSelection(directives, selection, nestedCheck: boolean?)
	if nestedCheck == nil then
		nestedCheck = true
	end

	if not isField(selection) then
		return true
	end

	if not selection.directives then
		return false
	end

	return Array.some(selection.directives, getDirectiveMatcher(directives)) -- inferred equivalent call
		or nestedCheck and hasDirectivesInSelectionSet(directives, selection.selectionSet, nestedCheck) -- inferred equivalent call
		or false
end

local function getArgumentMatcher(config) -- 1 equivalent call inferred from this helper
	return function(argument)
		return Array.some(config, function(aConfig)
			return argument.value
				and argument.value.kind == "Variable"
				and argument.value.name
				and (aConfig.name == argument.value.name.value or aConfig.test and aConfig.test(
					aConfig,
					argument
				))
				or false
		end)
	end
end

function removeArgumentsFromDocument(config, doc)
	local argMatcher = getArgumentMatcher(config) -- inferred equivalent call
	return nullIfDocIsEmpty(visit(doc, { -- inferred equivalent call
		OperationDefinition = {
			enter = function(_self, node)
				return Object.assign({}, node, {
					variableDefinitions = node.variableDefinitions
						and Array.filter(node.variableDefinitions, function(variableDefinition)
							return not Array.some(config, function(p)
								return p.name == variableDefinition.variable.name.value
							end)
						end)
						or {},
				})
			end,
		},

		Field = {
			enter = function(_self, node)
				local shouldRemoveField = Array.some(config, function(p)
					return p.remove
				end)

				if shouldRemoveField then
					local argMatchCount = 0
					if node.arguments then
						Array.forEach(node.arguments, function(arg)
							if argMatcher(arg) then
								argMatchCount += 1
							end
						end)
					end

					if argMatchCount == 1 then
						return REMOVE
					end
				end
				return nil
			end,
		},

		Argument = {
			enter = function(_self, node)
				if Boolean.toJSBoolean(argMatcher(node)) then
					return REMOVE
				end
				return nil
			end,
		},
	}))
end
Transform.removeArgumentsFromDocument = removeArgumentsFromDocument

function removeFragmentSpreadFromDocument(config, doc)
	local function enter(_self, node)
		if Array.some(config, function(p)
			return p.name == node.name.value
		end) then
			return REMOVE
		end
		return nil
	end

	return nullIfDocIsEmpty(visit(doc, { FragmentSpread = { enter = enter }, FragmentDefinition = { enter = enter } })) -- inferred equivalent call
end
Transform.removeFragmentSpreadFromDocument = removeFragmentSpreadFromDocument

function getAllFragmentSpreadsFromSelectionSet(selectionSet)
	local allFragments = {}
	Array.forEach(selectionSet.selections, function(selection)
		if (isField(selection) or isInlineFragment(selection)) and selection.selectionSet then
			Array.forEach(
				getAllFragmentSpreadsFromSelectionSet(selection.selectionSet),
				function(allFragment)
					table.insert(allFragments, allFragment)
				end
			)
		elseif selection.kind == "FragmentSpread" then
			table.insert(allFragments, selection)
		end
	end)
	return allFragments
end

function Transform.buildQueryFromSelectionSet(document)
	local definition = getMainDefinition(document)
	local definitionOperation = definition.operation

	if definitionOperation == "query" then
		return document
	end

	local modifiedDoc = visit(document, {
		OperationDefinition = {
			enter = function(_self, node)
				return Object.assign({}, node, { operation = "query" })
			end,
		},
	})
	return modifiedDoc
end

function Transform.removeClientSetsFromDocument(document)
	checkDocument(document)

	local modifiedDoc = removeDirectivesFromDocument({
		{
			test = function(_, p): boolean
				return p.name.value == "client"
			end,
			remove = true,
		},
	}, document)

	if Boolean.toJSBoolean(modifiedDoc) then
		modifiedDoc = visit(modifiedDoc, {
			FragmentDefinition = {
				enter = function(_self, node)
					if node.selectionSet then
						local isTypenameOnly = Array.every(node.selectionSet.selections, function(selection)
							return isField(selection) and selection.name.value == "__typename"
						end)
						if Boolean.toJSBoolean(isTypenameOnly) then
							return REMOVE
						end
					end
					return nil
				end,
			},
		})
	end

	return modifiedDoc
end

return Transform