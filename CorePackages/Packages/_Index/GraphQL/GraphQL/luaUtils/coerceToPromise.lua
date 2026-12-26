-- 2 of 2 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there

local srcWorkspace = script.Parent.Parent
local rootWorkspace = srcWorkspace.Parent
local LuauPolyfill = require(rootWorkspace.LuauPolyfill)

local Promise = require(rootWorkspace.Promise)
local PromiseOrValue = require(srcWorkspace.jsutils.PromiseOrValue)

local function coerceToPromise(value)
	if Promise.is(value) then
		return value
	end
	return (Promise.resolve(value))
end

return { coerceToPromise = coerceToPromise }