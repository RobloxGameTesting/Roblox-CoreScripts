local Package = script.Parent.Parent
local LuauPolyfill = require(Package.LuauPolyfill)
local Array = LuauPolyfill.Array
local Boolean = LuauPolyfill.Boolean
local Object = LuauPolyfill.Object

local GetArgumentsWithDirectives = {}

local types = require(script.Parent.types)

local GraphQL = require(Package.GraphQL)

local Kind = GraphQL.Kind

local valueFromASTUntyped = GraphQL.valueFromASTUntyped

local function isTypeWithFields(p): boolean
	return p.kind == Kind.OBJECT_TYPE_DEFINITION or p.kind == Kind.OBJECT_TYPE_EXTENSION
end

function GetArgumentsWithDirectives.getArgumentsWithDirectives(p)
	local arguments = {}

	local filtered = Array.filter(p.definitions, isTypeWithFields)

	for _, v in filtered do
		if v.fields == nil then
			continue
		end

		for _, field in v.fields do
			local arguments2 = if typeof(field.arguments) == "table" then field.arguments else nil

			local filtered2 = if arguments2 ~= nil
				then Array.filter(arguments2, function(argument)
					return Boolean.toJSBoolean(if typeof(argument.directives) == "table" then #argument.directives else nil)
				end)
				else nil

			if not Boolean.toJSBoolean(if typeof(filtered2) == "table" then #filtered2 else nil) then
				continue
			end

			arguments[tostring(("%s.%s"):format(tostring(v.name.value), tostring(field.name.value)))] = {}

			local argument = arguments[tostring(("%s.%s"):format(tostring(v.name.value), tostring(field.name.value)))]

			for _, v2 in filtered2 do
				local mapped = Array.map(v2.directives, function(directive)
					return {
						name = directive.name.value,
						args = Array.reduce(
							Boolean.toJSBoolean(directive.arguments) and directive.arguments or {},
							function(p, value)
								return Object.assign({}, p, {
									[value.name.value] = valueFromASTUntyped(value.value, {}),
								})
							end,
							{}
						),
					}
				end)
				argument[tostring(v2.name.value)] = mapped
			end
		end
	end
	return arguments
end

return GetArgumentsWithDirectives