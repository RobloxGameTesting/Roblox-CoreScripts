-- 2 of 2 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there

local deepEqual = require(script.Parent.Parent.luaUtils.deepEqual)

local function toEqual(a, b)
	local success, innerMessageTemplate = deepEqual(a, b)

	local message
	if not success then
		message = innerMessageTemplate:gsub("{1}", "received"):gsub("{2}", "expected")
	else
		message = ("expected: not %s\nreceived:     %s"):format(tostring(b), tostring(a))
	end

	return {
		pass = success,
		message = message,
	}
end

return toEqual