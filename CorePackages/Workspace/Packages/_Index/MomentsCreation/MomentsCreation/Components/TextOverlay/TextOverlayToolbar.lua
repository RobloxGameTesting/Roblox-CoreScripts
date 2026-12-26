local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local Foundation = require(parent.Foundation)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)

local View = Foundation.View
local useCallback = React.useCallback
local useState = React.useState
local useTokens = Foundation.Hooks.useTokens

local EventNames = MomentsCommon.Analytics.EventNames
local fireAnalyticsEvent = require(MomentsCreation.Analytics.fireAnalyticsEvent)
local makeCreationEventFields = require(MomentsCreation.Analytics.makeCreationEventFields)

local FFlagMomentsTextOverlayV2Redesign = MomentsCommon.Flags.FFlagMomentsTextOverlayV2Redesign
local TextAlignmentButton = require(MomentsCreation.Components.TextOverlay.TextAlignmentButton)
local TextColorButton = require(MomentsCreation.Components.TextOverlay.TextColorButton)
local TextColorSwatchRow = require(MomentsCreation.Components.TextOverlay.TextColorSwatchRow)
local TextFontButton = require(MomentsCreation.Components.TextOverlay.TextFontButton)
local TextFontRow = require(MomentsCreation.Components.TextOverlay.TextFontRow)

local CreationFlowTypes = require(MomentsCreation.Types.CreationFlowTypes)

local function TextOverlayToolbar(props)
	local controller = props.controller
	local tokens = useTokens()

	local state, setState = useState(nil)

	local onToggle = useCallback(function()
		local text = if state ~= "Color" then "Color" else nil
		if FFlagMomentsTextOverlayV2Redesign then
			fireAnalyticsEvent(
				EventNames.EditingFlowTextOverlayColorPickerToggled,
				makeCreationEventFields.makeTextOverlayEventFields({
					buttonToggled = text ~= nil and "open" or "close",
				})
			)
		end
		setState(text)
	end, { state })

	local onToggle2 = useCallback(function()
		local text = if state ~= "Font" then "Font" else nil
		if FFlagMomentsTextOverlayV2Redesign then
			fireAnalyticsEvent(
				EventNames.EditingFlowTextOverlayFontToolbarToggled,
				makeCreationEventFields.makeTextOverlayEventFields({
					buttonToggled = text ~= nil and "open" or "close",
				})
			)
		end
		setState(text)
	end, { state })

	if props.isKeyboardVisible or not FFlagMomentsTextOverlayV2Redesign then
		return nil
	end

	return React.createElement(View, {
		tag = "col align-x-center gap-medium position-bottom-center anchor-bottom-center size-full-0 auto-y",
		ZIndex = 10,
		onAbsoluteSizeChanged = props.onAbsoluteSizeChanged,
		padding = {
			bottom = UDim.new(0, tokens.Padding.Large),
		},
	}, {
		IconRow = React.createElement(View, {
			LayoutOrder = 1,
			tag = "row gap-xsmall auto-xy",
			padding = {
				left = UDim.new(0, tokens.Padding.Large),
				right = UDim.new(0, tokens.Padding.Large),
			},
		}, {
			FontButton = if FFlagMomentsTextOverlayV2Redesign
				then React.createElement(TextFontButton, {
					LayoutOrder = 1,
					expanded = state == "Font",
					onToggle = onToggle2,
				})
				else nil,

			ColorButton = if FFlagMomentsTextOverlayV2Redesign
				then React.createElement(TextColorButton, {
					LayoutOrder = 2,
					expanded = state == "Color",
					onToggle = onToggle,
				})
				else nil,

			AlignmentButton = if FFlagMomentsTextOverlayV2Redesign
				then React.createElement(TextAlignmentButton, {
					LayoutOrder = 3,
					controller = controller,
				})
				else nil,
		}),

		SwatchRow = if FFlagMomentsTextOverlayV2Redesign and state == "Color"
			then React.createElement(TextColorSwatchRow, {
				LayoutOrder = 2,
				controller = controller,
			})
			else nil,

		FontRow = if FFlagMomentsTextOverlayV2Redesign and state == "Font"
			then React.createElement(TextFontRow, {
				LayoutOrder = 3,
				controller = controller,
			})
			else nil,
	})
end

return TextOverlayToolbar