local UseQuery = {}
local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local GraphQL = require(parent.GraphQL)

local typedDocumentNode = require(Package.jsutils.typedDocumentNode)

local types = require(script.Parent.Parent.types.types)

local useBaseQuery = require(script.Parent.utils.useBaseQuery).useBaseQuery

local core = require(Package.core)

function UseQuery.useQuery(a, b)
	return useBaseQuery(a, b, false)
end

return UseQuery