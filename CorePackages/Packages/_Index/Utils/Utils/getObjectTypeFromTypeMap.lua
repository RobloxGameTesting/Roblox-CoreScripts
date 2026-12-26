local Package = script.Parent.Parent
local LuauPolyfill = require(Package.LuauPolyfill)
local Boolean = LuauPolyfill.Boolean

local GetObjectTypeFromTypeMap = {}
local GraphQL = require(Package.GraphQL)

local isObjectType = GraphQL.isObjectType

local types = require(script.Parent.types)

function GetObjectTypeFromTypeMap.getObjectTypeFromTypeMap(object, p)
	if p then
		local result = object:get(p.name)

		if Boolean.toJSBoolean(isObjectType(result)) then
			return result
		end
	end

	return nil
end

return GetObjectTypeFromTypeMap