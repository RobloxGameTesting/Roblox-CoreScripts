local parent = script.Parent.Parent
local parent2 = parent.Parent

local LuauPolyfill = require(parent2.LuauPolyfill)

local GraphQL = require(parent2.GraphQL)

local cache = require(script.Parent.Parent.cache)

local QueryInfo = require(script.Parent.QueryInfo)

local networkStatus = require(script.Parent.networkStatus)

local ObservableQuery_types = require(script.Parent.ObservableQuery_types)

local watchQueryOptions_types = require(script.Parent.watchQueryOptions_types)

local cache2 = require(script.Parent.Parent.cache)

local typedDocumentNode = require(parent.jsutils.typedDocumentNode)

return {}