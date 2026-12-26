-- 2 of 2 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there

local exports = {}

local srcWorkspace = script.Parent.Parent.Parent
local rootWorkspace = srcWorkspace.Parent

local LuauPolyfill = require(rootWorkspace.LuauPolyfill)

local Observable = require(script.Parent.Observable).Observable

function exports.fixObservableSubclass(subclass)
	local function set(key) -- 1 equivalent call inferred from this helper
		subclass[key] = Observable
	end

	set("@@species") -- inferred equivalent call

	return subclass
end

return exports