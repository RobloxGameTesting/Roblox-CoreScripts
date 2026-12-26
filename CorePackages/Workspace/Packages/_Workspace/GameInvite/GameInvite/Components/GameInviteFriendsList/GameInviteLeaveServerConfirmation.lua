local GameInvite = script:FindFirstAncestor("GameInvite")
local parent = GameInvite.Parent

local React = require(parent.React)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local DeeplinkConfirmationModal = require(parent.NotificationsCommon).DeeplinkConfirmationModal

local useGameInviteLeaveServerConfirmationViewModel = require(script.Parent.useGameInviteLeaveServerConfirmationViewModel)

local FocusRoot = FocusNavigationUtils.FocusRoot
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum

local eventMap = {
	[Enum.KeyCode.ButtonB] = FocusNavigationEventNameEnum.NavigateBack,
	[Enum.KeyCode.Escape] = FocusNavigationEventNameEnum.NavigateBack,
}

local function GameInviteLeaveServerConfirmation(player)
	local gameInviteLeaveServerConfirmationViewModel = useGameInviteLeaveServerConfirmationViewModel(player)
	return React.createElement(FocusRoot, {
		surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.PopUp,
		isIsolated = true,
		isAutoFocusRoot = true,
		eventMap = eventMap,
		eventHandlers = gameInviteLeaveServerConfirmationViewModel.focusEventHandlers,
	}, {
		Confirmation = React.createElement(DeeplinkConfirmationModal, {
			closeCallback = gameInviteLeaveServerConfirmationViewModel.closeCallback,
			titleKey = gameInviteLeaveServerConfirmationViewModel.titleKey,
			bodyKey = gameInviteLeaveServerConfirmationViewModel.bodyKey,
		}),
	})
end

return GameInviteLeaveServerConfirmation