local parent = script.Parent.Parent
local parent2 = parent.Parent

local LuauPolyfill = require(parent2.LuauPolyfill)

local GraphQL = require(parent2.GraphQL)

local networkStatus = require(script.Parent.networkStatus)

local utilities = require(script.Parent.Parent.utilities)

local errors = require(script.Parent.Parent.errors)

local watchQueryOptions_types = require(script.Parent.watchQueryOptions_types)

return {}