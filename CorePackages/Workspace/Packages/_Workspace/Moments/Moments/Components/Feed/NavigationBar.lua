local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local BuilderIcons = require(parent.BuilderIcons)

local Foundation = require(parent.Foundation)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)

local ChevronLargeUp = BuilderIcons.Icon.ChevronLargeUp
local ChevronLargeDown = BuilderIcons.Icon.ChevronLargeDown

local IconButton = Foundation.IconButton
local View = Foundation.View

local useDeviceInsets = MomentsCommon.Hooks.useDeviceInsets
local useFormFactor = MomentsCommon.Hooks.useFormFactor
local usePreferredInput = require(Moments.Hooks.usePreferredInput)
local useTokens = Foundation.Hooks.useTokens

local FFlagLuaSupportMicroGamepadPreferredInput = require(parent.SharedFlags).FFlagLuaSupportMicroGamepadPreferredInput
local FFlagLuaAppAddTestIdsForArrow = require(parent.SharedFlags).FFlagLuaAppAddTestIdsForArrow

local FormFactor = MomentsCommon.Enums.FormFactor

local function NavigationBar(props)
	local deviceInsets = useDeviceInsets()
	local formFactor = useFormFactor()
	local preferredInput = usePreferredInput()
	local tokens = useTokens()

	local FFlagMomentsAlignFeedNavArrowsWithHeader = require(Moments.Flags.FFlagMomentsAlignFeedNavArrowsWithHeader)
	local compositionLayout
	if FFlagMomentsAlignFeedNavArrowsWithHeader then
		compositionLayout = require(parent.AppComposition).useCompositionLayout()
	end

	if formFactor == FormFactor.MobileLandscape then
		return nil
	end

	local isGamepad = preferredInput == Enum.PreferredInput.Gamepad
		or FFlagLuaSupportMicroGamepadPreferredInput and preferredInput == Enum.PreferredInput.MicroGamepad
	if preferredInput ~= Enum.PreferredInput.KeyboardAndMouse and not isGamepad then
		return nil
	end

	if not props.active then
		return nil
	end

	local offset = math.max(deviceInsets.right, tokens.Padding.XLarge)
	if FFlagMomentsAlignFeedNavArrowsWithHeader then
		offset = require(script.Parent.resolveFeedRightChromeInset)(
			deviceInsets,
			if compositionLayout ~= nil then compositionLayout.margin else nil,
			tokens.Padding.XLarge
		)
	end

	return React.createElement(View, {
		padding = { right = UDim.new(0, offset) },
		tag = "size-full",
		ZIndex = props.zIndex,
	}, {
		NavControls = React.createElement(
			View,
			{
				tag = "col align-x-center align-y-center position-center-right anchor-center-right auto-xy radius-circle clip bg-over-media-0",
			},
			{
				PreviousButton = React.createElement(IconButton, {
					icon = ChevronLargeUp,
					isCircular = true,
					isDisabled = props.currentIndex == 1,
					LayoutOrder = 1,
					onActivated = props.onScrollToPrevious,
					size = Foundation.Enums.IconSize.Medium,
					testId = FFlagLuaAppAddTestIdsForArrow and "--moments-feed-nav-previous" or nil,
				}),

				NextButton = React.createElement(IconButton, {
					icon = ChevronLargeDown,
					isCircular = true,
					isDisabled = props.currentIndex == props.numItems,
					LayoutOrder = 2,
					onActivated = props.onScrollToNext,
					size = Foundation.Enums.IconSize.Medium,
					testId = FFlagLuaAppAddTestIdsForArrow and "--moments-feed-nav-next" or nil,
				}),
			}
		),
	})
end

return NavigationBar