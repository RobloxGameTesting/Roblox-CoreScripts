local parent = script.Parent.Parent
local parent2 = parent.Parent

local LuauPolyfill = require(parent2.LuauPolyfill)

local GraphQL = require(parent2.GraphQL)

local core = require(script.Parent.Parent.link.core)

local cache = require(script.Parent.Parent.cache)

local utilities = require(script.Parent.Parent.utilities)

local http = require(script.Parent.Parent.link.http)

local ObservableQuery_types = require(script.Parent.ObservableQuery_types)

local types = require(parent.core.types)

local watchQueryOptions_types = require(script.Parent.watchQueryOptions_types)

local watchQueryOptions = require(script.Parent.watchQueryOptions)

return {}