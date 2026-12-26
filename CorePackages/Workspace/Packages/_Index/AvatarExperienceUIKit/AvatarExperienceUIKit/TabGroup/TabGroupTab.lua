local AvatarExperienceUIKit = script:FindFirstAncestor("AvatarExperienceUIKit")
local parent = AvatarExperienceUIKit.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens

local getFixedTabHeight = require(AvatarExperienceUIKit.Utils.getFixedTabHeight)

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXCategoryMenuVisualFixes = AvatarExperienceFlags.FFlagAXCategoryMenuVisualFixes
local FFlagAXCategoryTabFullRowTapArea = AvatarExperienceFlags.FFlagAXCategoryTabFullRowTapArea
local FFlagLuaAppAddTestIdsForArrow = require(parent.SharedFlags).FFlagLuaAppAddTestIdsForArrow

local Text = Foundation.Text
local View = Foundation.View

local backgroundStyle = { Transparency = 1 }

local v = {
	FillDirection = Enum.FillDirection.Vertical,
	HorizontalAlignment = Enum.HorizontalAlignment.Left,
	VerticalAlignment = Enum.VerticalAlignment.Center,
	SortOrder = Enum.SortOrder.LayoutOrder,
}

local backgroundStyle2 = { Transparency = 1 }

local v2 = { offset = 0 }

local function TabGroupTabComponent(props, ref)
	local tokens = useTokens()

	local textStyle
	if props.isActive then
		textStyle = props.activeTextStyle or tokens.Color.Content.Emphasis
	else
		textStyle = props.textStyle or tokens.Color.Content.Muted
	end
	local fontStyle = props.fontStyle or tokens.Typography.TitleLarge
	local padding = props.padding or Vector2.new(tokens.Padding.Small, tokens.Padding.Medium)

	return React.createElement(View, {
		ref = ref,
		onActivated = props.onActivated,
		backgroundStyle = backgroundStyle,
		padding = if FFlagAXCategoryMenuVisualFixes then Vector2.new(padding.X, 0) else padding,
		Size = if FFlagAXCategoryMenuVisualFixes
			then UDim2.fromOffset(0, getFixedTabHeight(tokens))
			else UDim2.fromScale(0, 0),
		AutomaticSize = if FFlagAXCategoryMenuVisualFixes then Enum.AutomaticSize.X else Enum.AutomaticSize.XY,
		layout = if FFlagAXCategoryMenuVisualFixes then v else nil,
		cursor = if FFlagAXCategoryMenuVisualFixes and FFlagAXCategoryTabFullRowTapArea then v2 else nil,
		LayoutOrder = props.LayoutOrder,
		testId = if FFlagLuaAppAddTestIdsForArrow then props.testId else nil,
	}, {
		Text = React.createElement(Text, {
			Text = props.text,
			textStyle = textStyle,
			fontStyle = fontStyle,
			Size = UDim2.fromScale(0, 0),
			AutomaticSize = Enum.AutomaticSize.XY,
			backgroundStyle = backgroundStyle2,
		}),
	})
end

local forwardRef = React.forwardRef(TabGroupTabComponent)

return forwardRef