local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local React = require(GenericAbuseReporting.Parent.React)
local Foundation = require(parent.Foundation)
local View = Foundation.View
local ScrollView = Foundation.ScrollView
local ScrollBarVisibility = Foundation.Enums.ScrollBarVisibility
local UIBlox = require(parent.UIBlox)
local useLayerCollector = UIBlox.Core.Layout.LayerCollector.useLayerCollector

local forwardRef = React.forwardRef(function(props, ref)
	local ref2 = React.useRef(nil)
	local state, setState = React.useState(Vector2.zero)
	local state2, setState2 = React.useState(Vector2.zero)
	local state3, setState3 = React.useState(true)
	local state4, setState4 = React.useState(false)
	local layerCollector = useLayerCollector()
	local absoluteSize = layerCollector.absoluteSize

	React.useLayoutEffect(function()
		if ref2.current then
			setState(ref2.current.AbsoluteCanvasSize)
			setState2(ref2.current.AbsoluteWindowSize)
			local absoluteCanvasSizeChangedConnection = ref2.current:GetPropertyChangedSignal("AbsoluteCanvasSize")
				:Connect(function()
					setState(ref2.current.AbsoluteCanvasSize)
				end)
			local absoluteWindowSizeChangedConnection = ref2.current:GetPropertyChangedSignal("AbsoluteWindowSize")
				:Connect(function()
					setState2(ref2.current.AbsoluteWindowSize)
				end)

			return function()
				absoluteCanvasSizeChangedConnection:Disconnect()
				absoluteWindowSizeChangedConnection:Disconnect()
			end
		end
		return function() end
	end, { ref2.current, absoluteSize })

	React.useEffect(function()
		if ref2.current then
			local canvasPositionChangedConnection = ref2.current
				:GetPropertyChangedSignal("CanvasPosition")
				:Connect(function()
					local canvasPosition = ref2.current.CanvasPosition
					if state.Y == state2.Y then
						setState3(true)
						setState4(true)
					elseif canvasPosition.Y <= 0 then
						setState3(true)
					elseif canvasPosition.Y >= state.Y - state2.Y then
						setState4(true)
					else
						setState3(false)
						setState4(false)
					end
				end)

			return function()
				canvasPositionChangedConnection:Disconnect()
			end
		end
		return function() end
	end, { ref2.current, absoluteSize, state, state2 })

	return React.createElement(
		View,
		{ tag = "size-full" },
		{
			TopGradient = React.createElement(View, {
				Size = UDim2.new(1, -15, 0, props.gradientHeight),
				tag = not state3 and "bg-surface-300" or nil,
				ZIndex = 2,
			}, {
				UIGradient = React.createElement("UIGradient", {
					Rotation = 90,
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0),
						NumberSequenceKeypoint.new(1, 1),
					}),
				}),
			}),
			BottomGradient = React.createElement(View, {
				Position = UDim2.new(0, 0, 1, -props.gradientHeight),
				Size = UDim2.new(1, -15, 0, props.gradientHeight),
				tag = not state4 and "bg-surface-300" or nil,
				ZIndex = 2,
			}, {
				UIGradient = React.createElement("UIGradient", {
					Rotation = 270,
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0),
						NumberSequenceKeypoint.new(1, 1),
					}),
				}),
			}),
			ScrollView = React.createElement(ScrollView, {
				Size = props.Size or UDim2.new(1, 0, 1, 0),
				ZIndex = props.ZIndex,
				scroll = {
					AutomaticCanvasSize = Enum.AutomaticSize.Y,
					CanvasSize = UDim2.fromOffset(0, 0),
					scrollBarVisibility = ScrollBarVisibility.Always,
					ScrollingDirection = Enum.ScrollingDirection.Y,
				},
				scrollingFrameRef = ref2,
				ref = ref,
			}, props.children),
		}
	)
end)

return forwardRef