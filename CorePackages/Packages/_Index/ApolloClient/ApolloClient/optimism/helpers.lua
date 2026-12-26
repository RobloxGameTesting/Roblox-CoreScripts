-- 3 of 3 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there

local srcWorkspace = script.Parent.Parent
local rootWorkspace = srcWorkspace.Parent

local LuauPolyfill = require(rootWorkspace.LuauPolyfill)

local helpersTypesModule = require(script.Parent.helpers_types)

local exports = {}
exports.hasOwnProperty = require(srcWorkspace.luaUtils.hasOwnProperty)

function exports.toArray(collection)
	if collection._array then
		return table.clone(collection._array)
	end

	local array = {}
	collection:forEach(function(p)
		table.insert(array, p)
	end)
	return array
end

function exports.maybeUnsubscribe(entryOrDep)
	local unsubscribe = entryOrDep.unsubscribe

	if type(unsubscribe) == "function" then
		entryOrDep.unsubscribe = nil
		unsubscribe()
	end
end

return exports