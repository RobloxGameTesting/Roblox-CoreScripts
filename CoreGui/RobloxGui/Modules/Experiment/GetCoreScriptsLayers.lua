local CorePackages = game:GetService("CorePackages")
local FStringSocialCaptureIXPLayer = require(CorePackages.Workspace.Packages.SharedFlags).FStringSocialCaptureIXPLayer

local FStringSocialCaptureTakenIXPLayer = require(CorePackages.Workspace.Packages.SharedFlags).FStringSocialCaptureTakenIXPLayer
local GetFFlagEnableNewInviteMenuIXP = require(script.Parent.Parent.Flags.GetFFlagEnableNewInviteMenuIXP)

local GetFStringLargerRobuxUpsellIxpLayer = require(CorePackages.Workspace.Packages.SharedFlags).GetFStringLargerRobuxUpsellIxpLayer

local GetFStringLuaAppExperienceMenuLayer = require(CorePackages.Workspace.Packages.SharedFlags).GetFStringLuaAppExperienceMenuLayer

local GetFStringLuaAppConsoleExperienceMenuLayer = require(script.Parent.Parent.Flags.GetFStringLuaAppConsoleExperienceMenuLayer)

local GetFFlagReportAnythingAnnotationIXP = require(CorePackages.Workspace.Packages.SharedFlags).GetFFlagReportAnythingAnnotationIXP

local GetFStringReportAnythingAnnotationIXPLayerName = require(CorePackages.Workspace.Packages.SharedFlags).GetFStringReportAnythingAnnotationIXPLayerName
local GetFStringChatTranslationLayerName = require(script.Parent.Parent.Flags.GetFStringChatTranslationLayerName)
local GetFFlagChatTranslationSettingEnabled = require(script.Parent.Parent.Flags.GetFFlagChatTranslationSettingEnabled)
local GetFFlagVoiceUserAgencyEnableIXP = require(script.Parent.Parent.Flags.GetFFlagVoiceUserAgencyEnableIXP)
local GetFStringVoiceUserAgencyIXPLayerName = require(script.Parent.Parent.Flags.GetFStringVoiceUserAgencyIXPLayerName)

local getFStringDesktopToastNotificationLayer = require(CorePackages.Workspace.Packages.SharedFlags).getFStringDesktopToastNotificationLayer

local GetFFlagUXForCameraPerformanceIXPEnabled = require(script.Parent.Parent.Flags.GetFFlagUXForCameraPerformanceIXPEnabled)

local GetFStringUXForCameraPerformanceIXPLayerName = require(script.Parent.Parent.Flags.GetFStringUXForCameraPerformanceIXPLayerName)
local GetFStringVoiceExposureIXPLayerName = require(script.Parent.Parent.Flags.GetFStringVoiceExposureIXPLayerName)

local GetFStringAndroidPhoneVerificationLayer = require(CorePackages.Workspace.Packages.SharedFlags).GetFStringAndroidPhoneVerificationLayer

local GetFStringIOSPhoneVerificationLayer = require(CorePackages.Workspace.Packages.SharedFlags).GetFStringIOSPhoneVerificationLayer

local GetFFlagEnableAppChatInExperience = require(CorePackages.Workspace.Packages.SharedFlags).GetFFlagEnableAppChatInExperience

local getFStringAppChatInExperienceIXPLayer = require(CorePackages.Workspace.Packages.SharedFlags).getFStringAppChatInExperienceIXPLayer
local FStringReportMenuIXPLayer = require(CorePackages.Workspace.Packages.SharedFlags).FStringReportMenuIXPLayer
local FStringReportingIXPLayer = require(CorePackages.Workspace.Packages.SharedFlags).FStringReportingIXPLayer

local FFlagEnableShopExposureLogging = require(CorePackages.Workspace.Packages.InExperienceShop.FFlagEnableShopExposureLogging)

local FStringExperienceShopLayer1 = require(CorePackages.Workspace.Packages.InExperienceShop.FStringExperienceShopLayer1)

local FStringExperienceShopLayer2 = require(CorePackages.Workspace.Packages.InExperienceShop.FStringExperienceShopLayer2)

return function()
	local list = {
		"AbuseReports",
		getFStringDesktopToastNotificationLayer(),
		FStringReportMenuIXPLayer,
		FStringReportingIXPLayer,
		FStringSocialCaptureIXPLayer,
		FStringSocialCaptureTakenIXPLayer,
	}

	table.insert(list, GetFStringLuaAppExperienceMenuLayer())
	table.insert(list, GetFStringLuaAppConsoleExperienceMenuLayer())

	if GetFStringLargerRobuxUpsellIxpLayer() then
		table.insert(list, GetFStringLargerRobuxUpsellIxpLayer())
	end

	if GetFFlagReportAnythingAnnotationIXP() then
		table.insert(list, GetFStringReportAnythingAnnotationIXPLayerName())
	end

	if GetFFlagChatTranslationSettingEnabled() and #GetFStringChatTranslationLayerName() > 0 then
		table.insert(list, GetFStringChatTranslationLayerName())
	end

	if GetFFlagVoiceUserAgencyEnableIXP() then
		table.insert(list, GetFStringVoiceUserAgencyIXPLayerName())
	end

	if GetFFlagUXForCameraPerformanceIXPEnabled() then
		table.insert(list, GetFStringUXForCameraPerformanceIXPLayerName())
	end

	table.insert(list, GetFStringVoiceExposureIXPLayerName())

	if GetFStringAndroidPhoneVerificationLayer() then
		table.insert(list, GetFStringAndroidPhoneVerificationLayer())
	end

	if GetFStringIOSPhoneVerificationLayer() then
		table.insert(list, GetFStringIOSPhoneVerificationLayer())
	end

	if GetFFlagEnableAppChatInExperience() then
		table.insert(list, getFStringAppChatInExperienceIXPLayer())
	end

	if FFlagEnableShopExposureLogging then
		table.insert(list, FStringExperienceShopLayer1)
		table.insert(list, FStringExperienceShopLayer2)
	end

	return list
end