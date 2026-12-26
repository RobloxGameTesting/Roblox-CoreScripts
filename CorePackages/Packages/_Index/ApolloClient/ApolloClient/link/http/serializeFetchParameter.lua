-- 2 of 3 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there; others: the main chunk

local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent

local LuauPolyfill = require(parent2.LuauPolyfill)
local Error = LuauPolyfill.Error
local Array = LuauPolyfill.Array

local HttpService = game:GetService("HttpService")

local SerializeFetchParameter = {}

local invariant = require(parent.jsutils.invariant)
local InvariantError = invariant.InvariantError

function SerializeFetchParameter.serializeFetchParameter(value, label: string, treatEmptyAsObject: boolean?)
	local serialized
	local ok, result = pcall(function()
		if Array.isArray(value) and #value == 0 and treatEmptyAsObject then
			serialized = "{}"
		else
			serialized = HttpService:JSONEncode(value)
		end
	end)
	if not ok then
		local parseError = InvariantError.new(
			("Network request failed. %s is not serializable: %s"):format(label, result)
		)

		parseError.parseError = Error.new(result)
		error(parseError)
	end
	return serialized
end

return SerializeFetchParameter