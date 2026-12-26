local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local GraphQL = require(parent.GraphQL)

local typedDocumentNode = require(Package.jsutils.typedDocumentNode)

local types = require(Package.react.types.types)

local useBaseQuery = require(script.Parent.utils.useBaseQuery).useBaseQuery
local core = require(Package.core)

local UseLazyQuery = {}

function UseLazyQuery.useLazyQuery(a, b)
	return useBaseQuery(a, b, true)
end

return UseLazyQuery