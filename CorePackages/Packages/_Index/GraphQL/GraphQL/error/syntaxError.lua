-- 2 of 2 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there

local error_ = script.Parent
local GraphQLError = require(error_.GraphQLError).GraphQLError

local function syntaxError(source, position: number, description: string)
	return GraphQLError.new("Syntax Error: " .. description, nil, source, { position })
end

return { syntaxError = syntaxError }