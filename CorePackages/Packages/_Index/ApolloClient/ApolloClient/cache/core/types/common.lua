-- 2 of 2 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there

local exports = {}

local srcWorkspace = script.Parent.Parent.Parent.Parent
local rootWorkspace = srcWorkspace.Parent

local LuauPolyfill = require(rootWorkspace.LuauPolyfill)
local Error = LuauPolyfill.Error

local GraphQL = require(rootWorkspace.GraphQL)

local types = require(srcWorkspace.utilities.graphql.types)

local MissingFieldError = setmetatable({}, { __index = Error })
MissingFieldError.__index = MissingFieldError

function MissingFieldError.new(message: string, path, query, variables)
	local self = Error.new(message)
	self.message = message
	self.path = path
	self.query = query
	self.variables = variables

	return setmetatable(self, MissingFieldError)
end
exports.MissingFieldError = MissingFieldError

return exports