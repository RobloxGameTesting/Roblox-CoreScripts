local AppBlox = script:FindFirstAncestor("AppBlox")
local parent = AppBlox.Parent

local CentralOverlay = require(parent.CentralOverlay)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local RobloxAppEnums = require(parent.RobloxAppEnums)
local SharedFlags = require(parent.SharedFlags)

local CloseCentralOverlay = CentralOverlay.Thunks.CloseCentralOverlay
local SetCentralOverlay = CentralOverlay.Actions.SetCentralOverlay
local useLocalization = Localization.Hooks.useLocalization
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local CentralOverlayType = RobloxAppEnums.CentralOverlayType

local CheckboxFeedbackFormModal = require(script.Parent.CheckboxFeedbackFormModal)
local SnackbarWrapper = require(script.Parent.SnackbarWrapper)

local FFlagLuaAppNotInterestedMobileSnackbar = SharedFlags.FFlagLuaAppNotInterestedMobileSnackbar

local function ProvideFeedbackToast(props)
	local dispatch = useDispatch()
	local localization = useLocalization({
		giveFeedback = "Feature.GameDetails.Action.GiveFeedback",
		helpUsImprove = "Feature.GameDetails.Message.HelpImproveExperience",
	})

	local onButtonActivated = React.useCallback(function()
		if props.onToastActivated then
			task.spawn(props.onToastActivated)
		end
		dispatch(SetCentralOverlay(CentralOverlayType.CheckboxFeedbackFormModal, props.feedbackFormProps))
	end, { props.onToastActivated, dispatch, props.feedbackFormProps })

	local closeSnackbar = React.useCallback(function()
		if props.onToastDismissed then
			task.spawn(props.onToastDismissed)
		end
		dispatch(CloseCentralOverlay())
	end, { props.onToastDismissed, dispatch })

	return React.createElement(SnackbarWrapper, {
		titleText = props.toastTitle or localization.helpUsImprove,
		icon = props.toastIcon,
		buttonText = if FFlagLuaAppNotInterestedMobileSnackbar and props.hideToastButton
			then nil
			else props.toastButtonText or localization.giveFeedback,
		onButtonActivated = onButtonActivated,
		closeSnackbar = closeSnackbar,
		autoDismissDelaySeconds = 5,
	})
end

return React.memo(ProvideFeedbackToast)