-- 2 of 3 functions are the same as in Merge 0.3.2 (Roblox, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent.Parent
local LuauPolyfill = require(Package.LuauPolyfill)
local Boolean = LuauPolyfill.Boolean
local Error = LuauPolyfill.Error
local Object = LuauPolyfill.Object
local Interface = {}

local mergetypedefs_types = require(script.Parent["merge-typedefs_types"])

local GraphQL = require(Package.GraphQL)

local Kind = GraphQL.Kind

local mergeFields = require(script.Parent.fields).mergeFields
local mergeDirectives = require(script.Parent.directives).mergeDirectives

local mergeNamedTypeArray = require(script.Parent["merge-named-type-array"]).mergeNamedTypeArray

function Interface.mergeInterface(node, existingNode, config)
	if Boolean.toJSBoolean(existingNode) then
		local ok, result = pcall(function()
			return {
				name = node.name,

				description =
					if Boolean.toJSBoolean(node.description) then node.description else existingNode.description,

				kind = (
					Boolean.toJSBoolean(config and config.convertExtensions)
					or node.kind == "InterfaceTypeDefinition"
					or existingNode.kind == "InterfaceTypeDefinition"
				)
					and "InterfaceTypeDefinition"
					or "InterfaceTypeExtension",

				loc = node.loc,
				fields = mergeFields(node, node.fields, existingNode.fields, config),
				directives = mergeDirectives(node.directives, existingNode.directives, config),
				interfaces = if Boolean.toJSBoolean(node.interfaces)
					then mergeNamedTypeArray(node.interfaces, existingNode.interfaces, config)
					else nil,
			}
		end)

		if not ok then
			error(
				Error.new(
					('Unable to merge GraphQL interface "%s": %s'):format(
						tostring(node.name.value),
						tostring(result.message)
					)
				)
			)
		end

		return result
	end

	if Boolean.toJSBoolean(if typeof(config) == "table" then config.convertExtensions else nil) then
		return (Object.assign({}, node, { kind = Kind.INTERFACE_TYPE_DEFINITION }))
	end
	return node
end

return Interface