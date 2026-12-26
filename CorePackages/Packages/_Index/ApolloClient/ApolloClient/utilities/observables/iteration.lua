-- 3 of 3 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there

local srcWorkspace = script.Parent.Parent.Parent
local rootWorkspace = srcWorkspace.Parent

local LuauPolyfill = require(rootWorkspace.LuauPolyfill)
local Array = LuauPolyfill.Array

local exports = {}

local ObservableModule = require(script.Parent.Observable)

function exports.iterateObserversSafely(observers, method: string, argument)
	local observersWithMethod = {}

	observers:forEach(function(obs)
		if obs[method] ~= nil then
			table.insert(observersWithMethod, obs)
		end
	end)

	Array.forEach(observersWithMethod, function(byMethod)
		byMethod[method](byMethod, argument)
	end)
end

return exports