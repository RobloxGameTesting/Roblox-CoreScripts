-- 5 of 6 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent
local LuauPolyfill = require(Package.Parent.LuauPolyfill)
local Array = LuauPolyfill.Array
local Object = LuauPolyfill.Object

local inspect = require(Package.jsutils.inspect).inspect

local ast = require(Package.language.ast)

local isNode = require(script.Parent.ast).isNode

local QueryDocumentKeys = {
	Name = {},

	Document = { "definitions" },
	OperationDefinition = {
		"name",
		"variableDefinitions",
		"directives",
		"selectionSet",
	},
	VariableDefinition = { "variable", "type", "defaultValue", "directives" },
	Variable = { "name" },
	SelectionSet = { "selections" },
	Field = { "alias", "name", "arguments", "directives", "selectionSet" },
	Argument = { "name", "value" },

	FragmentSpread = { "name", "directives" },
	InlineFragment = { "typeCondition", "directives", "selectionSet" },
	FragmentDefinition = {
		"name",

		"variableDefinitions",
		"typeCondition",
		"directives",
		"selectionSet",
	},

	IntValue = {},
	FloatValue = {},
	StringValue = {},
	BooleanValue = {},
	NullValue = {},
	EnumValue = {},
	ListValue = { "values" },
	ObjectValue = { "fields" },
	ObjectField = { "name", "value" },

	Directive = { "name", "arguments" },

	NamedType = { "name" },
	ListType = { "type" },
	NonNullType = { "type" },

	SchemaDefinition = { "description", "directives", "operationTypes" },
	OperationTypeDefinition = { "type" },

	ScalarTypeDefinition = { "description", "name", "directives" },
	ObjectTypeDefinition = {
		"description",
		"name",
		"interfaces",
		"directives",
		"fields",
	},
	FieldDefinition = { "description", "name", "arguments", "type", "directives" },
	InputValueDefinition = {
		"description",
		"name",
		"type",
		"defaultValue",
		"directives",
	},
	InterfaceTypeDefinition = {
		"description",
		"name",
		"interfaces",
		"directives",
		"fields",
	},
	UnionTypeDefinition = { "description", "name", "directives", "types" },
	EnumTypeDefinition = { "description", "name", "directives", "values" },
	EnumValueDefinition = { "description", "name", "directives" },
	InputObjectTypeDefinition = { "description", "name", "directives", "fields" },

	DirectiveDefinition = { "description", "name", "arguments", "locations" },

	SchemaExtension = { "directives", "operationTypes" },

	ScalarTypeExtension = { "name", "directives" },
	ObjectTypeExtension = { "name", "interfaces", "directives", "fields" },
	InterfaceTypeExtension = { "name", "interfaces", "directives", "fields" },
	UnionTypeExtension = { "name", "directives", "types" },
	EnumTypeExtension = { "name", "directives", "values" },
	InputObjectTypeExtension = { "name", "directives", "fields" },
}

local BREAK = Object.freeze({})

local NULL = require(Package.luaUtils.null)

local getVisitFn

