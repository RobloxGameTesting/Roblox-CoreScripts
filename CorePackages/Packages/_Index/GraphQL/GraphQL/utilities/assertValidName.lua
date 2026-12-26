-- 2 of 3 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent
local devAssert = require(Package.jsutils.devAssert).devAssert
local ErrorGraphQLError = require(Package.error.GraphQLError)
local GraphQLError = ErrorGraphQLError.GraphQLError

local isValidNameError

local function assertValidName(name: string): string
	local error_ = isValidNameError(name)
	if error_ then
		error(error_)
	end
	return name
end

function isValidNameError(name: string)
	devAssert(type(name) == "string", "Expected name to be a string.")
	if string.len(name) > 1 and name:sub(1, 1) == "_" and name:sub(2, 2) == "_" then
		return GraphQLError.new(
			'Name "' .. name .. '" must not begin with "__", which is reserved by GraphQL introspection.'
		)
	end

	local start, end_ = string.find(name, "[_%a][_%a%d]*")
	if start ~= 1 or string.len(name) ~= end_ then
		return GraphQLError.new('Names must match [_%a][_%a%d]* but "' .. name .. '" does not.')
	end

	return nil
end

return {
	assertValidName = assertValidName,
	isValidNameError = isValidNameError,
}