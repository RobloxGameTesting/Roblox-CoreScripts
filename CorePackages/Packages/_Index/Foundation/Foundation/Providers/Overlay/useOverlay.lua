local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local OverlayContext = require(script.Parent.OverlayContext)

local function useOverlay()
	local overlay = React.useContext(OverlayContext)

	React.useLayoutEffect(function()
		overlay.requestOverlay()
	end, { overlay.requestOverlay })

	return overlay.instance
end

return useOverlay