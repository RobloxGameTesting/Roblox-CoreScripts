local InExperienceIntervention = script:FindFirstAncestor("InExperienceIntervention")
local parent = InExperienceIntervention.Parent

local React = require(parent.React)

local constants = require(parent.InterventionShared).Utils.Constants
local InExperienceInterventionAnalytics = require(InExperienceIntervention.InExperienceInterventionAnalytics)
local ChatInterventionGenericToast = require(InExperienceIntervention.Components.ChatInterventionGenericToast)

local useLocalization = require(parent.Localization).Hooks.useLocalization
local determineToastDuration = require(parent.InterventionShared).Utils.determineToastDuration

function ChatTimeoutToast(props)
	local remainingDurationSec, setRemainingDurationSec = React.useState(0)

	local localization = useLocalization({
		cannotSend1MinText = constants.localizationKeys.CannotSend1MinText,
		beRespectfulText = constants.localizationKeys.BeRespectfulText,
	})

	React.useEffect(function()
		if props.endTime then
			local unixTimestamp = DateTime.now().UnixTimestamp
			local rounded = math.ceil((props.endTime - unixTimestamp) / 60)
			setRemainingDurationSec(rounded)
		end
	end, { props.endTime, props.dispatchTimestamp })

	local toastTitle = determineToastDuration(remainingDurationSec)

	return React.createElement(ChatInterventionGenericToast, {
		toastTitle = toastTitle,
		toastBody = localization.beRespectfulText,
		interventionType = InExperienceInterventionAnalytics.Constants.InterventionTypes.Timeout,
		remainingDurationSec = remainingDurationSec,
		toastAppearEventName = InExperienceInterventionAnalytics.Constants.EventTypes.ChatAttemptToastAppeared,
		toastDismissEventName = InExperienceInterventionAnalytics.Constants.EventTypes.ChatAttemptToastDismissed,
	})
end

return ChatTimeoutToast