local function visit(root, visitor, visitorKeys_)
	local visitorKeys = visitorKeys_ or QueryDocumentKeys
	local stack
	local inArray = Array.isArray(root)
	local keys = { root }
	local index = 0
	local edits = {}

	local parent
	local path = {}
	local ancestors = {}
	local newRoot = root

	repeat
		index += 1
		local isLeaving = index == #keys + 1
		local isEdited = isLeaving and #edits ~= 0
		local node, key

		if isLeaving then
			key = if #ancestors ~= 0 then path[#path] else nil

			node = parent
			parent = table.remove(ancestors)
			if isEdited then
				if inArray then
					node = Array.slice(node)
				else
					local clone = {}
					for k in pairs(node) do
						clone[k] = node[k]
					end
					node = clone
				end

				local editOffset = 0
				for ii = 1, #edits do
					local editKey = edits[ii][1]
					local editValue = edits[ii][2]
					if inArray then
						editKey -= editOffset
					end
					if inArray and editValue == nil then
						Array.splice(node, editKey, 1)
						editOffset += 1
					else
						node[editKey] = editValue
					end
				end
			end
			index = stack.index
			keys = stack.keys
			edits = stack.edits
			inArray = stack.inArray
			stack = stack.prev
		else
			key = if parent then (if inArray then index else keys[index]) else nil

			node = if parent then parent[key] else newRoot

			if node == nil or node == NULL then
				continue
			end

			if parent then
				table.insert(path, key)
			end
		end

		local result
		if not Array.isArray(node) then
			if not isNode(node) then
				error("Invalid AST Node: " .. inspect(node) .. ".")
			end
			local visitFn = getVisitFn(visitor, node.kind, isLeaving)
			if visitFn then
				result = visitFn(visitor, node, key, parent, path, ancestors)

				if result == BREAK then
					break
				end

				if result == false then
					if not isLeaving then
						table.remove(path)
						continue
					end
				elseif result ~= nil or result == NULL then
					if result == NULL then
						result = nil
					end
					table.insert(edits, { key, result })
					if not isLeaving then
						if isNode(result) then
							node = result
						else
							table.remove(path)
							continue
						end
					end
				end
			end
		end

		if result == nil and isEdited then
			table.insert(edits, { key, node })
		end

		if isLeaving then
			table.remove(path)
		else
			stack = {
				inArray = inArray,
				index = index,
				keys = keys,
				edits = edits,
				prev = stack,
			}
			inArray = Array.isArray(node)

			keys = if inArray then node else visitorKeys[node.kind] or {}

			index = 0
			edits = {}
			if parent then
				table.insert(ancestors, parent)
			end
			parent = node
		end
	until stack == nil
	if #edits ~= 0 then
		newRoot = edits[#edits][2]
	end

	return newRoot
end

local function visitInParallel(visitors)
	local skipping = {}

	return {
		enter = function(self, node, ...)
			for i = 1, #visitors do
				if skipping[i] == nil then
					local fn = getVisitFn(visitors[i], node.kind, false)
					if fn then
						local result = fn(visitors[i], node, ...)
						if result == false then
							skipping[i] = node
						elseif result == BREAK then
							skipping[i] = BREAK
						elseif result ~= nil then
							return result
						end
					end
				end
			end
		end,

		leave = function(self, ...)
			local node = ...
			for i = 1, #visitors do
				if skipping[i] == nil then
					local fn = getVisitFn(visitors[i], node.kind, true)
					if fn then
						local result = fn(visitors[i], ...)
						if result == BREAK then
							skipping[i] = BREAK
						elseif result ~= nil and result ~= false then
							return result
						end
					end
				elseif skipping[i] == node then
					skipping[i] = nil
				end
			end
		end,
	}
end

function getVisitFn(visitor, kind: string, isLeaving: boolean)
	local kindVisitor = visitor[kind]
	if kindVisitor then
		if not isLeaving and type(kindVisitor) == "function" then
			return kindVisitor
		end
		local kindSpecificVisitor
		if typeof(kindVisitor) ~= "function" then
			if isLeaving then
				kindSpecificVisitor = kindVisitor.leave
			else
				kindSpecificVisitor = kindVisitor.enter
			end
		end
		if type(kindSpecificVisitor) == "function" then
			return kindSpecificVisitor
		end
	else
		local specificVisitor = if isLeaving then visitor.leave else visitor.enter

		if specificVisitor then
			if type(specificVisitor) == "function" then
				return specificVisitor
			end

			local specificKindVisitor = specificVisitor[kind]
			if type(specificKindVisitor) == "function" then
				return specificKindVisitor
			end
		end
	end
end

return {
	BREAK = BREAK,
	REMOVE = NULL,
	visit = visit,
	visitInParallel = visitInParallel,
	getVisitFn = getVisitFn,
	QueryDocumentKeys = QueryDocumentKeys,
}