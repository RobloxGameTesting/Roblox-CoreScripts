local ViewRecyclerReact = script:FindFirstAncestor("ViewRecyclerReact")

local CompositionPlacement = require(ViewRecyclerReact.ReactAdapter.Private.CompositionPlacement)
local ViewRecycler = require(ViewRecyclerReact.Parent.ViewRecycler)
local React = require(ViewRecyclerReact.Parent.React)
local RecyclingRoot = require(script.Parent.RecyclingRoot)

local function useCompositionPlacement(p, maxPoolSize: number?, diagnostics)
	local result = React.useState(function()
		local scope = p.getScope({
			maxPoolSize = maxPoolSize,
			diagnostics = diagnostics,
		})
		return CompositionPlacement.new(scope)
	end)

	React.useLayoutEffect(function()
		return function()
			result.destroy()
		end
	end, { result })

	return result
end

return useCompositionPlacement