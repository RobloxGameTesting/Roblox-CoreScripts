local AssetService = game:GetService("AssetService")
local AvatarCreationService = game:GetService("AvatarCreationService")
local ExperienceAuthService = game:GetService("ExperienceAuthService")
local RobloxReplicatedStorage = game:GetService("RobloxReplicatedStorage")
local CorePackages = game:GetService("CorePackages")
local SignalsExperimental = require(CorePackages.Packages.SignalsExperimental)

local parent = script.Parent
local FFlagUseSignalsForPublishAssetPrompt = require(parent.Flags.FFlagUseSignalsForPublishAssetPrompt)

local createIECPublishPromptStore = require(parent.Stores.GetIECPublishPromptStore.createIECPublishPromptStore)
local OpenPublishAssetPrompt = require(parent.Thunks.OpenPublishAssetPrompt)
local OpenPublishAvatarPrompt = require(parent.Thunks.OpenPublishAvatarPrompt)
local OpenPublishAvatarAssetPrompt = require(parent.Thunks.OpenPublishAvatarAssetPrompt)
local OpenPublishMakeupLookPrompt = require(parent.Thunks.OpenPublishMakeupLookPrompt)
local OpenResultModal = require(parent.Thunks.OpenResultModal)
local SetHumanoidModel = require(parent.Actions.SetHumanoidModel)
local SetAccessoryInstance = require(parent.Actions.SetAccessoryInstance)
local SetPriceInRobux = require(parent.Actions.SetPriceInRobux)
local OpenValidationErrorModal = require(parent.Actions.OpenValidationErrorModal)
local PublishAssetAnalytics = require(CorePackages.Workspace.Packages.PurchasePrompt).PublishAssetAnalytics

local promptImportAnimationClipFromVideoAsyncEnabled = game:GetEngineFeature("PromptImportAnimationClipFromVideoAsyncEnabled")

local function updateModelAttachmentsWithWrapDeformers(humanoidModel)
	humanoidModel.Parent = RobloxReplicatedStorage

	for _, part in humanoidModel:GetChildren() do
		if not part:IsA("MeshPart") then
			continue
		end

		local wrapDeformer = part:FindFirstChildWhichIsA("WrapDeformer")
		if not wrapDeformer then
			continue
		end

		for _, attachment in part:GetChildren() do
			if attachment:IsA("Attachment") then
				attachment.CFrame = wrapDeformer:GetDeformedCFrameAsync(attachment.CFrame)
			end
		end
	end
end

local function setAnalyticsItemDetails(data)
	if data.instanceToPublish or data.serializedInstance then
		PublishAssetAnalytics.setItemDetails(PublishAssetAnalytics.ItemType.Asset, data.assetType.Name)
	elseif data.outfitToPublish then
		PublishAssetAnalytics.setItemDetails(PublishAssetAnalytics.ItemType.Outfit, Enum.OutfitType.Avatar.Name)
	elseif data.makeupLookToPublish then
		PublishAssetAnalytics.setItemDetails(PublishAssetAnalytics.ItemType.Outfit, Enum.OutfitType.Makeup.Name)
	elseif data.accessoryToPublish then
		PublishAssetAnalytics.setItemDetails(PublishAssetAnalytics.ItemType.Asset, data.accessoryType.Name)
	end
end

