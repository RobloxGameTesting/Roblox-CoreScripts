local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local SduiCompat = require(parent.SduiCompat)

local View = Foundation.View
local Text = Foundation.Text
local AvatarGroup = Foundation.AvatarGroup
local Icon = Foundation.Icon
local useTokens = Foundation.Hooks.useTokens

local function AccessoryComponent(props)
	local layoutOrder = props.LayoutOrder

	if props.accessory.type == "AvatarGroup" then
		local accessory = props.accessory
		return React.createElement(AvatarGroup, {
			LayoutOrder = layoutOrder,
			avatars = accessory.avatars,
			type = accessory.groupType,
			max = accessory.max,
			backplateStyle = props.accessory.backplateStyle,
			size = accessory.size,
			testId = `{props.testIdPrefix}--{props.position}-avatar-group`,
		})
	elseif props.accessory.type == "Icon" then
		local accessory = props.accessory
		return React.createElement(Icon, {
			LayoutOrder = layoutOrder,
			name = accessory.name,
			variant = accessory.variant,
			size = accessory.size,
			style = accessory.style,
			testId = `{props.testIdPrefix}--{props.position}-icon`,
		})
	end

	return nil
end

local memo = React.memo(AccessoryComponent)

local function SduiTextAccessoryRow(props)
	local layoutOrder = props.layoutOrder
	local anchorPoint = props.anchorPoint
	local size = props.size
	local position = props.position

	local tokens = useTokens()

	local textStyle = props.textStyle or tokens.Color.Content.Emphasis
	local text = if props.fontStyle then nil else "text-caption-large"

	local layoutOrder2 = if props.leading then 2 else 1
	local layoutOrder3 = if props.leading then 3 else 2

	local testId = props.testId or "--sdui-text-accessory-row"

	local tag = React.useMemo(function()
		return {
			["row align-y-center auto-xy"] = true,
			["gap-small"] = not props.gap,
		}
	end, { props.gap })

	return React.createElement(View, {
		tag = tag,
		LayoutOrder = layoutOrder,
		AnchorPoint = anchorPoint,
		Size = size,
		Position = position,
		onActivated = props.onActivated,
		testId = testId,
		stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None },
	}, {
		ListLayout = if props.gap
			then React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, props.gap),
			})
			else nil,

		LeadingAccessory = if props.leading
			then React.createElement(memo, {
				accessory = props.leading,
				LayoutOrder = 1,
				testIdPrefix = testId,
				position = "leading",
			})
			else nil,

		TextElement = if props.text
			then React.createElement(Text, {
				Text = props.text,
				textStyle = textStyle,
				fontStyle = props.fontStyle,
				tag = `auto-xy {text or ""}`,
				LayoutOrder = layoutOrder2,
				testId = `{testId}--text`,
				RichText = true,
			})
			else nil,

		TrailingAccessory = if props.trailing
			then React.createElement(memo, {
				accessory = props.trailing,
				LayoutOrder = layoutOrder3,
				testIdPrefix = testId,
				position = "trailing",
			})
			else nil,
	})
end

return React.memo(SduiTextAccessoryRow)