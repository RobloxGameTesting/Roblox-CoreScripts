local Package = script.Parent.Parent
local LuauPolyfill = require(Package.LuauPolyfill)
local Array = LuauPolyfill.Array
local Boolean = LuauPolyfill.Boolean
local Map = LuauPolyfill.Map
local Set = LuauPolyfill.Set

local CollectFields = {}

local memoize5 = require(script.Parent.memoize).memoize5

local GraphQL = require(Package.GraphQL)

local Kind = GraphQL.Kind

local getDirectiveValues = GraphQL.getDirectiveValues
local GraphQLSkipDirective = GraphQL.GraphQLSkipDirective
local GraphQLIncludeDirective = GraphQL.GraphQLIncludeDirective
local isAbstractType = GraphQL.isAbstractType
local typeFromAST = GraphQL.typeFromAST

local shouldIncludeNode
local getFieldEntryKey
local doesFragmentConditionMatch

local function collectFields(object, dict, p, p2, selectionSet, map, set)
	for _, selection in selectionSet.selections do
		local kind = selection.kind
		if kind == Kind.FIELD then
			if Boolean.toJSBoolean(shouldIncludeNode(p, selection)) then
				local fieldEntryKey = getFieldEntryKey(selection)

				local list = map:get(fieldEntryKey)
				if list ~= nil then
					table.insert(list, selection)
				else
					map:set(fieldEntryKey, { selection })
				end
			end
		elseif kind == Kind.INLINE_FRAGMENT then
			if shouldIncludeNode(p, selection) and doesFragmentConditionMatch(object, selection, p2) then
				collectFields(
					object,
					dict,
					p,
					p2,
					selection.selectionSet,
					map,
					set
				)
			end
		elseif kind == Kind.FRAGMENT_SPREAD then
			local value = selection.name.value
			if not set:has(value) and shouldIncludeNode(p, selection) then
				set:add(value)
				local entry = dict[tostring(value)]

				if
					Boolean.toJSBoolean(entry)
					and Boolean.toJSBoolean(doesFragmentConditionMatch(object, entry, p2))
				then
					collectFields(
						object,
						dict,
						p,
						p2,
						entry.selectionSet,
						map,
						set
					)
				end
			end
		end
	end

	return map
end
CollectFields.collectFields = collectFields

function shouldIncludeNode(p, selection): boolean
	local directiveValues = getDirectiveValues(GraphQLSkipDirective, selection, p)
	if (if typeof(directiveValues) == "table" then directiveValues["if"] else nil) == true then
		return false
	end
	local directiveValues2 = getDirectiveValues(GraphQLIncludeDirective, selection, p)
	return (if typeof(directiveValues2) == "table" then directiveValues2["if"] else nil) ~= false
end

function doesFragmentConditionMatch(object, p, p2)
	local typeCondition = p.typeCondition
	if not Boolean.toJSBoolean(typeCondition) then
		return true
	end

	local typeFromAST2 = typeFromAST(object, typeCondition)

	if typeFromAST2 == p2 then
		return true
	end
	if Boolean.toJSBoolean(isAbstractType(typeFromAST2)) then
		local possibleTypes = object:getPossibleTypes(typeFromAST2)

		return Array.includes(possibleTypes, p2)
	end
	return false
end

function getFieldEntryKey(selection)
	return if selection.alias then selection.alias.value else selection.name.value
end

local collectSubFields = memoize5(
	function(object, p, p2, p3, items)
		local map = Map.new()
		local set = Set.new()

		for _, item in items do
			if item.selectionSet then
				collectFields(
					object,
					p,
					p2,
					p3,
					item.selectionSet,
					map,
					set
				)
			end
		end
		return map
	end
)
CollectFields.collectSubFields = collectSubFields
return CollectFields