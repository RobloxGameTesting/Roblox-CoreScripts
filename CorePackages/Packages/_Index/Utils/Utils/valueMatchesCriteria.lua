local Package = script.Parent.Parent
local LuauPolyfill = require(Package.LuauPolyfill)
local Array = LuauPolyfill.Array
local Boolean = LuauPolyfill.Boolean
local Object = LuauPolyfill.Object
local instanceof = LuauPolyfill.instanceof

local LuauRegExp = require(Package.LuauRegExp)

local ValueMatchesCriteria = {}

local function valueMatchesCriteria(dict, object)
	if dict == nil then
		return dict == object
	end

	if Array.isArray(dict) then
		return Array.isArray(object) and Array.every(dict, function(p, key)
			return valueMatchesCriteria(p, object[key])
		end)
	end
	if typeof(dict) == "table" then
		return typeof(object) == "table"
			and Boolean.toJSBoolean(object)
			and Array.every(Object.keys(object), function(key)
				return valueMatchesCriteria(dict[key], object[key])
			end)
	end

	if instanceof(object, LuauRegExp) then
		return object:test(dict)
	end
	return dict == object
end
ValueMatchesCriteria.valueMatchesCriteria = valueMatchesCriteria
return ValueMatchesCriteria