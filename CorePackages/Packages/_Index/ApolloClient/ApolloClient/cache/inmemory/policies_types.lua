local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent

local LuauPolyfill = require(parent2.LuauPolyfill)

local GraphQL = require(parent2.GraphQL)

local types = require(script.Parent.Parent.Parent.utilities.graphql.types)

local common = require(script.Parent.Parent.core.types.common)

return {}