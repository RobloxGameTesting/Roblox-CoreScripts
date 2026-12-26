local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent

local LuauPolyfill = require(parent2.LuauPolyfill)

local GraphQL = require(parent2.GraphQL)

local types = require(parent.utilities.graphql.types)

local types2 = require(script.Parent.types)

return {}