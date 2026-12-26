local Package = script.Parent.Parent
local LuauPolyfill = require(Package.LuauPolyfill)
local Array = LuauPolyfill.Array
local Boolean = LuauPolyfill.Boolean
local Object = LuauPolyfill.Object

local GetFieldsWithDirectives = {}
local GraphQL = require(Package.GraphQL)

local valueFromASTUntyped = GraphQL.valueFromASTUntyped

local types = require(script.Parent.types)

function GetFieldsWithDirectives.getFieldsWithDirectives(p, p2)
	local v = if p2 ~= nil then p2 else {}
	local fields = {}
	local separator = { "ObjectTypeDefinition", "ObjectTypeExtension" }
	if Boolean.toJSBoolean(v.includeInputTypes) then
		separator = Array.concat({}, separator, { "InputObjectTypeDefinition", "InputObjectTypeExtension" })
	end

	local filtered = Array.filter(p.definitions, function(definition)
		return Array.includes(separator, definition.kind)
	end)
	for _, v2 in filtered do
		local value = v2.name.value

		if v2.fields == nil then
			continue
		end

		for _, field in v2.fields do
			if Boolean.toJSBoolean(field.directives) and #field.directives > 0 then
				local value2 = field.name.value
				local text = ("%s.%s"):format(tostring(value), tostring(value2))
				local mapped = Array.map(field.directives, function(directive)
					return {
						name = directive.name.value,

						args = Array.reduce(
							Boolean.toJSBoolean(directive.arguments) and directive.arguments or {},
							function(p, value)
								return Object.assign(
									{},
									p,
									{
										[value.name.value] = valueFromASTUntyped(
											value.value,
											nil
										),
									}
								)
							end,
							{}
						),
					}
				end)

				fields[tostring(text)] = mapped
			end
		end
	end
	return fields
end

return GetFieldsWithDirectives