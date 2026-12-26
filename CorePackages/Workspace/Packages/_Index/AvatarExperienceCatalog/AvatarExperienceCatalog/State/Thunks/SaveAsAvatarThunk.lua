local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")

local parent = AvatarExperienceCatalog.Parent
local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local AvatarExperienceAnalytics = require(parent.AvatarExperienceAnalytics)
local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local PerformFetch = require(parent.Http).PerformFetch
local Promise = require(parent.Promise)
local ToastRodux = require(parent.ToastRodux)

local AVATAR_EDITOR_CONSTANTS = AvatarExperienceCommon.Constants.AVATAR_EDITOR_CONSTANTS
local ToastType = ToastRodux.Enums.ToastType
local SetCurrentToastMessage = ToastRodux.Actions.SetCurrentToastMessage

local Constants = AvatarExperienceAnalytics.Constants
local AVATAR_EDITOR_SERVICE_COUNTER_STATUS = Constants.AVATAR_EDITOR_SERVICE_COUNTER_STATUS
local getGearAssetIdFromState = AvatarExperienceCommon.Utils.getGearAssetIdFromState
local setAvatarEffectDescriptions = AvatarExperienceCommon.Utils.setAvatarEffectDescriptions

local reportAvatarEventCounterNoAnalyticsArgument = AvatarExperienceAnalytics.reportAvatarEventCounterNoAnalyticsArgument
local reportAvatarEditorServiceCounter = AvatarExperienceAnalytics.reportAvatarEditorServiceCounter
local reportAvatarEventCounterV1 = AvatarExperienceAnalytics.reportAvatarEventCounterV1

local FIntAXLookOutfitCreationDelayMs = AvatarExperienceFlags.FIntAXLookOutfitCreationDelayMs
local FFlagAXSpawnEffectReplacedByOutfit = AvatarExperienceFlags.FFlagAXSpawnEffectReplacedByOutfit
local FFlagAXAvatarEditorServiceTelemetryV2 = AvatarExperienceFlags.FFlagAXAvatarEditorServiceTelemetryV2

local FFlagAXDeprecateAvatarEditorServiceTelemetryV1 = AvatarExperienceFlags.FFlagAXDeprecateAvatarEditorServiceTelemetryV1

local currentToastMessage = {
	toastMessage = "Feature.Avatar.Message.InvalidName",
	isLocalized = false,
	toastType = ToastType.InformationMessage,
}

local currentToastMessage2 = {
	toastMessage = "Feature.Avatar.Message.ReachedMaxOutfits",
	isLocalized = false,
	toastType = ToastType.InformationMessage,
}

local currentToastMessage3 = {
	toastMessage = "Feature.Avatar.Message.UnknownErrorCreatingOutfit",
	isLocalized = false,
	toastType = ToastType.InformationMessage,
}

return function(p: string, callback, p2, callback2)
	return function(p3, p4)
		local avatarEditorService = p4.avatarEditorService
		return PerformFetch.Single(AVATAR_EDITOR_CONSTANTS.CreateOutfitKey, function(object)
			local state = object:getState()
			local avatarType = state.AvatarExperience.AvatarEditor.Character.AvatarType
			local entry = Enum.HumanoidRigType[avatarType]

			local gearAssetId = getGearAssetIdFromState(state.AvatarExperience)

			local result = callback(state, p2)

			if FFlagAXSpawnEffectReplacedByOutfit and typeof(result) == "Instance" then
				setAvatarEffectDescriptions(
					result,
					state.AvatarExperience.AvatarEditor.Character.EquippedAssets
				)
			end

			task.spawn(function()
				task.wait(FIntAXLookOutfitCreationDelayMs / 1000)

				Promise.new(function(resolve, reject)
					if FFlagAXAvatarEditorServiceTelemetryV2 then
						reportAvatarEditorServiceCounter(
							Constants.AVATAR_EDITOR_SERVICE_EVENTS.NoPromptCreateOutfit,
							AVATAR_EDITOR_SERVICE_COUNTER_STATUS.Request
						)
					end
					local noPromptCreateOutfit = avatarEditorService:NoPromptCreateOutfit(
						result,
						entry,
						p,
						gearAssetId
					)

					while not noPromptCreateOutfit do
						if FFlagAXAvatarEditorServiceTelemetryV2 then
							reportAvatarEditorServiceCounter(
								Constants.AVATAR_EDITOR_SERVICE_EVENTS.NoPromptCreateOutfit,
								AVATAR_EDITOR_SERVICE_COUNTER_STATUS.Error
							)
						end
						avatarEditorService.PromptCreateOutfitCompleted:Wait()
						if FFlagAXAvatarEditorServiceTelemetryV2 then
							reportAvatarEditorServiceCounter(
								Constants.AVATAR_EDITOR_SERVICE_EVENTS.NoPromptCreateOutfit,
								AVATAR_EDITOR_SERVICE_COUNTER_STATUS.Request
							)
						end

						noPromptCreateOutfit = avatarEditorService:NoPromptCreateOutfit(result, entry, p, 0)

						if not FFlagAXDeprecateAvatarEditorServiceTelemetryV1 then
							reportAvatarEventCounterNoAnalyticsArgument(
								Constants.AVATAR_EDITOR_SERVICE_ERRORS.NoPromptCreateOutfit
							)
						end
					end

					local avatarPromptResult, createOutfitFailure = avatarEditorService.PromptCreateOutfitCompleted:Wait()
					if avatarPromptResult == Enum.AvatarPromptResult.Success then
						if FFlagAXAvatarEditorServiceTelemetryV2 then
							reportAvatarEditorServiceCounter(
								Constants.AVATAR_EDITOR_SERVICE_EVENTS.NoPromptCreateOutfit,
								AVATAR_EDITOR_SERVICE_COUNTER_STATUS.Success
							)
						end
						reportAvatarEventCounterV1(Constants.AVATAR_EVENT_COUNTER_NAME.AXCreateCostume)

						callback2()

						resolve()
					else
						if createOutfitFailure == Enum.CreateOutfitFailure.InvalidName then
							object:dispatch(SetCurrentToastMessage(currentToastMessage))
						elseif createOutfitFailure == Enum.CreateOutfitFailure.OutfitLimitReached then
							object:dispatch(SetCurrentToastMessage(currentToastMessage2))
						elseif createOutfitFailure == Enum.CreateOutfitFailure.Other then
							object:dispatch(SetCurrentToastMessage(currentToastMessage3))
						end

						if not FFlagAXDeprecateAvatarEditorServiceTelemetryV1 then
							reportAvatarEventCounterNoAnalyticsArgument(
								Constants.AVATAR_EDITOR_SERVICE_ERRORS.CreateOutfit
							)
						end
						if FFlagAXAvatarEditorServiceTelemetryV2 then
							reportAvatarEditorServiceCounter(
								Constants.AVATAR_EDITOR_SERVICE_EVENTS.NoPromptCreateOutfit,
								AVATAR_EDITOR_SERVICE_COUNTER_STATUS.Error,
								createOutfitFailure or avatarPromptResult
							)
						end
						reject()
					end
				end)
			end)

			return Promise.resolve()
		end)(p3):catch(function(_) end)
	end
end