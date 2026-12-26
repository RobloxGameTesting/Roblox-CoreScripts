local ViewRecyclerReact = script:FindFirstAncestor("ViewRecyclerReact")
local React = require(ViewRecyclerReact.Parent.React)
local RecyclingScopeContext = require(script.Parent.RecyclingScopeContext)

local function useRecyclingScope(scope: string)
	local recyclingScope = React.useContext(RecyclingScopeContext)
	assert(recyclingScope ~= nil, `{scope} requires a RecyclingScope`)
	local result = React.useState(function()
		return recyclingScope.getScope()
	end)
	React.useEffect(function()
		return recyclingScope.registerConsumer()
	end, { recyclingScope })
	return result
end

return useRecyclingScope