-- 2 of 2 functions are the same as in Symbol 1.0.0 (Roblox/luau-polyfill, MIT) and take their names from there

local Symbol = require(script.Parent.Symbol)

local GlobalRegistry = {}

local Global = {}

function Global.getOrInit(name: string)
	if GlobalRegistry[name] == nil then
		GlobalRegistry[name] = Symbol.new(name)
	end

	return GlobalRegistry[name]
end

function Global.__clear()
	GlobalRegistry = {}
end

return Global