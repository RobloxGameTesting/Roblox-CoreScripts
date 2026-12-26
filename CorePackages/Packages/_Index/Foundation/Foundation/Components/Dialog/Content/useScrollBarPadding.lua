local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local isScrollingFrameOverflowingY = require(Foundation.Utility.isScrollingFrameOverflowingY)
local useTokens = require(Foundation.Providers.Style.useTokens)

local function useScrollBarPadding()
	local state, setState = React.useState(false)
	local tokens = useTokens()
	local state2, setState2 = React.useBinding(0)

	local callback = React.useCallback(function(p)
		local scrollingFrameOverflowingY = isScrollingFrameOverflowingY(p, 1)
		setState(scrollingFrameOverflowingY)
		setState2(if scrollingFrameOverflowingY then tokens.Size.Size_150 else 0)
	end, { tokens.Size.Size_150 })

	return state, state2, callback
end

return useScrollBarPadding