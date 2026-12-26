-- 3 of 3 functions are the same as in Shared 17.3.14 (Roblox/react-luau, MIT) and take their names from there

local Symbol = require(script.Parent["Symbol.roblox"])

local Type = newproxy(true)

local TypeInternal = {}

local function addType(name) -- 2 equivalent calls inferred from this helper
	TypeInternal[name] = Symbol.named("Roact" .. name)
end

addType("HostChangeEvent") -- inferred equivalent call
addType("HostEvent") -- inferred equivalent call

function TypeInternal.of(value)
	if typeof(value) ~= "table" then
		return nil
	end

	return value[Type]
end

getmetatable(Type).__index = TypeInternal

getmetatable(Type).__tostring = function(): string
	return "RoactType"
end

return Type