local function ConnectAssetServiceEvents(object)
	local connections = {}

	table.insert(
		connections,
		ExperienceAuthService.OpenAuthPrompt:Connect(function(p, list, data)
			local isVideoToAnimationFlow = promptImportAnimationClipFromVideoAsyncEnabled
				and data.isVideoToAnimationFlow

			if
				#list == 1
				and list[1] == Enum.ExperienceAuthScope.CreatorAssetsCreate
				and not isVideoToAnimationFlow
			then
				setAnalyticsItemDetails(data)

				if data.instanceToPublish then
					if FFlagUseSignalsForPublishAssetPrompt then
						object.openPublishAssetPrompt(
							data.instanceToPublish,
							data.assetType,
							p,
							list
						)
					else
						object:dispatch(
							OpenPublishAssetPrompt(data.instanceToPublish, data.assetType, p, list)
						)
					end
				elseif data.serializedInstance then
					local deserializedInstance = AssetService:DeserializeInstance(data.serializedInstance)
					if FFlagUseSignalsForPublishAssetPrompt then
						object.openPublishAssetPrompt(deserializedInstance, data.assetType, p, list)
					else
						object:dispatch(OpenPublishAssetPrompt(deserializedInstance, data.assetType, p, list))
					end
				elseif data.outfitToPublish then
					if FFlagUseSignalsForPublishAssetPrompt then
						object.openPublishAvatarPrompt(p, list)
					else
						object:dispatch(OpenPublishAvatarPrompt(p, list))
					end
				elseif data.makeupLookToPublish then
					local makeupEntries = data.makeupEntries
					if FFlagUseSignalsForPublishAssetPrompt then
						object.openPublishMakeupLookPrompt(p, list, makeupEntries)
					else
						object:dispatch(OpenPublishMakeupLookPrompt(p, list, makeupEntries))
					end
				elseif data.accessoryToPublish then
					local accessoryType = data.accessoryType
					if FFlagUseSignalsForPublishAssetPrompt then
						object.openPublishAvatarAssetPrompt(accessoryType, p, list)
					else
						object:dispatch(OpenPublishAvatarAssetPrompt(accessoryType, p, list))
					end
				end
			end
		end)
	)

	table.insert(
		connections,
		AssetService.OpenPublishResultModal:Connect(function(p)
			if FFlagUseSignalsForPublishAssetPrompt then
				object.openResultModal(p)
			else
				object:dispatch(OpenResultModal(p))
			end
		end)
	)

	local function checkNewEventsExist()
		return AvatarCreationService.UgcValidationSuccess and AvatarCreationService.UgcValidationFailure
	end

	if pcall(checkNewEventsExist) then
		table.insert(
			connections,
			AvatarCreationService.UgcValidationSuccess:Connect(function(guid, p, priceInRobux)
				local isPublishAvatarAsset, v

				if FFlagUseSignalsForPublishAssetPrompt then
					local promptType = object.getPromptType(false)
					isPublishAvatarAsset = promptType == "PublishAvatarAsset" or promptType == "PublishMakeupLook"
					v = object.getGuid(false) == guid
				else
					local state = object:getState()

					isPublishAvatarAsset = state
						and (
							state.promptRequest.promptInfo.promptType == "PublishAvatarAsset"
							or state.promptRequest.promptInfo.promptType == "PublishMakeupLook"
						)

					v = state and state.promptRequest.promptInfo.guid == guid
				end
				if isPublishAvatarAsset then
					local accessoryInstance = AvatarCreationService:DeserializeAvatarModel(p)
					if FFlagUseSignalsForPublishAssetPrompt then
						SignalsExperimental.batch(function()
							object.setAccessoryInstance(accessoryInstance)
							if priceInRobux then
								object.setPriceInRobux(priceInRobux)
							end
						end)
					else
						object:dispatch(SetAccessoryInstance(accessoryInstance))
						if priceInRobux then
							object:dispatch(SetPriceInRobux(priceInRobux))
						end
					end

					return
				end

				if v then
					local humanoidModel = AvatarCreationService:DeserializeAvatarModel(p)

					updateModelAttachmentsWithWrapDeformers(humanoidModel)

					if FFlagUseSignalsForPublishAssetPrompt then
						SignalsExperimental.batch(function()
							object.setHumanoidModel(humanoidModel)
							object.setPriceInRobux(priceInRobux)
						end)
					else
						object:dispatch(SetHumanoidModel(humanoidModel))
						object:dispatch(SetPriceInRobux(priceInRobux))
					end
				end
			end)
		)
	end

	if pcall(checkNewEventsExist) then
		table.insert(
			connections,
			AvatarCreationService.UgcValidationFailure:Connect(function(guid, p)
				local v

				if FFlagUseSignalsForPublishAssetPrompt then
					v = object.getGuid(false) == guid
				else
					local state = object:getState()
					v = state and state.promptRequest.promptInfo.guid == guid
				end

				if v then
					if FFlagUseSignalsForPublishAssetPrompt then
						object.openValidationErrorModal(p)
					else
						object:dispatch(OpenValidationErrorModal(p))
					end
				end
			end)
		)
	end

	return connections
end

return ConnectAssetServiceEvents