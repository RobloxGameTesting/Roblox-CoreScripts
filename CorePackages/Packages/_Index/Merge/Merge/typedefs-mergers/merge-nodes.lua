-- 2 of 3 functions are the same as in Merge 0.3.2 (Roblox, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent.Parent
local LuauPolyfill = require(Package.LuauPolyfill)
local Array = LuauPolyfill.Array
local Boolean = LuauPolyfill.Boolean
local Object = LuauPolyfill.Object

local Map = LuauPolyfill.Map

local MergeNodes = {}

local mergetypedefs_types = require(script.Parent["merge-typedefs_types"])

local GraphQL = require(Package.GraphQL)

local Kind = GraphQL.Kind

local mergeType = require(script.Parent.type).mergeType
local mergeEnum = require(script.Parent.enum).mergeEnum
local mergeScalar = require(script.Parent.scalar).mergeScalar
local mergeUnion = require(script.Parent.union).mergeUnion
local mergeInputType = require(script.Parent["input-type"]).mergeInputType
local mergeInterface = require(script.Parent.interface).mergeInterface
local mergeDirective = require(script.Parent.directives).mergeDirective
local mergeSchemaDefs = require(script.Parent["schema-def"]).mergeSchemaDefs
local Utils = require(Package.Utils)

local collectComment = Utils.collectComment

MergeNodes.schemaDefSymbol = "SCHEMA_DEF_SYMBOL"

local function isNamedDefinitionNode(definitionNode): boolean -- 1 equivalent call inferred from this helper
	return Array.indexOf(Object.keys(definitionNode), "name") ~= -1
end
MergeNodes.isNamedDefinitionNode = isNamedDefinitionNode
function MergeNodes.mergeGraphQLNodes(nodes, config)
	local mergedResultMap = Map.new()

	for _, nodeDefinition in nodes do
		if Boolean.toJSBoolean(isNamedDefinitionNode(nodeDefinition)) then -- inferred equivalent call
			local name
			if typeof(nodeDefinition.name) == "table" then
				name = nodeDefinition.name.value
			end

			if config and Boolean.toJSBoolean(config.commentDescriptions) then
				collectComment(nodeDefinition)
			end
			if name ~= nil then
				if
					config and typeof(config.exclusions) == "table" and Array.includes(config.exclusions, name .. ".*")
					or config and typeof(config.exclusions) == "table" and Array.includes(config.exclusions, name)
				then
					mergedResultMap:delete(name)
				else
					local condition_ = nodeDefinition.kind
					if condition_ == Kind.OBJECT_TYPE_DEFINITION or condition_ == Kind.OBJECT_TYPE_EXTENSION then
						mergedResultMap:set(
							name,
							mergeType(nodeDefinition, mergedResultMap:get(name), config)
						)
					elseif condition_ == Kind.ENUM_TYPE_DEFINITION or condition_ == Kind.ENUM_TYPE_EXTENSION then
						mergedResultMap:set(
							name,
							mergeEnum(nodeDefinition, mergedResultMap:get(name), config)
						)
					elseif condition_ == Kind.UNION_TYPE_DEFINITION or condition_ == Kind.UNION_TYPE_EXTENSION then
						mergedResultMap:set(
							name,
							mergeUnion(nodeDefinition, mergedResultMap:get(name), config)
						)
					elseif condition_ == Kind.SCALAR_TYPE_DEFINITION or condition_ == Kind.SCALAR_TYPE_EXTENSION then
						mergedResultMap:set(
							name,
							mergeScalar(nodeDefinition, mergedResultMap:get(name), config)
						)
					elseif
						condition_ == Kind.INPUT_OBJECT_TYPE_DEFINITION
						or condition_ == Kind.INPUT_OBJECT_TYPE_EXTENSION
					then
						mergedResultMap:set(
							name,
							mergeInputType(nodeDefinition, mergedResultMap:get(name), config)
						)
					elseif
						condition_ == Kind.INTERFACE_TYPE_DEFINITION
						or condition_ == Kind.INTERFACE_TYPE_EXTENSION
					then
						mergedResultMap:set(
							name,
							mergeInterface(nodeDefinition, mergedResultMap:get(name), config)
						)
					elseif condition_ == Kind.DIRECTIVE_DEFINITION then
						mergedResultMap:set(name, mergeDirective(nodeDefinition, (mergedResultMap:get(name))))
					end
				end
			end
		elseif nodeDefinition.kind == Kind.SCHEMA_DEFINITION or nodeDefinition.kind == Kind.SCHEMA_EXTENSION then
			mergedResultMap:set(
				"SCHEMA_DEF_SYMBOL",
				mergeSchemaDefs(
					nodeDefinition,
					mergedResultMap:get("SCHEMA_DEF_SYMBOL"),
					config
				)
			)
		end
	end

	return mergedResultMap
end

return MergeNodes