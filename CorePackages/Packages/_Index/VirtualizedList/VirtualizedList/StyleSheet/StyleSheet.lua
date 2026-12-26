-- 4 of 4 functions are the same as in VirtualizedList 1.6.3 (jsdotlua/virtualized-list-lua, MIT) and take their names from there

local Packages = script.Parent.Parent.Parent
local LuauPolyfill = require(Packages.LuauPolyfill)
local Array = LuauPolyfill.Array
local Object = LuauPolyfill.Object

local exports = {}
function exports.compose(style1, style2)
	if style1 ~= nil and style2 ~= nil then
		return { style1, style2 }
	end
	return if style1 ~= nil then style1 else style2
end

function exports.create(obj)
	if _G.__DEV__ then
		Array.forEach(Object.keys(obj), function(key)
			if obj[key] then
				Object.freeze(obj[key])
			end
		end)
	end
	return obj
end

return exports