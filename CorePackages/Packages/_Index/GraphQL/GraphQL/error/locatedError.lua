-- 1 of 2 functions is the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and takes its names from there; others: the main chunk

local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent

local LuauPolyfill = require(parent3.LuauPolyfill)
local Array = LuauPolyfill.Array
local Error = LuauPolyfill.Error
local instanceof = LuauPolyfill.instanceof

local inspect = require(parent2.jsutils.inspect).inspect

local ast = require(parent2.language.ast)

local GraphQLError2 = require(parent.GraphQLError)
local GraphQLError = GraphQLError2.GraphQLError

local function locatedError(rawOriginalError, nodes, path)
	local originalError
	if instanceof(rawOriginalError, Error) then
		originalError = rawOriginalError
	elseif
		typeof(rawOriginalError) == "table"
		and typeof(rawOriginalError.message) == "string"
		and rawOriginalError.stack ~= nil
	then
		originalError = Error.new(rawOriginalError.message)
	elseif typeof(rawOriginalError) == "table" and typeof(rawOriginalError.error) == "string" then
		originalError = Error.new("Unexpected error value: " .. inspect(rawOriginalError.error))
	else
		originalError = Error.new("Unexpected error value: " .. inspect(rawOriginalError))
	end

	if Array.isArray(originalError.path) then
		return originalError
	end

	local output = GraphQLError.new(
		originalError.message,
		originalError.nodes or nodes,
		originalError.source,
		originalError.positions,
		path,
		originalError
	)

	return output
end

return { locatedError = locatedError }