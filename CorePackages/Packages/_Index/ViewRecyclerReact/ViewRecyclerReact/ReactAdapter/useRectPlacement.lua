local ViewRecyclerReact = script:FindFirstAncestor("ViewRecyclerReact")

local React = require(ViewRecyclerReact.Parent.React)
local RectPlacement = require(ViewRecyclerReact.ReactAdapter.Private.RectPlacement)
local useRecyclingScope = require(ViewRecyclerReact.ReactAdapter.Private.useRecyclingScope)

local function useRectPlacement(current)
	local recyclingScope = useRecyclingScope("useRectPlacement")
	local ref = React.useRef(current)
	ref.current = current
	local result = React.useState(function()
		local rectPlacement = RectPlacement.new(recyclingScope, function()
			return ref.current
		end)
		return {
			internal = rectPlacement,
			public = table.freeze({ sync = rectPlacement.sync }),
		}
	end)

	React.useLayoutEffect(function()
		return result.internal.releaseAll
	end, { result })

	return result.public
end

return useRectPlacement