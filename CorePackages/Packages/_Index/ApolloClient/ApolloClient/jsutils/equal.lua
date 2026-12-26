-- 2 of 2 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there

local srcWorkspace = script.Parent.Parent
local Packages = srcWorkspace.Parent
local LuauPolyfill = require(Packages.LuauPolyfill)
local Array, Object = LuauPolyfill.Array, LuauPolyfill.Object

local function equal(value, value2)
	if typeof(value) ~= typeof(value2) then
		return false
	end
	if value == value2 then
		return true
	end
	if typeof(value) == "table" then
		if Array.isArray(value) and not Array.isArray(value2) then
			return false
		end
		if #value ~= #value2 or #Object.keys(value) ~= #Object.keys(value2) then
			return false
		end
		if Array.isArray(value) then
			for k, _ in ipairs(value) do
				if not equal(value[k], value2[k]) then
					return false
				end
			end
		else
			for k in pairs(value) do
				if not equal(value[tostring(k)], value2[tostring(k)]) then
					return false
				end
			end
		end
		return true
	elseif typeof(value) == "string" or typeof(value) == "number" or typeof(value) == "boolean" then
		return value == value2
	elseif typeof(value) == "function" then
		return debug.info(value, "n") == debug.info(value2, "n")
			and debug.info(value, "s") == debug.info(value2, "s")
			and debug.info(value, "l") == debug.info(value2, "l")
			and debug.info(value, "a") == debug.info(value2, "a")
	elseif typeof(value) == "thread" then
		error("unhandled equality check for type 'thread'")
	elseif typeof(value) == "userdata" then
		error("unhandled equality check for type 'userdata'")
	end
	error("unhandled equality check for type " .. typeof(value))
end

return equal