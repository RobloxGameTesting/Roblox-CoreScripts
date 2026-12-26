local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local Constants = require(ProfilePlatform.Common.Constants)
local EventNames = require(ProfilePlatform.Analytics.EventNames)
local TextKeys = require(ProfilePlatform.Common.TextKeys)
local useDynamicSizeMargin = require(ProfilePlatform.Hooks.useDynamicSizeMargin)
local useProfileAnalyticsContext = require(ProfilePlatform.Contexts.useProfileAnalyticsContext)

local Button = Foundation.Button
local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens

local function ViewMore(props)
	local profileAnalyticsContext = useProfileAnalyticsContext()
	local dynamicSizeMargin, onAbsoluteSizeChanged = useDynamicSizeMargin()
	local tokens = useTokens()
	local isDisabled, setIsDisabled = React.useState(false)
	local visible, setVisible = React.useState(false)
	local localization = useLocalization({ viewMoreLabel = TextKeys.ViewMore })

	local onActivated = React.useCallback(function()
		profileAnalyticsContext.fireAnalyticsEvent(EventNames.ViewMoreButton)
		setIsDisabled(true)
	end, { profileAnalyticsContext })

	local onAbsoluteSizeChanged2 = React.useCallback(function(guiObject)
		if guiObject.AbsoluteSize.Y > 0 then
			setVisible(true)
		end
	end, {})

	return React.createElement(View, {
		tag = "size-full-0 auto-y col",
		LayoutOrder = props.layoutOrder,
	}, {
		ViewMoreFrame = if visible
			then nil
			else React.createElement(View, {
				tag = "size-full-0 auto-y",
				LayoutOrder = 1,
				padding = {
					top = UDim.new(0, tokens.Padding.Medium),
					left = UDim.new(0, dynamicSizeMargin),
					right = UDim.new(0, dynamicSizeMargin),
				},
				onAbsoluteSizeChanged = onAbsoluteSizeChanged,
			}, {
				ViewMore = React.createElement(Button, {
					text = localization.viewMoreLabel,
					onActivated = onActivated,
					isDisabled = isDisabled,
					width = UDim.new(1, 0),
				}),
			}),
		Sections = if isDisabled
			then React.createElement(View, {
				tag = "size-full-0 auto-y",
				layout = {
					FillDirection = Enum.FillDirection.Vertical,
					Padding = UDim.new(0, Constants.PAGE_PADDING),
					SortOrder = Enum.SortOrder.LayoutOrder,
				},
				LayoutOrder = 2,
				Visible = visible,
				onAbsoluteSizeChanged = onAbsoluteSizeChanged2,
			}, props.children)
			else nil,
	})
end

return ViewMore