-- 2 of 2 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there

local Number = require(script.Parent.Parent.Parent.LuauPolyfill).Number
local NULL = require(script.Parent.null)

local function deepContains(dict, value2)
	if typeof(dict) ~= typeof(value2) then
		local message = ("{1}: value of type '%s'\n{2}: value of type '%s'"):format(
			typeof(dict),
			typeof(value2)
		)
		return false, message
	end

	if Number.isNaN(dict) and Number.isNaN(value2) then
		return true
	end

	if dict == value2 then
		return true
	end

	if dict == NULL or value2 == NULL or typeof(dict) ~= "table" then
		return false, string.format("{1} (%s) ~= {2} (%s)", tostring(dict), tostring(value2))
	end

	for key, value in pairs(value2) do
		local success, innerMessage = deepContains(dict[key], value)
		if not success then
			local message = innerMessage:gsub("{1}", ("{1}[%s]"):format(tostring(key)))
				:gsub("{2}", ("{2}[%s]"):format(tostring(key)))

			return false, message
		end
	end
	return true
end

return deepContains