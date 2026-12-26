local parent = script.Parent.Parent
local LuauPolyfill = require(parent.LuauPolyfill)
local Array = LuauPolyfill.Array
local Object = LuauPolyfill.Object

local JsHelpers = {}

local function isSymbol(p): boolean -- 2 equivalent calls inferred from this helper
	return typeof(p) == "userdata" and string.sub(tostring(p), 1, 7) == "Symbol("
end
JsHelpers.isSymbol = isSymbol

function JsHelpers.getOwnPropertySymbols(instance)
	return Array.filter(Object.keys(instance), function(p)
		return isSymbol(p) -- inferred equivalent call
	end)
end

function JsHelpers.getOwnPropertyNames(instance)
	Array.filter(Object.keys(instance), function(p)
		return not isSymbol(p) -- inferred equivalent call
	end)
end

function JsHelpers.create(p)
	return if not p then {} else setmetatable({}, p)
end

return JsHelpers