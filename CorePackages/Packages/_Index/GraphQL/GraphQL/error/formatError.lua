-- 2 of 2 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there

local src = script.Parent.Parent
local rootWorkspace = src.Parent
local LuauPolyfill = require(rootWorkspace.LuauPolyfill)

local devAssert = require(src.jsutils.devAssert).devAssert
local location = require(src.language.location)

local GraphQLError = require(script.Parent.GraphQLError)

local exports = {}

function exports.formatError(error_)
	devAssert(error_, "Received nil error.")

	local message
	if error_.message and string.len(error_.message) > 0 then
		message = error_.message
	else
		message = "An unknown error occurred."
	end

	local locations = error_.locations
	local path = error_.path
	local extensions = error_.extensions

	return extensions and {
		message = message,
		locations = locations,
		path = path,
		extensions = extensions,
	} or {
		message = message,
		locations = locations,
		path = path,
	}
end

return exports