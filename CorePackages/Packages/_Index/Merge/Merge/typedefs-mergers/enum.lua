-- 1 of 2 functions is the same as in Merge 0.3.2 (Roblox, MIT) and takes its names from there; others: the main chunk

local Package = script.Parent.Parent.Parent
local LuauPolyfill = require(Package.LuauPolyfill)
local Boolean = LuauPolyfill.Boolean
local Object = LuauPolyfill.Object
local Enum = {}
local GraphQL = require(Package.GraphQL)

local Kind = GraphQL.Kind

local mergeDirectives = require(script.Parent.directives).mergeDirectives
local mergeEnumValues = require(script.Parent["enum-values"]).mergeEnumValues

local mergetypedefs_types = require(script.Parent["merge-typedefs_types"])

function Enum.mergeEnum(e1, e2, config)
	local v

	if Boolean.toJSBoolean(e2) then
		v = {
			name = e1.name,

			description = if Boolean.toJSBoolean(e1.description) then e1.description else e2.description,

			kind = (
				config and Boolean.toJSBoolean(config.convertExtensions)
				or e1.kind == "EnumTypeDefinition"
				or e2.kind == "EnumTypeDefinition"
			)
				and "EnumTypeDefinition"
				or "EnumTypeExtension",

			loc = e1.loc,
			directives = mergeDirectives(e1.directives, e2.directives, config),
			values = mergeEnumValues(e1.values, e2.values, config),
		}
	elseif config and Boolean.toJSBoolean(config.convertExtensions) then
		v = Object.assign({}, e1, { kind = Kind.ENUM_TYPE_DEFINITION })
	else
		v = e1
	end

	return v
end

return Enum