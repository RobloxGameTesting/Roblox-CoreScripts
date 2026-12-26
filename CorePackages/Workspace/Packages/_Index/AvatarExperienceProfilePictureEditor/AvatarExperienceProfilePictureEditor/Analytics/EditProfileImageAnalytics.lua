local HttpService = game:GetService("HttpService")

local AvatarExperienceProfilePictureEditor = script:FindFirstAncestor("AvatarExperienceProfilePictureEditor")
local parent = AvatarExperienceProfilePictureEditor.Parent

local AvatarExperienceAnalytics = require(parent.AvatarExperienceAnalytics)
local AvatarExperienceNavigation = require(parent.AvatarExperienceNavigation)

local sendUnifiedEventLog = AvatarExperienceAnalytics.sendUnifiedEventLog
local sendAXCounterV2 = AvatarExperienceAnalytics.sendAXCounterV2
local reportAvatarEventCounterV1 = AvatarExperienceAnalytics.reportAvatarEventCounterV1
local UnifiedEventLogEnums = AvatarExperienceAnalytics.UnifiedEventLogEnums
local UnifiedLoggingElementNameEnums = AvatarExperienceAnalytics.Enums.UnifiedLoggingElementNameEnums
local UnifiedLoggingSurface = AvatarExperienceNavigation.Enums.UnifiedLoggingSurface
local Constants = AvatarExperienceAnalytics.Constants
local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)

local FFlagAXUnifiedEventStrictPayloads = AvatarExperienceFlags.FFlagAXUnifiedEventStrictPayloads

local EditProfileImageAnalytics = {}

local elementNames = {
	confirm = "R15_UPGRADE_CONFIRM",
	cancel = "R15_UPGRADE_CANCEL",
}

local function buildSaveElementMetadata(data): string
	local value = {
		mode = data.mode,
		is_plus_subscriber = tostring(data.isPlusSubscriber),
	}

	if data.emoteAssetId ~= nil then
		value.emote_asset_id = data.emoteAssetId
	end

	if data.frameAssetId ~= nil then
		value.frame_asset_id = tostring(data.frameAssetId)
	end

	return HttpService:JSONEncode(value)
end

local function buildSubscribeElementMetadata(data): string
	local value = {
		mode = data.mode,
		purchase_flow_uuid = data.purchaseFlowUuid,
		source = data.source,
	}

	if data.frameAssetId ~= nil then
		value.frame_asset_id = tostring(data.frameAssetId)
	end

	return HttpService:JSONEncode(value)
end

function EditProfileImageAnalytics.logPageView(p)
	sendUnifiedEventLog({
		action = UnifiedEventLogEnums.MarketplaceUnifiedAction.PAGE_VIEW,
		surface = UnifiedLoggingSurface.EDIT_PROFILE_IMAGE,
		elementName =
			if FFlagAXUnifiedEventStrictPayloads then UnifiedLoggingElementNameEnums.EDIT_PROFILE_IMAGE else nil,

		elementMetadata = HttpService:JSONEncode({ mode = p.mode }),
	})

	sendAXCounterV2("EditProfileImagePageView", { mode = p.mode })
end

function EditProfileImageAnalytics.logSave(data)
	sendAXCounterV2("EditProfileImageSave", {
		mode = data.mode,
		is_plus_subscriber = data.isPlusSubscriber and "true" or "false",
		result = tostring(data.result),
	})

	if data.result ~= "success" then
		return
	end

	sendUnifiedEventLog({
		action = UnifiedEventLogEnums.MarketplaceUnifiedAction.UI_ELEMENT_CLICK,
		surface = UnifiedLoggingSurface.EDIT_PROFILE_IMAGE,
		elementName = "SAVE",
		elementMetadata = buildSaveElementMetadata(data),
	})

	reportAvatarEventCounterV1(Constants.AVATAR_EVENT_COUNTER_NAME.AXUpdateProfilePicture)
end

function EditProfileImageAnalytics.logSubscribe(data)
	sendUnifiedEventLog({
		action = UnifiedEventLogEnums.MarketplaceUnifiedAction.UI_ELEMENT_CLICK,
		surface = UnifiedLoggingSurface.EDIT_PROFILE_IMAGE,
		elementName = "SUBSCRIBE",
		elementMetadata = buildSubscribeElementMetadata(data),
	})

	sendAXCounterV2("EditProfileImageSubscribe", {
		mode = data.mode,
		source = tostring(data.source),
	})
end

function EditProfileImageAnalytics.logClose(p)
	sendUnifiedEventLog({
		action = UnifiedEventLogEnums.MarketplaceUnifiedAction.UI_ELEMENT_CLICK,
		surface = UnifiedLoggingSurface.EDIT_PROFILE_IMAGE,
		elementName = "CLOSE",
		elementMetadata = HttpService:JSONEncode({
			mode = p.mode,
			active_view = p.activeView,
		}),
	})

	sendAXCounterV2("EditProfileImageClose", { mode = p.mode })
end

function EditProfileImageAnalytics.logBack(data)
	sendUnifiedEventLog({
		action = UnifiedEventLogEnums.MarketplaceUnifiedAction.UI_ELEMENT_CLICK,
		surface = UnifiedLoggingSurface.EDIT_PROFILE_IMAGE,
		elementName = "BACK",
		elementMetadata = HttpService:JSONEncode({
			mode = data.mode,
			active_view = data.activeView,
			outcome = data.outcome,
		}),
	})

	sendAXCounterV2("EditProfileImageBack", {
		mode = data.mode,
		outcome = tostring(data.outcome),
	})
end

function EditProfileImageAnalytics.logFetchFailure(p)
	sendAXCounterV2("EditProfileImageFetchFailure", { asset_type = tostring(p.assetType) })
end

function EditProfileImageAnalytics.logRetry(p)
	sendAXCounterV2("EditProfileImageRetry", {
		mode = p.mode,
		asset_type = tostring(p.assetType),
	})
end

function EditProfileImageAnalytics.logR15UpgradePromptShown()
	sendUnifiedEventLog({
		action = UnifiedEventLogEnums.MarketplaceUnifiedAction.UI_ELEMENT_IMPRESSION,
		surface = UnifiedLoggingSurface.EDIT_PROFILE_IMAGE,
		elementName = "R15_UPGRADE_PROMPT",
	})

	sendAXCounterV2("EditProfileImageR15UpgradePromptShown")
end

function EditProfileImageAnalytics.logR15UpgradePromptInteraction(action: string)
	sendUnifiedEventLog({
		action = UnifiedEventLogEnums.MarketplaceUnifiedAction.UI_ELEMENT_CLICK,
		surface = UnifiedLoggingSurface.EDIT_PROFILE_IMAGE,
		elementName = elementNames[action],
	})

	sendAXCounterV2("EditProfileImageR15UpgradePromptInteraction", { action = tostring(action) })
end

return EditProfileImageAnalytics