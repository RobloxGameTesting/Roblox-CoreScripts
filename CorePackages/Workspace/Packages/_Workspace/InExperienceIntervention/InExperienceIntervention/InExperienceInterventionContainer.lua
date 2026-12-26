local InExperienceIntervention = script:FindFirstAncestor("InExperienceIntervention")
local parent = InExperienceIntervention.Parent
local React = require(parent.React)
local Cryo = require(parent.Cryo)

local InExperienceInterventionEventReceiver = require(InExperienceIntervention.InExperienceInterventionEventReceiver)
local InExperienceInterventionUIStateReducer = require(InExperienceIntervention.Reducers.InExperienceInterventionUIStateReducer)
local InExperienceInterventionDialogManager = require(InExperienceIntervention.InExperienceInterventionDialogManager)
local constants = require(parent.InterventionShared).Utils.Constants
local useLocalization = require(parent.Localization).Hooks.useLocalization

function InExperienceInterventionContainer()
	local uiState, fn = React.useReducer(InExperienceInterventionUIStateReducer, constants.InitialUIState)
	local localizedText = useLocalization(constants.localizationKeys)

	local uiStateDispatch = React.useCallback(function(p)
		local joined = Cryo.Dictionary.join(p, { dispatchTimestamp = DateTime.now().UnixTimestamp })
		fn(joined)
	end, { fn })

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
	}, {
		EventReceiver = React.createElement(InExperienceInterventionEventReceiver, {
			uiStateDispatch = uiStateDispatch,
			localizedText = localizedText,
		}),

		DialogManager = React.createElement(InExperienceInterventionDialogManager, {
			uiState = uiState,
			uiStateDispatch = uiStateDispatch,
		}),
	})
end

return InExperienceInterventionContainer