-- 2 of 2 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there

local Number = require(script.Parent.Parent.Parent.LuauPolyfill).Number

local function toBeNaN(value)
	local success = Number.isNaN(value)
	if success then
		return { pass = success }
	end
	return {
		pass = false,
		message = ('expected: NaN (number), got: "%s" (%s) instead'):format(tostring(value), typeof(value)),
	}
end

return toBeNaN