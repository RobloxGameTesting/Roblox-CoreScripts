local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local InputHandlers = require(parent.InputHandlers)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)

local FFlagPromptsVideoSheetSupport = require(parent.SharedFlags).FFlagPromptsVideoSheetSupport

local Sheet = Foundation.Sheet
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local useFocusRoot = FocusNavigationUtils.useFocusRoot

local eventMap = {
	[Enum.KeyCode.ButtonB] = FocusNavigationEventNameEnum.NavigateBack,
	[Enum.KeyCode.Escape] = FocusNavigationEventNameEnum.NavigateBack,
}

local function SduiSheet(props)
	local state, setState = React.useState(false)

	local ref = React.useRef(false)
	React.useEffect(function()
		if props.isOpen ~= false then
			ref.current = false
		end
		setState(false)
	end, { props.isOpen })

	local onClose = React.useCallback(function()
		if ref.current then
			return
		end
		ref.current = true
		setState(true)
		if props.onClose then
			props.onClose()
		end
	end, { props.onClose })
	local flag = props.isOpen ~= false and not state

	local eventHandlers = React.useMemo(function()
		return {
			[FocusNavigationEventNameEnum.NavigateBack] = {
				handler = InputHandlers.onRelease(function(object)
					onClose()
					object:cancel()
				end),
			},
		}
	end, { onClose })
	local ref2 = useFocusRoot({
		surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.PopUp,
		isAutoFocusRoot = true,
		isFocusable = flag,
		eventMap = eventMap,
		eventHandlers = eventHandlers,
	})

	local onSnapPointChanged = if props.onSnapPointChanged
		then function(snapPoint: number, snapPointIndex: number)
			props.onSnapPointChanged(nil, nil, {
				snapPoint = snapPoint,
				snapPointIndex = snapPointIndex,
			})
		end
		else nil

	return React.createElement(Sheet.Root, {
		ref = ref2,
		isOpen = flag,
		preferCenterSheet = props.preferCenterSheet,
		size = props.size,
		onClose = onClose,
		centerSheetHeight = props.centerSheetHeight,
		snapPoints = props.snapPoints,
		defaultSnapPointIndex = props.defaultSnapPointIndex,
		onSnapPointChanged = onSnapPointChanged,
		testId = props.testId,
	}, {
		Header = if props.headerComponent or FFlagPromptsVideoSheetSupport and props.headerHasCloseAffordance
			then React.createElement(Sheet.Header, {
				hasCloseAffordance = props.headerHasCloseAffordance == true,
			}, { Content = props.headerComponent })
			else nil,

		FullBleed = if props.fullBleedComponent
			then React.createElement(Sheet.FullBleed, nil, { Content = props.fullBleedComponent })
			else nil,

		Content = if props.contentComponents
			then React.createElement(Sheet.Content, {
				isContentFullBleed = props.contentIsFullBleed,
				isReversed = props.contentIsReversed,
			}, props.contentComponents)
			else nil,

		Actions =
			if props.actionComponents then React.createElement(Sheet.Actions, nil, props.actionComponents) else nil,
	})
end

return React.memo(SduiSheet)