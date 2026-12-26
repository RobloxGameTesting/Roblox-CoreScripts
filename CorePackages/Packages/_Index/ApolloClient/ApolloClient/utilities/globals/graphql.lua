local Graphql = {}

local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent

local isType = require(parent2.GraphQL).isType

function Graphql.removeTemporaryGlobals()
	isType(nil)

	local function remove() end
	return remove()
end

return Graphql