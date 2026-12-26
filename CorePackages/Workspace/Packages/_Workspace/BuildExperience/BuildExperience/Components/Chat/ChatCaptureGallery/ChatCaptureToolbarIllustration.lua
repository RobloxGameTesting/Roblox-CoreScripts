local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local Icon = Foundation.Icon
local View = Foundation.View

local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize

local useTokens = Foundation.Hooks.useTokens

local list = {
	{ key = "Chat", icon = IconName.Nebula },
	{ key = "Select", icon = IconName.CursorStars },
	{ key = "Capture", icon = IconName.FrameCameraCenter, isHighlighted = true },
	{ key = "Publish", icon = IconName.ArrowUpRightFromSquare },
}

local vectors = {
	bottomBar = Vector2.new(124, 220),
	sideRail = Vector2.new(220, 124),
	floating = Vector2.new(240, 170),
}

local function renderButtons()
	local children = {}
	for layoutOrder, item in list do
		children[item.key] = React.createElement(View, {
			LayoutOrder = layoutOrder,
			tag = {
				["row align-x-center align-y-center size-600-600 radius-small"] = true,
				["bg-action-emphasis"] = item.isHighlighted == true,
			},
			testId = `ChatCaptureToolbarIllustration.{item.key}`,
		}, {
			Icon = React.createElement(Icon, {
				name = item.icon,
				size = IconSize.XSmall,
				tag = {
					["auto-xy"] = true,
					["content-action-emphasis"] = item.isHighlighted == true,
					["content-default"] = item.isHighlighted ~= true,
				},
			}),
		})
	end
	return children
end

local function renderEdgeBar(layout: string)
	local isBottomBar = layout == "bottomBar"
	return React.createElement(
		View,
		{
			tag = {
				["position-bottom-center anchor-bottom-center size-full-0 auto-y"] = isBottomBar,
				["position-center-right anchor-center-right size-0-full auto-x"] = not isBottomBar,
			},
			testId = isBottomBar and "ChatCaptureToolbarIllustration.BottomBar"
				or "ChatCaptureToolbarIllustration.SideRail",
		},
		{
			RoundedBackground = React.createElement(View, { tag = "size-full radius-large bg-surface-100" }),
			SquareBackground = React.createElement(View, {
				Size = if isBottomBar then UDim2.fromScale(1, 0.5) else UDim2.fromScale(0.5, 1),
				tag = "position-top-left anchor-top-left bg-surface-100",
			}),
			Buttons = React.createElement(View, {
				ZIndex = 2,
				tag = {
					["align-x-center align-y-center gap-xxsmall padding-xsmall"] = true,
					["row size-full-0 auto-y"] = isBottomBar,
					["col size-0-full auto-x"] = not isBottomBar,
				},
			}, renderButtons()),
		}
	)
end

local function renderToolbar(layout: string) -- 1 equivalent call inferred from this helper
	if layout ~= "floating" then
		return renderEdgeBar(layout)
	end
	return React.createElement(
		View,
		{
			tag = "col align-x-center gap-xxsmall position-center-right anchor-center-right auto-xy padding-xxsmall radius-small bg-surface-100",
			testId = "ChatCaptureToolbarIllustration.Floating",
		},
		renderButtons()
	)
end

local function ChatCaptureToolbarIllustration(props)
	local tokens = useTokens()
	local vector = vectors[props.layout] * tokens.Config.UI.Scale

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "row align-x-center size-full-0 auto-y",
		testId = "ChatCaptureToolbarIllustration",
	}, {
		Device = React.createElement(View, {
			Size = UDim2.fromOffset(vector.X, vector.Y),
			tag = "stroke-thick stroke-emphasis radius-large clip bg-shift-200",
			testId = "ChatCaptureToolbarIllustration.Device",
		}, {
			ToolbarArea = React.createElement(View, {
				tag = {
					["size-full"] = true,
					["padding-small"] = props.layout == "floating",
				},
			}, { Toolbar = renderToolbar(props.layout) }), -- inferred equivalent call
		}),
	})
end

return ChatCaptureToolbarIllustration