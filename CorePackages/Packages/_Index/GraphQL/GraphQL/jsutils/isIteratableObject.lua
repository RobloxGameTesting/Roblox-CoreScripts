-- 1 of 1 functions is the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and takes its names from there

local function isIteratableObject(maybeIteratable): boolean
	if typeof(maybeIteratable) ~= "table" then
		return false
	end
	if next(maybeIteratable) == nil then
		return true
	end

	return #maybeIteratable ~= 0
end

return { isIteratableObject = isIteratableObject }