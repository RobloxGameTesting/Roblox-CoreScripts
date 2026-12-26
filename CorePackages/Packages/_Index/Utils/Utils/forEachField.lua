local Package = script.Parent.Parent
local LuauPolyfill = require(Package.LuauPolyfill)

local ForEachField = {}
local GraphQL = require(Package.GraphQL)
local getNamedType = GraphQL.getNamedType

local isObjectType = GraphQL.isObjectType

local Interfaces = require(script.Parent.Interfaces)

local String = LuauPolyfill.String

function ForEachField.forEachField(object, callback)
	local typeMap = object:getTypeMap()

	for _, kind in typeMap do
		local entry = kind[1]

		local result = typeMap:get(entry)

		if String.startsWith(getNamedType(result).name, "__") or not isObjectType(result) then
			continue
		end

		local fields = result:getFields()

		for _, field in fields do
			local entry2 = field[1]

			local field2 = fields:get(entry2)

			callback(field2, entry, entry2)
		end
	end
end

return ForEachField