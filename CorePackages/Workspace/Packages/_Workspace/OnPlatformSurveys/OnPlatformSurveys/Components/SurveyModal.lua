local OnPlatformSurveys = script:FindFirstAncestor("OnPlatformSurveys")
local parent = OnPlatformSurveys.Parent

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local Foundation = require(parent.Foundation)
local React = require(parent.React)

local DialogSize = Foundation.Enums.DialogSize
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local Sheet = Foundation.Sheet
local Text = Foundation.Text
local View = Foundation.View
local useScaledValue = Foundation.Hooks.useScaledValue

local useSurveyFocusRefs = require(OnPlatformSurveys.Hooks.useSurveyFocusRefs)

local function SurveyModal(props)
	local isOpen = props.isOpen ~= false
	local onClose = props.onClose

	local state, setState = React.useState(0)
	local state2, setState2 = React.useState(0)
	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		setState(guiObject.AbsoluteSize.Y)
	end, {})
	local onAbsoluteSizeChanged2 = React.useCallback(function(guiObject)
		setState2(guiObject.AbsoluteSize.Y)
	end, {})

	local scaledValue = useScaledValue(116)
	local state3 = if props.children then state else 0
	local centerSheetHeight = state3 + scaledValue + (if props.footer then state2 else 0)
	local snapPoints = React.useMemo(function()
		return { centerSheetHeight }
	end, { centerSheetHeight })

	local ref = useSurveyFocusRefs(FocusNavigableSurfaceIdentifierEnum.CentralOverlay, onClose)

	return React.createElement(Sheet.Root, {
		isOpen = isOpen,
		onClose = onClose,
		preferCenterSheet = true,
		size = DialogSize.Large,
		centerSheetHeight = centerSheetHeight,
		snapPoints = snapPoints,
		ref = ref,
	}, {
		Header = React.createElement(
			Sheet.Header,
			{ hasCloseAffordance = true },
			{
				Title = props.title and React.createElement(Text, {
					Text = props.title,
					tag = "fill auto-y text-heading-small text-wrap text-align-x-left content-emphasis",
				}) or nil,
			}
		),
		Content = React.createElement(Sheet.Content, {}, {
			Body = React.createElement(View, {
				tag = "col size-full-0 auto-y padding-bottom-small",
				onAbsoluteSizeChanged = onAbsoluteSizeChanged,
			}, props.children),
		}),
		Actions = props.footer and React.createElement(Sheet.Actions, {}, {
			Footer = React.createElement(View, {
				tag = "row size-full-0 auto-y",
				onAbsoluteSizeChanged = onAbsoluteSizeChanged2,
			}, props.footer),
		}) or nil,
	})
end

return React.memo(SurveyModal)