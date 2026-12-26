local RobloxAppInteractionFeedbackConfig = script:FindFirstAncestor("RobloxAppInteractionFeedbackConfig")
local parent = RobloxAppInteractionFeedbackConfig.Parent
local React = require(parent.React)
local Responsive = require(parent.Responsive)
local AppUserLayers = require(parent.ExperimentLayers).AppUserLayers
local RoactAppExperiment = require(parent.RoactAppExperiment)
local InteractionFeedbackContext = require(parent.InteractionFeedback).InteractionFeedbackContext
local SpatialConfig = require(script.Parent.SpatialConfig)
local DirectionalConfig = require(script.Parent.DirectionalConfig)
local PointerConfig = require(script.Parent.PointerConfig)
local TouchConfig = require(script.Parent.TouchConfig)

local useUserExperiment = RoactAppExperiment.useUserExperiment
local defineFastFlag = game:DefineFastFlag("MobileSoundAndHapticsEnabledIXP", false)
local defineFastFlag2 = game:DefineFastFlag("MobileSoundAndHapticsIXPBypass", false)

local function InteractionFeedbackProvider(props)
	local lastInput = Responsive.useLastInput()
	local isSpatial = Responsive.useIsSpatial()
	local userExperiment
	if defineFastFlag then
		userExperiment = useUserExperiment({ AppUserLayers.MobileSoundAndHapticsLayer }, function(dict)
			local v = dict[AppUserLayers.MobileSoundAndHapticsLayer] or {}
			return v.mobileSoundAndHapticsEnabled
		end)
	end

	local value = React.useMemo(function()
		if isSpatial then
			return SpatialConfig
		elseif lastInput == Responsive.Input.Touch then
			if defineFastFlag2 or defineFastFlag and userExperiment then
				return TouchConfig
			end

			return {}
		elseif lastInput == Responsive.Input.Directional then
			return DirectionalConfig
		elseif lastInput == Responsive.Input.Pointer then
			return PointerConfig
		end
		return {}
	end, { isSpatial, lastInput })

	return React.createElement(InteractionFeedbackContext.Provider, { value = value }, props.children)
end

return InteractionFeedbackProvider