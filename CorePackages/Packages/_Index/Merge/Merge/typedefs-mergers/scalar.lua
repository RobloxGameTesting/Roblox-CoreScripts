-- 1 of 2 functions is the same as in Merge 0.3.2 (Roblox, MIT) and takes its names from there; others: the main chunk

local Package = script.Parent.Parent.Parent
local LuauPolyfill = require(Package.LuauPolyfill)
local Boolean = LuauPolyfill.Boolean
local Object = LuauPolyfill.Object
local Scalar = {}
local GraphQL = require(Package.GraphQL)
local Kind = GraphQL.Kind

local mergeDirectives = require(script.Parent.directives).mergeDirectives

local mergetypedefs_types = require(script.Parent["merge-typedefs_types"])

function Scalar.mergeScalar(node, existingNode, config)
	if existingNode then
		return {
			name = node.name,

			description = if Boolean.toJSBoolean(node.description) then node.description else existingNode.description,
			kind = (
				config and Boolean.toJSBoolean(config.convertExtensions)
				or node.kind == "ScalarTypeDefinition"
				or existingNode.kind == "ScalarTypeDefinition"
			)
				and "ScalarTypeDefinition"
				or "ScalarTypeExtension",

			loc = node.loc,
			directives = mergeDirectives(node.directives, existingNode.directives, config),
		}
	end

	if config and Boolean.toJSBoolean(config.convertExtensions) then
		return (Object.assign({}, node, { kind = Kind.SCALAR_TYPE_DEFINITION }))
	end
	return node
end

return Scalar