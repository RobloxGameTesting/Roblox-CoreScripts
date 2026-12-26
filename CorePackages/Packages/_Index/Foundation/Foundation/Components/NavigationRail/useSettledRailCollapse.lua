local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local useNavigationRailVariants = require(script.Parent.useNavigationRailVariants)
local useTokens = require(Foundation.Providers.Style.useTokens)

local function useSettledRailCollapse(flag: boolean)
	local tokens = useTokens()
	local widths = useNavigationRailVariants(tokens, flag).widths
	local v = if flag then widths.collapsed else widths.expanded

	local binding = React.useMemo(function()
		return React.createBinding(v)
	end, { v })
	local binding2 = React.useMemo(function()
		return React.createBinding(if flag then 1 else 0)
	end, { flag })

	return {
		collapseProgress = binding2,
		railWidth = binding,
	}
end

return useSettledRailCollapse