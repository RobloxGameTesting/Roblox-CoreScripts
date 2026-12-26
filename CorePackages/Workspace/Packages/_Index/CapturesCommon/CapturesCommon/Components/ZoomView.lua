local parent = script.Parent.Parent
local parent2 = parent.Parent

local Foundation = require(parent2.Foundation)
local React = require(parent2.React)

local View = Foundation.View

local useZoomController = require(parent.Hooks.useZoomController)

local function ZoomView(props)
	local v = props.active == nil or props.active

	local zoomController, ref = useZoomController(v)

	React.useEffect(function()
		if props.onZoomStatusChanged then
			props.onZoomStatusChanged(zoomController)
		end
	end, { zoomController, props.onZoomStatusChanged })

	return React.createElement(View, {
		ref = ref,
		tag = "anchor-center-center position-center-center size-full bg-action-subtle",
		ZIndex = 1,
	}, {
		ZoomItem = React.createElement(React.Fragment, nil, props.children),
	})
end

return ZoomView