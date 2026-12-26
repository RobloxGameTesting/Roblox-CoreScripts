local Package = script.Parent.Parent
local LuauPolyfill = require(Package.LuauPolyfill)
local Boolean = LuauPolyfill.Boolean
local ForEachDefaultValue = {}
local GraphQL = require(Package.GraphQL)
local getNamedType = GraphQL.getNamedType

local isObjectType = GraphQL.isObjectType
local isInputObjectType = GraphQL.isInputObjectType

local Interfaces = require(script.Parent.Interfaces)

local String = LuauPolyfill.String

function ForEachDefaultValue.forEachDefaultValue(object, callback)
	local typeMap = object:getTypeMap()

	for _, kind in typeMap do
		local entry = kind[1]

		local result = typeMap:get(entry)

		if not String.startsWith(getNamedType(result).name, "__") then
			if Boolean.toJSBoolean(isObjectType(result)) then
				local fields = result:getFields()

				for _, field in fields do
					local entry2 = field[1]

					local field2 = fields:get(entry2)

					for _, arg in field2.args do
						arg.defaultValue = callback(arg.type, arg.defaultValue)
					end
				end
			elseif Boolean.toJSBoolean(isInputObjectType(result)) then
				local fields = result:getFields()

				for _, field in fields do
					local entry2 = field[1]

					local field2 = fields:get(entry2)

					field2.defaultValue = callback(field2.type, field2.defaultValue)
				end
			end
		end
	end
end

return ForEachDefaultValue