local CorePackages = game:GetService("CorePackages")
local LocalizationService = game:GetService("LocalizationService")
local Players = game:GetService("Players")

local buildLegacyVoiceRestrictionDetail = require(script.Parent.buildLegacyVoiceRestrictionDetail)

local createVoiceRestrictionController = require(CorePackages.Workspace.Packages.VoiceChat.createVoiceRestrictionController)
local getRestrictionType = require(script.Parent.getRestrictionType)
local Localization = require(CorePackages.Workspace.Packages.InExperienceLocales).Localization
local UniversalFeatureRestrictions = require(CorePackages.Workspace.Packages.UniversalFeatureRestrictions)
local VoiceChat = require(CorePackages.Workspace.Packages.VoiceChat)

local localization = Localization.new(LocalizationService.RobloxLocaleId)

local function format(value: string, p)
	return localization:Format(value, p)
end

local function showLegacyVoiceRestriction(data)
	local localPlayer = Players.LocalPlayer
	if not localPlayer then
		return
	end
	local userId = localPlayer.UserId

	local manager = data.manager
	local settings = data.settings
	local trigger = data.trigger
	local isCurrent = data.isCurrent

	local previousSessionId = if manager.service then manager.previousSessionId else ""
	local analytics = manager.Analytics

	local restrictionType = getRestrictionType(settings)
	local banReason = if settings then settings.banReason else nil

	local nudgeAnalyticsData, v
	if not settings then
		nudgeAnalyticsData, v = manager:GetNudgeAnalyticsData()
	end

	local legacyVoiceRestrictionDetail, disclaimerVariant = buildLegacyVoiceRestrictionDetail({
		settings = settings,
		userId = userId,
		now = DateTime.now().UnixTimestamp,
		format = format,
	})

	local done = false
	local flag = false
	local flag2 = false

	local function logBanDialogEvent(p: string) -- 3 equivalent calls inferred from this helper
		analytics:reportBanMessageEvent(p)
		analytics:reportBanMessageEventV2(p, banReason, userId, previousSessionId)
	end

	local function onShown()
		if not flag2 then
			flag2 = true
			if restrictionType ~= "Nudge" then
				logBanDialogEvent("Shown") -- inferred equivalent call
			end
		end
	end

	local function onAppeal()
		flag = true
		if restrictionType == "Nudge" then
			analytics:reportDeniedNudge(nudgeAnalyticsData, v)
		else
			logBanDialogEvent("Denied") -- inferred equivalent call
		end
	end

	local function onDismiss()
		if done then
			return
		end

		done = true

		local isTemporaryBan = restrictionType == "TemporaryBan" or restrictionType == "NudgeBan"
		if trigger ~= "micTap" and isTemporaryBan and isCurrent() then
			VoiceChat.PostInformedOfBan(function(p, p2, p3)
				return manager:PostRequest(p, p2, p3)
			end, true)
		end

		if restrictionType == "Nudge" then
			analytics:reportClosedNudge(nudgeAnalyticsData, v)
			if not flag then
				analytics:reportAcknowledgedNudge(nudgeAnalyticsData, v)
			end
		elseif not flag then
			logBanDialogEvent(restrictionType == "NudgeBan" and "Understood" or "Acknowledged") -- inferred equivalent call
		end
	end

	UniversalFeatureRestrictions.showFeatureRestrictionDirect(
		UniversalFeatureRestrictions.AbuseVector.Voice,
		legacyVoiceRestrictionDetail,
		{
			onShown = onShown,
			onDismiss = onDismiss,
			onAppeal = if restrictionType == "Nudge" or restrictionType == "NudgeBan" then onAppeal else nil,
			disclaimerVariant = disclaimerVariant,
		}
	)
end

return showLegacyVoiceRestriction