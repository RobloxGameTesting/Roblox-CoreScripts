local parent = script.Parent.Parent.Parent.Parent
local parent2 = parent.Parent

local GraphQL = require(parent2.GraphQL)

local typedDocumentNode = require(parent.jsutils.typedDocumentNode)

local DataProxy = require(script.Parent.DataProxy)

local common = require(script.Parent.common)

return {}