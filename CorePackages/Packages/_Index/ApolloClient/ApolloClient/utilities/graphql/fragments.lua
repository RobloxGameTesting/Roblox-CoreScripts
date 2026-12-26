-- 5 of 5 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there

local srcWorkspace = script.Parent.Parent.Parent
local rootWorkspace = srcWorkspace.Parent

local LuauPolyfill = require(rootWorkspace.LuauPolyfill)
local Array = LuauPolyfill.Array
local Boolean = LuauPolyfill.Boolean
local Object = LuauPolyfill.Object

local exports = {}
local graphqlModule = require(rootWorkspace.GraphQL)

local invariant = require(srcWorkspace.jsutils.invariant).invariant
local Error = LuauPolyfill.Error

function exports.getFragmentQueryDocument(document, fragmentName: string?)
	local actualFragmentName = fragmentName

	local fragments = {}
	Array.forEach(document.definitions, function(definition)
		if definition.kind == "OperationDefinition" then
			error(
				Error.new(
					("Found a %s operation%s. "):format(
						tostring(definition.operation),
						if Boolean.toJSBoolean(definition.name) then (" named '%s'"):format(tostring(definition.name.value)) else ""
					) .. "No operations are allowed when using a fragment as a query. Only fragments are allowed."
				)
			)
		end

		if definition.kind == "FragmentDefinition" then
			table.insert(fragments, definition)
		end
	end)

	if typeof(actualFragmentName) == "nil" then
		invariant(
			#fragments == 1,
			string.format(
				"Found %s fragments. `fragmentName` must be provided when there is not exactly 1 fragment.",
				tostring(#fragments)
			)
		)
		actualFragmentName = fragments[1].name.value
	end

	local query = Object.assign({}, document, {
		definitions = Array.concat({}, {
			{
				kind = "OperationDefinition",
				operation = "query",
				selectionSet = {
					kind = "SelectionSet",
					selections = {
						{
							kind = "FragmentSpread",
							name = { kind = "Name", value = actualFragmentName },
						},
					},
				},
			},
		}, document.definitions),
	})
	return query
end

function exports.createFragmentMap(fragments_)
	local fragments = if fragments_ ~= nil then fragments_ else {}
	local symTable = {}
	Array.forEach(fragments, function(fragment)
		symTable[fragment.name.value] = fragment
	end)
	return symTable
end

function exports.getFragmentFromSelection(selection, fragmentMap)
	local condition_ = selection.kind
	if condition_ == "InlineFragment" then
		return selection
	elseif condition_ == "FragmentSpread" then
		local fragment = fragmentMap and fragmentMap[selection.name.value]

		invariant(fragment, ("No fragment named %s."):format(selection.name.value))
		return fragment
	end
	return nil
end

return exports