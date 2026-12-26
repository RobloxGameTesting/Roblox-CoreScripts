local Package = script.Parent.Parent
local LuauPolyfill = require(Package.LuauPolyfill)
local Array = LuauPolyfill.Array
local Boolean = LuauPolyfill.Boolean
local Object = LuauPolyfill.Object

local MergeDeep = {}

local jsHelpers = require(Package.Utils.jsHelpers)
local isSymbol = jsHelpers.isSymbol

local isObject

local function mergeDeep(list, flag: boolean?)
	local v = flag ~= nil and flag

	local item = if Boolean.toJSBoolean(list[1]) then list[1] else {}

	local result = {}

	for _, item2 in list do
		local toJSBoolean = Boolean.toJSBoolean
		local object = isObject(item)
		if not toJSBoolean(if Boolean.toJSBoolean(object) then isObject(item2) else object) then
			continue
		end

		for k in item2 do
			if isSymbol(k) then
				continue
			end

			if Boolean.toJSBoolean(isObject(item2[tostring(k)])) then
				if Array.indexOf(Object.keys(result), tostring(k)) == -1 then
					Object.assign(result, { [tostring(k)] = item2[tostring(k)] })
				else
					result[k] = mergeDeep({ result[k], item2[k] }, v)
				end
			else
				Object.assign(result, { [tostring(k)] = item2[tostring(k)] })
			end
		end
	end

	return result
end
MergeDeep.mergeDeep = mergeDeep

function isObject(list)
	return Boolean.toJSBoolean(list) and typeof(list) == "table" and not (Array.isArray(list) and #list > 0)
end

return MergeDeep