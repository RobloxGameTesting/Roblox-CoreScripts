-- 2 of 3 functions are the same as in Merge 0.3.2 (Roblox, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent.Parent
local LuauPolyfill = require(Package.LuauPolyfill)
local Array = LuauPolyfill.Array
local Boolean = LuauPolyfill.Boolean
local Object = LuauPolyfill.Object

local SchemaDef = {}

local GraphQL = require(Package.GraphQL)
local Kind = GraphQL.Kind

local mergeDirectives = require(script.Parent.directives).mergeDirectives

local mergetypedefs_types = require(script.Parent["merge-typedefs_types"])

local DEFAULT_OPERATION_TYPE_NAME_MAP = { query = "Query", mutation = "Mutation", subscription = "Subscription" }

SchemaDef.DEFAULT_OPERATION_TYPE_NAME_MAP = DEFAULT_OPERATION_TYPE_NAME_MAP
local function mergeOperationTypes(opNodeList_, existingOpNodeList_)
	local opNodeList = if opNodeList_ ~= nil then opNodeList_ else {}
	local existingOpNodeList = if existingOpNodeList_ ~= nil then existingOpNodeList_ else {}
	local finalOpNodeList = {}

	for _, opNodeType in DEFAULT_OPERATION_TYPE_NAME_MAP do
		local ref = Array.find(opNodeList, function(opNode)
			return opNode.operation == opNodeType
		end)
		local opNode = Boolean.toJSBoolean(ref) and ref or Array.find(existingOpNodeList, function(existingOpNode)
			return existingOpNode.operation == opNodeType
		end)

		if opNode then
			table.insert(finalOpNodeList, opNode)
		end
	end
	return finalOpNodeList
end
function SchemaDef.mergeSchemaDefs(node, existingNode, config)
	local v

	if Boolean.toJSBoolean(existingNode) then
		v = {
			kind = if node.kind == Kind.SCHEMA_DEFINITION or existingNode.kind == Kind.SCHEMA_DEFINITION
				then Kind.SCHEMA_DEFINITION
				else Kind.SCHEMA_EXTENSION,

			description = Boolean.toJSBoolean(node.description) and node.description or existingNode.description,

			directives = mergeDirectives(node.directives, existingNode.directives, config),
			operationTypes = mergeOperationTypes(node.operationTypes, existingNode.operationTypes),
		}
	elseif config and Boolean.toJSBoolean(config.convertExtensions) then
		v = Object.assign({}, node, { kind = Kind.SCHEMA_DEFINITION })
	else
		v = node
	end

	return v
end

return SchemaDef