-- 2 of 2 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there

local Number = require(script.Parent.Parent.Parent.LuauPolyfill).Number
local NULL = require(script.Parent.null)

local function deepEqual(items, value2)
	if typeof(items) ~= typeof(value2) then
		local message = ("{1}: value of type '%s'\n{2}: value of type '%s'"):format(
			typeof(items),
			typeof(value2)
		)
		return false, message
	end

	if Number.isNaN(items) and Number.isNaN(value2) then
		return true
	end

	if items == value2 then
		return true
	end

	if items == NULL or value2 == NULL or typeof(items) ~= "table" then
		return false, string.format("{1} (%s) ~= {2} (%s)", tostring(items), tostring(value2))
	end

	local visitedKeys = {}

	for key, value in pairs(items) do
		visitedKeys[key] = true

		local success, innerMessage = deepEqual(value, value2[key])
		if not success then
			local message = innerMessage:gsub("{1}", ("{1}[%s]"):format(tostring(key)))
				:gsub("{2}", ("{2}[%s]"):format(tostring(key)))

			return false, message
		end
	end

	for key, value in pairs(value2) do
		if not visitedKeys[key] then
			local success, innerMessage = deepEqual(items[key], value)

			if not success then
				local message = innerMessage:gsub("{1}", ("{1}[%s]"):format(tostring(key)))
					:gsub("{2}", ("{2}[%s]"):format(tostring(key)))

				return false, message
			end
		end
	end

	return true
end

return deepEqual