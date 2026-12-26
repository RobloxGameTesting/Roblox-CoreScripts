local ViewRecyclerReact = script:FindFirstAncestor("ViewRecyclerReact")
local ViewRecycler = require(ViewRecyclerReact.Parent.ViewRecycler)
local ViewRecyclerRoblox = require(ViewRecyclerReact.Parent.ViewRecyclerRoblox)

local Axis = ViewRecycler.Axis
local React = require(ViewRecyclerReact.Parent.React)
local ScrollbarOverlay = ViewRecyclerRoblox.Internal.ScrollbarOverlay

local createElement = React.createElement

local function VirtualListShell(props)
	local ref = React.useRef(nil)
	local function refreshScrollBar() -- 2 equivalent calls inferred from this helper
		local current = ref.current
		if current ~= nil then
			ref.current = nil
			current()
		end
		local internalRefCurrent = props.internalRef.current
		local current2 = props.viewportOverlayRef.current
		if internalRefCurrent ~= nil and current2 ~= nil then
			ref.current = ScrollbarOverlay.connect(internalRefCurrent, current2, props.axis)
		end
	end
	local scrollingFrameProps = {
		Size = UDim2.fromScale(1, 1),
		ScrollingDirection = if props.axis == Axis.X then Enum.ScrollingDirection.X else Enum.ScrollingDirection.Y,
		[React.Tag] = props.tag,
	}
	local scrollingFrameProps2 = {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
	}
	local set = {
		CanvasSize = true,
		CanvasPosition = true,
		ref = true,
		[React.Tag] = true,
		[React.Change.AbsoluteWindowSize] = true,
		[React.Change.CanvasPosition] = true,
	}

	if props.scrollingFrameProps ~= nil then
		for k, scrollingFrameProp in props.scrollingFrameProps do
			if scrollingFrameProps[k] ~= nil or set[k] then
				error(`VirtualList: {tostring(k)} is already used by ViewRecycler`)
			end
			if k == "AnchorPoint" or k == "LayoutOrder" or k == "Position" or k == "Rotation" then
				scrollingFrameProps2[k] = scrollingFrameProp
			else
				scrollingFrameProps[k] = scrollingFrameProp
			end
		end
	end

	if scrollingFrameProps.Visible ~= nil then
		scrollingFrameProps2.Visible = scrollingFrameProps.Visible
	end
	if scrollingFrameProps.ZIndex ~= nil then
		scrollingFrameProps2.ZIndex = scrollingFrameProps.ZIndex
	end

	scrollingFrameProps.ref = React.useCallback(function(current)
		props.internalRef.current = current
		props.onScrollingFrameChanged(current)
		refreshScrollBar() -- inferred equivalent call
	end, { props.axis, props.internalRef, props.onScrollingFrameChanged, props.viewportOverlayRef })

	local ref2 = React.useCallback(
		function(current)
			props.viewportOverlayRef.current = current
			props.onViewportOverlayChanged(current)
			refreshScrollBar() -- inferred equivalent call
		end,
		{
			props.axis,
			props.internalRef,
			props.onViewportOverlayChanged,
			props.viewportOverlayRef,
		}
	)

	return createElement("Frame", scrollingFrameProps2, {
		ScrollingFrame = createElement("ScrollingFrame", scrollingFrameProps),
		ViewRecyclerOverlay = createElement("Frame", {
			Active = false,
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			Name = "ViewRecyclerOverlay",
			Selectable = false,
			ZIndex = scrollingFrameProps.ZIndex,
			ref = ref2,
		}),
	})
end

return VirtualListShell