local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local BuilderIcons = require(parent.BuilderIcons)
local React = require(parent.React)
local ReactIs = require(parent.ReactIs)

local Icon = BuilderIcons.Icon

local ColorNamespace = require(Foundation.Enums.ColorNamespace)
local ComponentsIcon = require(Foundation.Components.Icon)
local IconSize = require(Foundation.Enums.IconSize)
local Text = require(Foundation.Components.Text)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local AvatarGroupType = require(Foundation.Enums.AvatarGroupType)

local UserPresence = require(Foundation.Enums.UserPresence)

local usePresentationContext = require(Foundation.Providers.Style.PresentationContext).usePresentationContext
local getBindableValue = require(Foundation.Utility.getBindableValue)
local useCumulativeBackground = require(Foundation.Utility.useCumulativeBackground)

local v = {
	type = AvatarGroupType.Spread,
	isEllipsedOverflow = false,
	max = math.huge,
	testId = "--foundation-avatar-group",
}

local function AvatarOverflow(props)
	local tokens = useTokens()
	local presentationContext = usePresentationContext()
	local backgroundStyle = useCumulativeBackground(props.backplateStyle, props.backgroundStyle)
	local text = props.isEllipsed and "text-caption-small" or "text-caption-medium"
	local emphasis = tokens[presentationContext.colorNamespace or ColorNamespace.Color].Content.Emphasis
	return React.createElement(
		View,
		withCommonProps(props, {
			Size = props.Size,
			backgroundStyle = backgroundStyle,
			tag = "row align-x-center align-y-center radius-circle",
		}),
		if props.isEllipsed then React.createElement(ComponentsIcon, {
			name = Icon.ThreeDotsHorizontal,
			size = IconSize.XSmall,
			style = emphasis,
			testId = `{props.testId}--ellipses`,
		}) else React.createElement(Text, {
			Text = `+{props.count}`,
			tag = `auto-xy text-align-x-center {text}`,
			textStyle = emphasis,
			testId = `{props.testId}--text`,
		})
	)
end

local function InternalAvatarGroup(p, ref)
	local result = withDefaults(p, v)
	local tokens = useTokens()
	local presentationContext = usePresentationContext()

	local shift_300 = tokens[presentationContext.colorNamespace or ColorNamespace.Color].Shift.Shift_300
	local backplateStyle = result.backplateStyle or tokens.Color.Surface.Surface_0

	local resolvedSize = result.resolvedSize
	local sum = resolvedSize + result.gap

	local children = {}
	for layoutOrder, avatar in result.avatars do
		local v2
		if ReactIs.isBinding(avatar) or typeof(avatar) == "number" then
			v2 = avatar
		elseif typeof(avatar) == "table" then
			v2 = avatar.userId
		else
			v2 = avatar
		end

		local bindableValue = tostring(getBindableValue(v2))

		local udim = UDim2.fromOffset(sum * (layoutOrder - 1), 0)
		local zIndex = #result.avatars - (layoutOrder - 1)

		if layoutOrder > result.max then
			children[layoutOrder] = React.createElement(AvatarOverflow, {
				key = "overflow",
				count = #result.avatars - result.max,
				isEllipsed = result.isEllipsedOverflow,
				Size = UDim2.fromOffset(resolvedSize, resolvedSize),
				LayoutOrder = layoutOrder,
				Position = udim,
				ZIndex = zIndex,
				backgroundStyle = shift_300,
				backplateStyle = backplateStyle,
				testId = `{result.testId}--avatar-overflow`,
			})

			break
		end

		children[layoutOrder] = result.renderAvatar(avatar, {
			key = bindableValue,
			LayoutOrder = layoutOrder,
			Position = udim,
			ZIndex = zIndex,
			testId = `{result.testId}--avatar-{bindableValue}`,
			backgroundStyle = shift_300,
			backplateStyle = backplateStyle,
		})
	end

	return React.createElement(
		View,
		withCommonProps(result, {
			ref = ref,
			tag = "auto-xy",
		}),
		children
	)
end

return React.memo(React.forwardRef(InternalAvatarGroup))