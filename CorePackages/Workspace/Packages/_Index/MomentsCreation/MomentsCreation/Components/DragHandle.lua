local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local View = Foundation.View

local useTokens = Foundation.Hooks.useTokens

local function DragHandle(props)
	local tokens = useTokens()

	return React.createElement(View, {
		AnchorPoint = props.anchorPoint,
		tag = "size-300-1000 radius-medium bg-system-contrast",
		Position = props.position,
		stroke = {
			Color = tokens.Color.System.Contrast.Color3,
			Transparency = tokens.Color.System.Contrast.Transparency,
			Thickness = tokens.Stroke.Thicker,
		},
	}, {
		Line = React.createElement(View, {
			tag = "position-center-center anchor-center-center size-100-400 radius-circle bg-surface-300",
			ZIndex = 2,
		}),

		Box = React.createElement(View, {
			Position = if props.isFlipped
				then UDim2.new(0, tokens.Size.Size_50, 0.5, 0)
				else UDim2.new(1, -tokens.Size.Size_50, 0.5, 0),
			tag = "anchor-center-center size-100-1000 bg-system-contrast",
			stroke = {
				Color = tokens.Color.System.Contrast.Color3,
				Transparency = tokens.Color.System.Contrast.Transparency,
				Thickness = tokens.Stroke.Thicker,
			},
		}),

		DragDetector = React.createElement("UIDragDetector", {
			DragStyle = Enum.UIDragDetectorDragStyle.TranslateLine,
			ref = props.dragDetectorRef,
			ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomScale,
		}),
	})
end

return DragHandle