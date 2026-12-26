-- 1 of 2 functions is the same as in Merge 0.3.2 (Roblox, MIT) and takes its names from there; others: the main chunk

local Package = script.Parent.Parent.Parent
local LuauPolyfill = require(Package.LuauPolyfill)
local Boolean = LuauPolyfill.Boolean
local Object = LuauPolyfill.Object
local Union = {}
local GraphQL = require(Package.GraphQL)
local Kind = GraphQL.Kind

local mergeDirectives = require(script.Parent.directives).mergeDirectives
local mergeNamedTypeArray = require(script.Parent["merge-named-type-array"]).mergeNamedTypeArray

local mergetypedefs_types = require(script.Parent["merge-typedefs_types"])

function Union.mergeUnion(first, second, config)
	if second then
		return {
			name = first.name,

			description = if Boolean.toJSBoolean(first.description) then first.description else second.description,

			directives = mergeDirectives(first.directives, second.directives, config),

			kind = if config and Boolean.toJSBoolean(config.convertExtensions) or first.kind == "UnionTypeDefinition" or second.kind == "UnionTypeDefinition"
				then Kind.UNION_TYPE_DEFINITION
				else Kind.UNION_TYPE_EXTENSION,
			loc = first.loc,
			types = mergeNamedTypeArray(first.types, second.types, config),
		}
	end

	if config and Boolean.toJSBoolean(config.convertExtensions) then
		return (Object.assign({}, first, { kind = Kind.UNION_TYPE_DEFINITION }))
	end
	return first
end

return Union