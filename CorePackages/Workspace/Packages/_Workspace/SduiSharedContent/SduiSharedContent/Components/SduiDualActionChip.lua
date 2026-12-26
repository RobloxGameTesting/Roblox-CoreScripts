local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Cryo = require(parent.Cryo)
local SduiCompat = require(parent.SduiCompat)

local View = Foundation.View
local Text = Foundation.Text
local Icon = Foundation.Icon
local useTokens = Foundation.Hooks.useTokens
local useCursor = Foundation.Hooks.useCursor
local withCommonProps = Foundation.Utility.withCommonProps

local IconSize = Foundation.Enums.IconSize
local StateLayerMode = Foundation.Enums.StateLayerMode
local CursorType = Foundation.Enums.CursorType

local function SduiDualActionChip(props)
	local layoutOrder = props.layoutOrder
	local anchorPoint = props.anchorPoint
	local position = props.position

	local selectionImageObject = useCursor(CursorType.SmallPill)
	local tokens = useTokens()

	if not props.leadingIconName and not props.trailingIconName then
		return React.createElement(React.Fragment, {}, {})
	end

	local leadingOnActivated = props.leadingOnActivated or function() end
	local trailingOnActivated = props.trailingOnActivated or function() end

	local result = withCommonProps(props, {
		selection = {
			Selectable = true,
			SelectionImageObject = selectionImageObject,
		},
		stateLayer = { mode = StateLayerMode.Inverse },
		backgroundStyle = tokens.Color.ActionStandard.Background,
		tag = "row size-0-800 auto-x radius-circle align-y-center",
	})

	return React.createElement(
		View,
		Cryo.Dictionary.join(result, {
			LayoutOrder = layoutOrder,
			AnchorPoint = anchorPoint,
			Position = position,
			[React.Tag] = if props.testId then `data-testid={props.testId}` else nil,
		}),
		{
			LeftActionButton = if props.leadingIconName
				then React.createElement(View, {
					LayoutOrder = 1,
					BackgroundTransparency = 1,
					AutomaticSize = Enum.AutomaticSize.XY,
					onActivated = leadingOnActivated,
				}, {
					UICorner = React.createElement("UICorner", {
						CornerRadius = UDim.new(0, tokens.Radius.Large),
					}),
					Content = React.createElement(View, {
						tag = "row fill auto-xy size-full-800 align-y-center padding-left-medium padding-right-small gap-small",
						[React.Tag] = if props.testId then `data-testid={props.testId}-leading` else nil,
					}, {
						Icon = React.createElement(Icon, {
							LayoutOrder = 1,
							name = props.leadingIconName,
							variant = props.leadingIconVariant,
							size = IconSize.Small,
						}),
						Text = if props.text and props.text ~= ""
							then React.createElement(Text, {
								LayoutOrder = 2,
								Text = props.text,
								textStyle = tokens.Color.ActionStandard.Foreground,
								tag = "auto-x size-0-full shrink text-label-medium text-truncate-end",
							})
							else nil,
					}),
				})
				else nil,

			Divider = if props.leadingIconName and props.trailingIconName
				then React.createElement(View, {
					LayoutOrder = 2,
					Size = UDim2.new(0, 1, 0, 16),
					tag = "bg-shift-200",
				})
				else nil,

			RightActionButton = if props.trailingIconName
				then React.createElement(View, {
					LayoutOrder = 4,
					BackgroundTransparency = 1,
					AutomaticSize = Enum.AutomaticSize.XY,
					onActivated = trailingOnActivated,
				}, {
					UICorner = React.createElement("UICorner", {
						CornerRadius = UDim.new(0, tokens.Radius.Circle),
					}),
					Content = React.createElement(View, {
						tag = "row fill auto-xy align-y-center align-x-center size-full-800 padding-right-medium padding-left-small",
						[React.Tag] = if props.testId then `data-testid={props.testId}-trailing` else nil,
					}, {
						Icon = React.createElement(Icon, {
							LayoutOrder = 1,
							name = props.trailingIconName,
							variant = props.trailingIconVariant,
							size = IconSize.Small,
						}),
					}),
				})
				else nil,
		}
	)
end

return React.memo(SduiDualActionChip)