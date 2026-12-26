local AvatarExperienceProfilePictureEditor = script:FindFirstAncestor("AvatarExperienceProfilePictureEditor")
local parent = AvatarExperienceProfilePictureEditor.Parent
local SharedFlags = require(parent.SharedFlags)
local FFlagEditProfileFramesEnabled = SharedFlags.FFlagEditProfileFramesEnabled
local Constants = require(AvatarExperienceProfilePictureEditor.Constants)
local Enums = require(AvatarExperienceProfilePictureEditor.Common.Enums)

local function toProfileFrameAssetId(selectedFrameId: string?): number? -- 2 equivalent calls inferred from this helper
	if selectedFrameId == nil then
		return nil
	end
	if selectedFrameId == Constants.ProfileFrameNoneId then
		return 0
	end
	return tonumber(selectedFrameId)
end

local function buildSavePayloadForActiveView(kind: string, data)
	if kind == "frames" then
		return {
			emoteAssetId = data.savedEmoteAssetId,
			profileFrameAssetId = toProfileFrameAssetId(data.selectedFrameId), -- inferred equivalent call
		}
	elseif kind == "emotes" then
		return {
			emoteAssetId = data.selectedEmoteId,
			profileFrameAssetId = nil,
		}
	end
	return {
		emoteAssetId = data.selectedEmoteId,
		profileFrameAssetId = if data.showFrames then toProfileFrameAssetId(data.selectedFrameId) else nil, -- inferred equivalent call
	}
end

local function getInitialActiveView(p): string
	if FFlagEditProfileFramesEnabled and p == Enums.EditProfileImageMode.FramesOnly then
		return "frames"
	end
	if not FFlagEditProfileFramesEnabled then
		return "emotes"
	end
	return "combined"
end

local function hasOnTitleBack(kind: string, p): boolean
	if kind == "combined" then
		return false
	end
	if kind == "frames" and p == Enums.EditProfileImageMode.FramesOnly then
		return false
	end
	if not FFlagEditProfileFramesEnabled then
		return false
	end
	return true
end

local function resolvePostSaveAction(data): string
	if data.framesFeatureEnabled and data.hasOnTitleBack then
		return "returnToCombined"
	end
	if data.hasOnSaveSuccess then
		return "exitWithSuccessCallback"
	end
	return "exit"
end

local function resolveFooterCta(data): string
	if not data.isFramesOnlyEntry and data.isRecommendedEmoteSelected then
		return "purchaseEmote"
	end
	if data.isEquipRestrictedFrameSelected then
		return "subscribePlus"
	end
	return "save"
end

return {
	buildSavePayloadForActiveView = buildSavePayloadForActiveView,
	getInitialActiveView = getInitialActiveView,
	hasOnTitleBack = hasOnTitleBack,
	resolvePostSaveAction = resolvePostSaveAction,
	resolveFooterCta = resolveFooterCta,
}