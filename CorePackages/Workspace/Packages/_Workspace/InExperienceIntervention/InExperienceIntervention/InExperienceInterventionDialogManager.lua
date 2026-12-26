local InExperienceIntervention = script:FindFirstAncestor("InExperienceIntervention")
local parent = InExperienceIntervention.Parent
local React = require(parent.React)

local ChatNudgeCustomDialog = require(InExperienceIntervention.Components.ChatNudgeCustomDialog)
local ChatNudgeCustomDialogV2 = require(InExperienceIntervention.Components.ChatNudgeCustomDialogV2)
local ChatTimeoutCustomDialog = require(InExperienceIntervention.Components.ChatTimeoutCustomDialog)
local ChatNudgeToast = require(InExperienceIntervention.Components.ChatNudgeToast)
local ChatTimeoutToast = require(InExperienceIntervention.Components.ChatTimeoutToast)
local ChatTimeoutCustomDialogV2 = require(InExperienceIntervention.Components.ChatTimeoutCustomDialogV2)
local DictationSafetyReminderToast = require(InExperienceIntervention.Components.DictationSafetyReminderToast)

local universalFeatureRestrictionDialog = require(parent.InterventionShared).Components.UniversalFeatureRestrictionDialog

local UIBlox = require(parent.UIBlox)
local CursorProvider = UIBlox.App.SelectionCursor.CursorProvider
local ReactFocusNavigation = require(parent.ReactFocusNavigation)

local focusNavigationService = ReactFocusNavigation.FocusNavigationService.new(ReactFocusNavigation.EngineInterface.CoreGui)
local provider = require(parent.FocusNavigationUtils).FocusNavigableSurfaceRegistry.Provider

local constants = require(parent.InterventionShared).Utils.Constants
local Types = require(InExperienceIntervention.Utils.Types)
local reportChatSuspensionDialogVisibility = require(InExperienceIntervention.Utils.reportChatSuspensionDialogVisibility)

local GetFFlagGameJoinTimeoutChatAttemptEnabled = require(parent.SharedFlags).GetFFlagGameJoinTimeoutChatAttemptEnabled

local FFlagExpChatDictationContinuousSafetyReminder = require(parent.SharedFlags).FFlagExpChatDictationContinuousSafetyReminder
local fFlagUFRSupportDisclaimerVariant = require(parent.InterventionShared).Flags.FFlagUFRSupportDisclaimerVariant

local memo = React.memo(function(p)
	return React.createElement(
		ReactFocusNavigation.FocusNavigationContext.Provider,
		{ value = focusNavigationService },
		{
			RegistryProvider = React.createElement(provider, nil, {
				CursorProvider = React.createElement(CursorProvider, {}, p.children),
			}),
		}
	)
end)

function InExperienceInterventionDialogManager(props)
	local onDismiss = React.useCallback(function()
		props.uiStateDispatch({
			type = constants.UIStateActions.ToggleNotificationDialog,
			treatmentType = constants.TreatmentType.None,
			isShown = false,
		})
	end, { props.uiStateDispatch })

	local uiState = props.uiState
	local treatmentType = uiState.treatmentType
	local detail = uiState.detail
	local options = if detail then detail.options else nil

	local isShown = uiState.isShown

	if
		FFlagExpChatDictationContinuousSafetyReminder
		and treatmentType == constants.TreatmentType.DictationSafetyReminderToast
	then
		isShown = false
	end

	React.useEffect(function()
		reportChatSuspensionDialogVisibility(isShown)
	end, { isShown })

	if uiState.isShown then
		if treatmentType == constants.TreatmentType.ChatNudgeDialog then
			return React.createElement(ChatNudgeCustomDialog, {
				violatingChatLine = detail.evidence,
				onDismiss = onDismiss,
				eventId = detail.decisionEventId,
			})
		end
		if treatmentType == constants.TreatmentType.ChatTimeoutDialog and (detail.timeoutDurationSeconds or 0) > 0 then
			return React.createElement(ChatTimeoutCustomDialog, {
				duration = detail.timeoutDurationSeconds,
				onDismiss = onDismiss,
				eventId = detail.decisionEventId,
				violatingChatLine = detail.evidence,
			})
		end
		if treatmentType == constants.TreatmentType.ChatNudgeToast then
			return React.createElement(ChatNudgeToast, {
				violatingChatLine = detail.evidence,
				eventId = detail.decisionEventId,
			})
		elseif treatmentType == constants.TreatmentType.ChatTimeoutChatAttempt then
			return React.createElement(ChatTimeoutToast, {
				endTime = uiState.endTime,
				treatmentType = constants.TreatmentType.ChatTimeoutChatAttempt,
				dispatchTimestamp = uiState.dispatchTimestamp,
			})
		end
		if
			GetFFlagGameJoinTimeoutChatAttemptEnabled()
			and treatmentType == constants.TreatmentType.ChatTimeoutGameJoin
		then
			return React.createElement(ChatTimeoutToast, {
				endTime = uiState.endTime,
				treatmentType = constants.TreatmentType.ChatTimeoutGameJoin,
				dispatchTimestamp = uiState.dispatchTimestamp,
			})
		end
		if treatmentType == constants.TreatmentType.ChatTimeoutDialogV2 and detail.moderationDetail then
			return React.createElement(memo, {}, {
				React.createElement(ChatTimeoutCustomDialogV2, {
					onDismiss = onDismiss,
					moderationDetail = detail.moderationDetail,
				}),
			})
		end
		if treatmentType == constants.TreatmentType.ChatNudgeDialogV2 and detail.moderationDetail then
			return React.createElement(memo, {}, {
				React.createElement(ChatNudgeCustomDialogV2, {
					onDismiss = onDismiss,
					moderationDetail = detail.moderationDetail,
				}),
			})
		end
		if treatmentType == constants.TreatmentType.UniversalFeatureRestriction and detail.moderationDetail then
			return React.createElement(memo, {}, {
				UniversalFeatureRestrictionDialog = React.createElement(universalFeatureRestrictionDialog, {
					onDismiss = onDismiss,
					moderationDetail = detail.moderationDetail,
					abuseVector = detail.abuseVector,
					onDismissCallback = options and options.onDismiss,
					titleOverride = options and options.titleOverride,
					bodyOverride = options and options.bodyOverride,
					disclaimerVariant =
						if fFlagUFRSupportDisclaimerVariant then options and options.disclaimerVariant else nil,

					onAppeal = options and options.onAppeal,
					onShownCallback = options and options.onShown,
					onAcknowledgementSuccess = options and options.onAcknowledgementSuccess,
					onAcknowledgementFailure = options and options.onAcknowledgementFailure,
					onClosedCallback = detail.onClosed,
					analyticsEventId = options and options.analyticsEventId,
				}),
			})
		end
		if
			FFlagExpChatDictationContinuousSafetyReminder
			and treatmentType == constants.TreatmentType.DictationSafetyReminderToast
		then
			return React.createElement(DictationSafetyReminderToast)
		end
	end

	return nil
end

return InExperienceInterventionDialogManager