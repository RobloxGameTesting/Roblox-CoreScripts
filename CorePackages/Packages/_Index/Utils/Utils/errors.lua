local Package = script.Parent.Parent
local LuauPolyfill = require(Package.LuauPolyfill)

local Errors = {}
local GraphQL = require(Package.GraphQL)

local GraphQLError = GraphQL.GraphQLError

local versionInfo = GraphQL.versionInfo

local types = require(script.Parent.types)

local function createGraphQLError(message: string, data)
	if versionInfo.major >= 17 then
		return GraphQLError.new(message, data)
	end
	return GraphQLError.new(
		message,
		if typeof(data) == "table" then data.nodes else nil,
		if typeof(data) == "table" then data.source else nil,
		if typeof(data) == "table" then data.positions else nil,
		if typeof(data) == "table" then data.path else nil,
		if typeof(data) == "table" then data.originalError else nil,
		if typeof(data) == "table" then data.extensions else nil
	)
end
Errors.createGraphQLError = createGraphQLError
function Errors.relocatedError(originalError, path)
	return createGraphQLError(originalError.message, {
		nodes = originalError.nodes,
		source = originalError.source,
		positions = originalError.positions,
		path = if path == nil then originalError.path else path,

		originalError = originalError,
		extensions = originalError.extensions,
	})
end

return Errors