local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local BuilderIcons = require(parent.BuilderIcons)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local Foundation = require(parent.Foundation)
local InputHandlers = require(parent.InputHandlers)
local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)

local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local useFocusRoot = FocusNavigationUtils.useFocusRoot
local InputSize = Foundation.Enums.InputSize
local PopoverAlign = Foundation.Enums.PopoverAlign
local PopoverSide = Foundation.Enums.PopoverSide
local ThreeDotsHorizontal = BuilderIcons.Icon.ThreeDotsHorizontal

local eventMap = {
	[Enum.KeyCode.ButtonB] = FocusNavigationEventNameEnum.NavigateBack,
	[Enum.KeyCode.Escape] = FocusNavigationEventNameEnum.NavigateBack,
}

local function CommentActionsMenu(props)
	local onClose = props.onClose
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

	local ref = useFocusRoot({
		surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.ContextualMenu,
		isFocusable = props.isOpen,
		isAutoFocusRoot = true,
		eventMap = eventMap,
		eventHandlers = eventHandlers,
	})

	return React.createElement(
		Foundation.Menu,
		{
			isOpen = props.isOpen,
			items = props.items,

			side = if props.anchorRef ~= nil then PopoverSide.Top else PopoverSide.Bottom,
			align = PopoverAlign.End,
			anchorRef = props.anchorRef,
			onPressedOutside = onClose,
			ref = ref,
			LayoutOrder = props.LayoutOrder,
			testId = `moments-comment-actions-menu-{props.commentId}`,
		},
		if props.anchorRef == nil then {
			Button = React.createElement(Foundation.IconButton, {
				icon = ThreeDotsHorizontal,
				isCircular = true,
				size = InputSize.XSmall,
				onActivated = props.onButtonActivated,
				testId = `moments-comment-actions-button-{props.commentId}`,
			}),
		} else nil
	)
end

return CommentActionsMenu