local Constants = require(script.Parent.Parent.Constants)

local function buildApplyConfig(data)
	local emoteAssetId = data.emoteAssetId and tonumber(data.emoteAssetId) or 0

	local applyConfig = {
		ThumbnailCustomizations = {
			{
				ThumbnailType = Enum.AvatarThumbnailCustomizationType.Closeup.Value,
				EmoteAssetId = emoteAssetId,
				Camera = {
					FieldOfViewDeg = data.fieldOfViewDeg,
					YRotDeg = data.cameraYRotDeg,
					DistanceScale = data.cameraDistanceScale,
				},
			},
			{
				ThumbnailType = Enum.AvatarThumbnailCustomizationType.FullBody.Value,
				EmoteAssetId = emoteAssetId,
				Camera = {
					FieldOfViewDeg = data.fieldOfViewDeg,
					YRotDeg = data.cameraYRotDeg,
					DistanceScale = Constants.FullBodyDistanceScale,
				},
			},
		},
	}

	if data.profileFrameAssetId ~= nil then
		applyConfig.FrameAssetId = data.profileFrameAssetId
	end

	return applyConfig
end

local function applyProfileConfiguration(avatarEditorService, applyConfig): boolean
	local noPromptApplyProfileConfiguration = avatarEditorService:NoPromptApplyProfileConfiguration(applyConfig)
	while not noPromptApplyProfileConfiguration do
		avatarEditorService.PromptApplyProfileConfigurationCompleted:Wait()
		noPromptApplyProfileConfiguration = avatarEditorService:NoPromptApplyProfileConfiguration(applyConfig)
	end

	local avatarPromptResult = avatarEditorService.PromptApplyProfileConfigurationCompleted:Wait()
	return avatarPromptResult == Enum.AvatarPromptResult.Success
end

local function saveCloseupAndFullBody(data)
	local avatarEditorService = data.avatarEditorService or game:GetService("AvatarEditorService")
	local applyConfig = buildApplyConfig(data)
	local result = applyProfileConfiguration(avatarEditorService, applyConfig)

	if not result then
		return { ok = false }
	end

	return { ok = true }
end

return { saveCloseupAndFullBody = saveCloseupAndFullBody }