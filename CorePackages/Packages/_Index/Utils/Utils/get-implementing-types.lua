local Package = script.Parent.Parent
local LuauPolyfill = require(Package.LuauPolyfill)
local Array = LuauPolyfill.Array
local Boolean = LuauPolyfill.Boolean

local GetImplementingTypes = {}
local GraphQL = require(Package.GraphQL)

local isObjectType = GraphQL.isObjectType

function GetImplementingTypes.getImplementingTypes(name: string, object)
	local typeMap = object:getTypeMap()
	local names = {}

	for _, list in typeMap do
		local v = table.unpack(list)

		local result = typeMap:get(v)

		if not Boolean.toJSBoolean(isObjectType(result)) then
			continue
		end

		local interfaces = result:getInterfaces()

		if Boolean.toJSBoolean(Array.find(interfaces, function(interface)
			return interface.name == name
		end)) then
			table.insert(names, result.name)
		end
	end

	return names
end

return GetImplementingTypes