local parent = script.Parent.Parent
local parent2 = parent.Parent
local LuauPolyfill = require(parent2.LuauPolyfill)

local GraphQL = require(parent2.GraphQL)

local watchQueryOptions_types = require(script.Parent.watchQueryOptions_types)

local typedDocumentNode = require(parent.jsutils.typedDocumentNode)

local types = require(script.Parent.types)

return {}