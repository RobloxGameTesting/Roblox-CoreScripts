local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local BuilderIcons = require(parent.BuilderIcons)
local MomentsCommon = require(parent.MomentsCommon)

local CreationFlowTypes = require(MomentsCreation.Types.CreationFlowTypes)
local DialogType = require(MomentsCreation.Enums.DialogType)
local GetFFlagMomentsTextGenTonePicker = require(MomentsCreation.Flags.GetFFlagMomentsTextGenTonePicker)
local GetFFlagMomentsGenerateTextInTextOverlay = require(MomentsCreation.Flags.GetFFlagMomentsGenerateTextInTextOverlay)

local EventNames = MomentsCommon.Analytics.EventNames
local GetFFlagEnableMomentTextGeneration = MomentsCommon.Flags.GetFFlagEnableMomentTextGeneration

return {
	kind = "generateText",
	presentation = "InstantAction",
	cta = {
		icon = BuilderIcons.Icon.TagSparkle,
		localizationKey = "Feature.Moments.Action.GenerateText",
		analyticsEvent = EventNames.EditingFlowGenerateTextButtonPressed,

		order = if GetFFlagEnableMomentTextGeneration() then 5 else 4,
	},
	supportedCaptureTypes = { Enum.CaptureType.Video },
	isAvailable = function(p): boolean
		if GetFFlagMomentsGenerateTextInTextOverlay() then
			return false
		end
		return p.canGenerateText == true
	end,
	apply = function(data)
		local isStudio = game:GetService("RunService"):IsStudio()
		local captureServiceMomentTextTone = GetFFlagMomentsTextGenTonePicker()
			and (game:GetEngineFeature("CaptureServiceMomentTextTone") or isStudio)

		if captureServiceMomentTextTone then
			data.showModal({
				modalType = DialogType.GenerateTextOptions,
				modalProps = {
					showTone = captureServiceMomentTextTone,
					onSelect = function(p: string?)
						data.dismissModal()
						data.generateText(p)
					end,
					onCancel = data.dismissModal,
				},
			})
		else
			data.generateText()
		end
	end,
}