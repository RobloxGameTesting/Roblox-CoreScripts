local HttpService = game:GetService("HttpService")

local AvatarExperienceAnalytics = script:FindFirstAncestor("AvatarExperienceAnalytics")
local parent = AvatarExperienceAnalytics.Parent

local Signals = require(parent.Signals)
local SignalsUtils = require(parent.SignalsUtils)
local FFlagSplitPaneAvatarMetrics = require(parent.SharedFlags).FFlagSplitPaneAvatarMetrics
local AvatarExperienceNavigation = require(parent.AvatarExperienceNavigation)
local UnifiedLoggingSurface = AvatarExperienceNavigation.Enums.UnifiedLoggingSurface

local sendUnifiedEventLog = require(AvatarExperienceAnalytics.sendUnifiedEventLog)
local sendAXCounterV2 = require(AvatarExperienceAnalytics.sendAXCounterV2)
local Constants = require(AvatarExperienceAnalytics.Constants)
local UnifiedEventLogEnums = require(AvatarExperienceAnalytics.UnifiedEventLogEnums)
local UnifiedLoggingElementNameEnums = require(AvatarExperienceAnalytics.Enums.UnifiedLoggingElementNameEnums)

local MarketplaceUnifiedAction = UnifiedEventLogEnums.MarketplaceUnifiedAction

local sessionScopedSignal, fn
if FFlagSplitPaneAvatarMetrics then
	sessionScopedSignal, fn = SignalsUtils.createSessionScopedSignal(false)
end

local dialog = {
	UnsavedChanges = "unsaved_changes",
	NoAdditionalAvatars = "no_additional_avatars",
}

local dialogs = {
	unsaved_changes = UnifiedLoggingElementNameEnums.SUPPORT_PANE_UNSAVED_DIALOG,
	no_additional_avatars = UnifiedLoggingElementNameEnums.SUPPORT_PANE_NO_ADDITIONAL_AVATARS_DIALOG,
}

local AVATAR_BUTTONs = {
	previous = UnifiedLoggingElementNameEnums.SUPPORT_PANE_PREVIOUS_AVATAR_BUTTON,
	next = UnifiedLoggingElementNameEnums.SUPPORT_PANE_NEXT_AVATAR_BUTTON,
}

local buttons = {
	save = UnifiedLoggingElementNameEnums.SUPPORT_PANE_UNSAVED_DIALOG_SAVE_BUTTON,
	switch_anyway = UnifiedLoggingElementNameEnums.SUPPORT_PANE_UNSAVED_DIALOG_SWITCH_ANYWAY_BUTTON,
	close = UnifiedLoggingElementNameEnums.SUPPORT_PANE_UNSAVED_DIALOG_CLOSE_BUTTON,
}

local buttons2 = {
	create_avatar = UnifiedLoggingElementNameEnums.SUPPORT_PANE_NO_ADDITIONAL_AVATARS_DIALOG_CREATE_BUTTON,
	cancel = UnifiedLoggingElementNameEnums.SUPPORT_PANE_NO_ADDITIONAL_AVATARS_DIALOG_CANCEL_BUTTON,
}

local function sendUnifiedClick(p: string, value)
	sendUnifiedEventLog({
		action = MarketplaceUnifiedAction.UI_ELEMENT_CLICK,
		surface = UnifiedLoggingSurface.SUPPORT_PANE_AVATAR_OVERLAY,
		elementName = p,
		elementMetadata = if value then HttpService:JSONEncode(value) else nil,
	})
	if FFlagSplitPaneAvatarMetrics then
		sendAXCounterV2(Constants.AVATAR_EVENT_COUNTER_NAME.SupportRegionAvatarOverlayControlPressed, { control = p })
	end
end

local SupportRegionAvatarOverlayAnalytics = { Dialog = dialog }

function SupportRegionAvatarOverlayAnalytics.logDialogShown(key: string)
	local dialog = dialogs[key]
	local v = { dialog = dialog }
	sendUnifiedEventLog({
		action = MarketplaceUnifiedAction.UI_ELEMENT_IMPRESSION,
		surface = UnifiedLoggingSurface.SUPPORT_PANE_AVATAR_OVERLAY,
		elementName = dialog,
	})
	sendAXCounterV2(Constants.AVATAR_EVENT_COUNTER_NAME.SupportRegionAvatarOverlayDialogShown, v)
end

function SupportRegionAvatarOverlayAnalytics.logPageView()
	if FFlagSplitPaneAvatarMetrics then
		if sessionScopedSignal(false) then
			return
		end
		fn(true)
		sendAXCounterV2(Constants.AVATAR_EVENT_COUNTER_NAME.SupportRegionAvatarOverlayPageView)
	end
	sendUnifiedEventLog({
		action = MarketplaceUnifiedAction.PAGE_VIEW,
		surface = UnifiedLoggingSurface.SUPPORT_PANE_AVATAR_OVERLAY,
		elementName = UnifiedLoggingElementNameEnums.SUPPORT_PANE_AVATAR_OVERLAY,
	})
end

function SupportRegionAvatarOverlayAnalytics.logProfileChipClick()
	sendUnifiedClick(UnifiedLoggingElementNameEnums.SUPPORT_PANE_PROFILE_CHIP)
end

function SupportRegionAvatarOverlayAnalytics.logEditAvatarClick()
	sendUnifiedClick(UnifiedLoggingElementNameEnums.SUPPORT_PANE_EDIT_AVATAR_BUTTON)
end

function SupportRegionAvatarOverlayAnalytics.logChevronClick(direction: string, target_data_ready: boolean)
	sendUnifiedClick(AVATAR_BUTTONs[direction], {
		direction = direction,
		target_data_ready = target_data_ready,
	})
end

function SupportRegionAvatarOverlayAnalytics.logUnsavedDialogClick(key: string)
	sendUnifiedClick(buttons[key])
end

function SupportRegionAvatarOverlayAnalytics.logNoAdditionalAvatarsDialogClick(key: string)
	sendUnifiedClick(buttons2[key])
end

return SupportRegionAvatarOverlayAnalytics