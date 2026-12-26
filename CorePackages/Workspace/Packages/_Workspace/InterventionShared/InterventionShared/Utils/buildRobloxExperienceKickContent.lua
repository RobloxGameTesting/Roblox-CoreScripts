local InterventionShared = script:FindFirstAncestor("InterventionShared")
local parent = InterventionShared.Parent

local AbuseVector = require(parent.UniversalFeatureRestrictions.AbuseVector)

local list = {
	{
		unitInSeconds = 86400,
		singularKey = "Feature.UniversalFeatureRestrictions.AbuseVector.RobloxKick.DialogTitle.Suspended.Day",
		pluralKey = "Feature.UniversalFeatureRestrictions.AbuseVector.RobloxKick.DialogTitle.Suspended.Days",
	},
	{
		unitInSeconds = 3600,
		singularKey = "Feature.UniversalFeatureRestrictions.AbuseVector.RobloxKick.DialogTitle.Suspended.Hour",
		pluralKey = "Feature.UniversalFeatureRestrictions.AbuseVector.RobloxKick.DialogTitle.Suspended.Hours",
	},
	{
		unitInSeconds = 60,
		singularKey = "Feature.UniversalFeatureRestrictions.AbuseVector.RobloxKick.DialogTitle.Suspended.Minute",
		pluralKey = "Feature.UniversalFeatureRestrictions.AbuseVector.RobloxKick.DialogTitle.Suspended.Minutes",
	},
}

local function parseErrorDetails(options)
	if options == nil then
		return {
			beginTimestamp = "",
			endTimestamp = "",
			labelTranslationKey = "",
			durationSeconds = nil,
		}
	end

	return {
		beginTimestamp = options.beginTimestamp or "",
		endTimestamp = options.endTimestamp or "",
		labelTranslationKey = options.labelTranslationKey or "",
		durationSeconds = tonumber(options.durationSeconds),
	}
end

local function buildModerationDetail(messageToUser: string, errorDetails)
	return {
		messageToUser = messageToUser,
		beginDate = errorDetails.beginTimestamp,
		endDate = errorDetails.endTimestamp,
		duration = errorDetails.durationSeconds,
		labelTranslationKey = errorDetails.labelTranslationKey,
		interventionId = "",
		punishedUserId = 0,
		punishmentId = 0,
		punishmentTypeDescription = "",

		badUtterances = {},
		context = {},
		verificationCategory = "",
		consequenceTransparencyMessage = "",
		showAppealsProcessLink = false,
		isForeshadowingConsequenceEnabled = false,
		violation = nil,
		acknowledgeable = false,
		showUGCAvatarGuidelinesLink = false,
	}
end

local function pickTitleAndBody(callback, durationSeconds: number?)
	if durationSeconds == nil or durationSeconds <= 0 then
		return {
			title = callback("Feature.UniversalFeatureRestrictions.AbuseVector.RobloxKick.DialogTitle.Banned"),
			body = callback("Feature.UniversalFeatureRestrictions.AbuseVector.RobloxKick.DialogBody.Banned"),
		}
	end

	for _, item in list do
		if item.unitInSeconds <= durationSeconds then
			local number = math.ceil(durationSeconds / item.unitInSeconds)

			local key = if number == 1 then item.singularKey else item.pluralKey

			return {
				title = callback(key, { number = number }),
				body = callback("Feature.UniversalFeatureRestrictions.AbuseVector.RobloxKick.DialogBody.Suspended"),
			}
		end
	end

	return {
		title = callback(list[3].singularKey, { number = 1 }),
		body = callback("Feature.UniversalFeatureRestrictions.AbuseVector.RobloxKick.DialogBody.Suspended"),
	}
end

local function buildRobloxExperienceKickContent(messageToUser: string, options, callback)
	local errorDetails = parseErrorDetails(options)
	local moderationDetail = buildModerationDetail(messageToUser, errorDetails)
	local titleAndBody = pickTitleAndBody(callback, errorDetails.durationSeconds)

	return {
		abuseVector = AbuseVector.RobloxExperienceKick,
		moderationDetail = moderationDetail,
		options = {
			titleOverride = titleAndBody.title,
			bodyOverride = titleAndBody.body,
		},
	}
end

return buildRobloxExperienceKickContent