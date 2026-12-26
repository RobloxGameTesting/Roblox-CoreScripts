-- 3 of 4 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there; others: the main chunk

local MaybeDeepFreeze = {}

local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent

local LuauPolyfill = require(parent2.LuauPolyfill)
local Object = LuauPolyfill.Object
local Set = LuauPolyfill.Set
local Array = LuauPolyfill.Array

require(script.Parent.Parent.globals)

local isNonNullObject = require(script.Parent.objects).isNonNullObject

local function deepFreeze(value)
	local workSet = Set.new({ value })

	for _, obj in workSet do
		if isNonNullObject(obj) then
			if not table.isfrozen(obj) then
				Object.freeze(obj)
			end
			Array.forEach(Object.keys(obj), function(name)
				if isNonNullObject(obj[name]) then
					workSet:add(obj[name])
				end
			end)
		end
	end

	return value
end

function MaybeDeepFreeze.maybeDeepFreeze(obj)
	if _G.__DEV__ then
		deepFreeze(obj)
	end
	return obj
end

return MaybeDeepFreeze