local CorePackages = game:GetService("CorePackages")

local Types = require(CorePackages.Workspace.Packages.ModerationCommon.Types)
local UniversalFeatureRestrictions = require(CorePackages.Workspace.Packages.UniversalFeatureRestrictions)

local createVoiceRestrictionController = require(CorePackages.Workspace.Packages.VoiceChat.createVoiceRestrictionController)
local Constants = require(script.Parent.Parent.Constants)
local FStringProactiveVoiceNudgeCopyVariant = require(script.Parent.Parent.Flags.FStringProactiveVoiceNudgeCopyVariant)

local FStringProactiveVoiceTimeoutCopyVariant = require(script.Parent.Parent.Flags.FStringProactiveVoiceTimeoutCopyVariant)

local function buildLegacyVoiceRestrictionDetail(data)
	local settings = data.settings
	local format = data.format
	local formatted, formatted2
	local endDate = ""
	local punishmentTypeDescription
	local text

	if not settings then
		punishmentTypeDescription = "nudge"
		if FStringProactiveVoiceNudgeCopyVariant == "VariantA" then
			formatted2 = format("Feature.UniversalFeatureRestrictions.AbuseVector.Voice.DialogBody.Nudge.Warning")
			formatted = format("Feature.UniversalFeatureRestrictions.AbuseVector.Voice.DialogTitle.Nudge.Warning")
			text = "SendFeedback"
		elseif FStringProactiveVoiceNudgeCopyVariant == "VariantB" then
			formatted2 = format("Feature.UniversalFeatureRestrictions.AbuseVector.Voice.DialogBody.Nudge.RememberRules")
			formatted = format("Feature.UniversalFeatureRestrictions.AbuseVector.Voice.DialogTitle.Nudge.RememberRules")
			text = "SendFeedback"
		else
			formatted2 = format("Feature.UniversalFeatureRestrictions.Generic.DialogBody.Nudge")
			formatted = format("Feature.UniversalFeatureRestrictions.Generic.DialogTitleV2.Nudge", {
				abuseVector = format("Feature.UniversalFeatureRestrictions.AbuseVector.Lowercase.LabelName.Voice"),
			})
		end
	elseif not settings.bannedUntil then
		punishmentTypeDescription = "ban"
		formatted2 = format("Feature.UniversalFeatureRestrictions.Generic.DialogBody.Banned")
		formatted = format("Feature.UniversalFeatureRestrictions.Generic.DialogTitle.Banned", {
			abuseVector = format("Feature.UniversalFeatureRestrictions.AbuseVector.Lowercase.LabelName.Voice"),
		})
	else
		local v = (settings.bannedUntil.Seconds - data.now) / 60
		local number = math.max(1, math.ceil(v))

		punishmentTypeDescription = "timeout"

		if
			settings.banReason == Constants.BAN_REASON.NUDGE_V3
			and FStringProactiveVoiceTimeoutCopyVariant == "VariantA"
		then
			formatted2 = format("Feature.UniversalFeatureRestrictions.AbuseVector.Voice.DialogBody.Suspended")
			if number == 1 then
				formatted = format("Feature.UniversalFeatureRestrictions.AbuseVector.Voice.DialogTitle.Suspended.Minute")
			else
				formatted = format(
					"Feature.UniversalFeatureRestrictions.AbuseVector.Voice.DialogTitle.Suspended.Minutes",
					{ number = number }
				)
			end
			text = "SendFeedback"
		else
			formatted2 = format("Feature.UniversalFeatureRestrictions.Generic.DialogBody.Suspended")
			formatted = format(
				number == 1 and "Feature.UniversalFeatureRestrictions.Generic.DialogTitleV2.Suspended.Minute"
					or "Feature.UniversalFeatureRestrictions.Generic.DialogTitleV2.Suspended.Minutes",
				{
					abuseVector = format("Feature.UniversalFeatureRestrictions.AbuseVector.LabelName.Voice"),
					number = number,
				}
			)
		end
		endDate = DateTime.fromUnixTimestamp(settings.bannedUntil.Seconds):ToIsoDate()
	end

	return {
		punishmentId = 0,
		punishedUserId = data.userId,
		interventionId = "",
		messageToUser = "",
		title = formatted,
		body = formatted2,
		punishmentTypeDescription = punishmentTypeDescription,
		acknowledgeable = false,
		beginDate = "",

		endDate = endDate,
		badUtterances = {},
		context = {},
		verificationCategory = "",
		consequenceTransparencyMessage = "",
		showAppealsProcessLink = false,
		isForeshadowingConsequenceEnabled = false,
		showUGCAvatarGuidelinesLink = false,
		labelTranslationKey = "",
	}, text
end

return buildLegacyVoiceRestrictionDetail