local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)

local View = Foundation.View

local function ScrollingFrameCover(props)
	local scrollingFrame = props.scrollingFrame
	local state, setState = React.useState(nil)
	React.useLayoutEffect(function()
		setState(scrollingFrame.Parent)
		local parentChangedConnection = scrollingFrame:GetPropertyChangedSignal("Parent"):Connect(function()
			setState(scrollingFrame.Parent)
		end)
		return function()
			parentChangedConnection:Disconnect()
		end
	end, { scrollingFrame })

	local ref = React.useRef(nil)
	local zIndex, setZIndex = React.useBinding(1)
	local position, setPosition = React.useBinding(UDim2.new())
	local size, setSize = React.useBinding(UDim2.new())
	React.useLayoutEffect(function()
		local current = ref.current
		if current == nil then
			return nil
		end
		local function synchronize()
			setZIndex(scrollingFrame.ZIndex + 1)
			local offset = scrollingFrame.AbsolutePosition - current.AbsolutePosition
			local absoluteSize = scrollingFrame.AbsoluteSize
			setPosition(UDim2.fromOffset(offset.X, offset.Y))
			setSize(UDim2.fromOffset(absoluteSize.X, absoluteSize.Y))
		end
		synchronize()
		local connections = {
			scrollingFrame:GetPropertyChangedSignal("AbsolutePosition"):Connect(synchronize),
			scrollingFrame:GetPropertyChangedSignal("AbsoluteSize"):Connect(synchronize),
			scrollingFrame:GetPropertyChangedSignal("ZIndex"):Connect(synchronize),
			current:GetPropertyChangedSignal("AbsolutePosition"):Connect(synchronize),
		}
		return function()
			for _, connection in connections do
				connection:Disconnect()
			end
		end
	end, { scrollingFrame, state })

	if state == nil then
		return nil
	end
	return ReactRoblox.createPortal({
		ScrollingFrameCover = React.createElement("Folder", nil, {
			Bounds = React.createElement("ScrollingFrame", {
				Active = false,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				CanvasSize = UDim2.new(),
				ScrollBarThickness = 0,
				ScrollingEnabled = false,
				Selectable = false,
				Size = UDim2.fromScale(1, 1),
				ZIndex = zIndex,
				ref = ref,
			}, {
				Cover = React.createElement(View, {
					Position = position,
					Size = size,
					Visible = props.Visible,
					tag = "bg-surface-100",
					testId = props.testId,
				}, props.children),
			}),
		}),
	}, state)
end

return ScrollingFrameCover