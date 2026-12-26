local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")

local GetHumanoidDescription = require(parent.GetHumanoidDescription)
local Promise = require(parent.Promise)

local AbuseSheetFlowTypes = require(GenericAbuseReporting.BeduiV2.Hooks.AbuseSheetFlow.AbuseSheetFlowTypes)
local appendReportAnythingTags = require(GenericAbuseReporting.BeduiV2.Utils.appendReportAnythingTags)

local FFlagEnableChatReportingTextChannelTag = require(parent.SharedFlags).FFlagEnableChatReportingTextChannelTag
local GetFFlagGetHumanoidDescriptionUpdatesV2E = require(parent.SharedFlags).GetFFlagGetHumanoidDescriptionUpdatesV2E
local FFlagAbuseReportForwardCustomTagFields = require(GenericAbuseReporting.Flags.FFlagAbuseReportForwardCustomTagFields)

local FFlagGenericAbuseReportingAvatarHumanoidDescription = require(GenericAbuseReporting.Flags.FFlagGenericAbuseReportingAvatarHumanoidDescription)

local appendReportAnythingTags2 = appendReportAnythingTags.appendReportAnythingTags
local getHumanoidDescription = GetHumanoidDescription.getHumanoidDescription

local function tag(data: string?)
	if not data then
		return nil
	end
	return { valueList = { { data = data } } }
end

local function isAllCapsKey(text: string): boolean -- 1 equivalent call inferred from this helper
	return typeof(text) == "string" and string.match(text, "^[A-Z_][A-Z0-9_]*$") ~= nil
end

local function appendCustomTagFields(tags, p)
	local custom = p.data.custom
	if not custom then
		return
	end
	for k, value in pairs(custom) do
		if isAllCapsKey(k) then -- inferred equivalent call
			local typeName = typeof(value)
			if typeName == "string" or typeName == "number" or typeName == "boolean" then
				tags[k] = tag(tostring(value))
			end
		end
	end
end

local function buildVoiceReport(p, data): string
	local valueList = {}
	if data then
		for _, sortedPlayerListUserId in ipairs(data.sortedPlayerListUserIds) do
			table.insert(valueList, { data = tostring(sortedPlayerListUserId) })
		end
	end

	local localPlayer = Players.LocalPlayer
	local tags = {
		ENTRY_POINT = tag("in-experience"),
		SUBMITTER_USER_ID = tag(tostring(localPlayer and localPlayer.UserId or 0)),
		REPORT_TARGET_USER_ID = tag(p.data.targetIdStr),
		REPORTED_ABUSE_CATEGORY = tag(p.data.category),
		REPORTER_COMMENT = tag(p.data.comment or ""),
		IS_PLACE_VOICE_ENABLED = tag("true"),
		VOICE_USER_IDS_FROM_CLIENT = { valueList = valueList },
		IN_EXP_MENU_OPENED_UNIX_MILLI = tag(tostring(data and data.menuOpenedUnixMilli or 0)),
		VOICE_CHANNEL_ID = tag(data and data.channelId or ""),
		VOICE_USER_COUNT = tag(tostring(data and data.voiceUserCount or 0)),
		VOICE_IMPACTED_USER_COUNT = tag(tostring(data and data.voiceImpactedUserCount or 0)),
		REPORTED_ABUSE_VECTOR = tag(p.data.abuseVector),
	}
	if FFlagAbuseReportForwardCustomTagFields then
		appendCustomTagFields(tags, p)
	end
	return HttpService:JSONEncode({ tags = tags })
end

local function buildChatReport(p, p2)
	local localPlayer = Players.LocalPlayer
	local messageId = p2.targetMessages and p2.targetMessages[1] and p2.targetMessages[1].messageId or ""

	local presetId = p2.targetMessages and p2.targetMessages[1] and p2.targetMessages[1].presetId or nil

	local presetChatVersion = p2.targetMessages and p2.targetMessages[1] and p2.targetMessages[1].presetChatVersion
		or nil

	local chatReport = {
		tags = {
			ENTRY_POINT = tag("in-experience"),
			SUBMITTER_USER_ID = tag(tostring(localPlayer and localPlayer.UserId or 0)),
			REPORT_TARGET_USER_ID = tag(p.data.targetIdStr),
			REPORTED_ABUSE_CATEGORY = tag(p.data.category),
			REPORTER_COMMENT = tag(p.data.comment or ""),
			REPORTED_ABUSE_VECTOR = tag(p.data.abuseVector),
			REPORT_TARGET_MESSAGE_ID = tag(messageId),
			PRESET_ID = tag(presetId),
			PRESET_CHAT_VERSION = tag(presetChatVersion),
			VARIANT = tag("IGM_CLRv2"),
		},
	}
	if FFlagEnableChatReportingTextChannelTag then
		local channel = p2.targetMessages and p2.targetMessages[1] and p2.targetMessages[1].channel

		local name = if channel then channel.Name else "RBXGlobal"
		chatReport.tags.IN_GAME_CHAT_TEXT_CHANNEL = tag(name)
	end

	if FFlagAbuseReportForwardCustomTagFields then
		appendCustomTagFields(chatReport.tags, p)
	end
	return chatReport
end

local function getTargetHumanoidDescription(targetIdStr: number, p) -- 1 equivalent call inferred from this helper
	if GetFFlagGetHumanoidDescriptionUpdatesV2E() and p then
		local identifiedAvatars = p.identificationResults.identifiedAvatars
		local identifiedAvatar = identifiedAvatars[targetIdStr]
		if
			identifiedAvatar
			and identifiedAvatar.humanoidDescription
			and identifiedAvatar.humanoidDescriptionStatus == "OK"
		then
			return identifiedAvatar.humanoidDescription, identifiedAvatar.humanoidDescriptionStatus
		end
	end
	return getHumanoidDescription(targetIdStr)
end

local function buildAvatarReport(p, p2)
	local localPlayer = Players.LocalPlayer
	local tags = {
		ENTRY_POINT = tag("in-experience"),
		SUBMITTER_USER_ID = tag(tostring(localPlayer and localPlayer.UserId or 0)),
		REPORT_TARGET_USER_ID = tag(p.data.targetIdStr),
		REPORTED_ABUSE_CATEGORY = tag(p.data.category),
		REPORTER_COMMENT = tag(p.data.comment or ""),
		REPORTED_ABUSE_VECTOR = tag(p.data.abuseVector),
	}
	appendReportAnythingTags2(tags, p2)
	local targetIdStr = tonumber(p.data.targetIdStr)
	if FFlagGenericAbuseReportingAvatarHumanoidDescription and targetIdStr then
		local targetHumanoidDescription, data = getTargetHumanoidDescription(targetIdStr, p2) -- inferred equivalent call
		tags.REPORT_TARGET_HUMANOID_DESCRIPTION = tag(HttpService:JSONEncode(targetHumanoidDescription))
		tags.REPORT_TARGET_HUMANOID_DESCRIPTION_STATUS = tag(data)
	end
	if FFlagAbuseReportForwardCustomTagFields then
		appendCustomTagFields(tags, p)
	end
	return { tags = tags }
end

local function buildPlaceReport(p, p2): string
	local localPlayer = Players.LocalPlayer
	local tags = {
		ENTRY_POINT = tag("in-experience"),
		SUBMITTER_USER_ID = tag(tostring(localPlayer and localPlayer.UserId or 0)),
		PLACE_ID = tag(tostring(game.PlaceId)),
		REPORTED_ABUSE_CATEGORY = tag(p.data.category),
		REPORTER_COMMENT = tag(p.data.comment or ""),
		REPORTED_ABUSE_VECTOR = tag(p.data.abuseVector),
	}
	appendReportAnythingTags2(tags, p2)
	if FFlagAbuseReportForwardCustomTagFields then
		appendCustomTagFields(tags, p)
	end
	return HttpService:JSONEncode({ tags = tags })
end

local function submitVoiceReport(p, data)
	local voiceReport = buildVoiceReport(p, data)
	return Promise.try(function()
		Players:ReportAbuseV3(Players.LocalPlayer, voiceReport)
		return { responseBody = {} }
	end)
end

local function submitChatReport(p, p2)
	local chatReport = buildChatReport(p, p2)
	return Promise.try(function()
		Players:ReportChatAbuse(p2.eligibleMessages, p2.targetMessages, chatReport)
		return { responseBody = {} }
	end)
end

local function submitChatReportWithoutMessage(p)
	return Promise.try(function()
		local targetIdStr = tonumber(p.data.targetIdStr)
		Players:ReportAbuse(
			targetIdStr and Players:GetPlayerByUserId(targetIdStr),
			p.data.category,
			p.data.comment or ""
		)
		return { responseBody = {} }
	end)
end

local function submitAvatarReport(p, p2)
	if FFlagGenericAbuseReportingAvatarHumanoidDescription then
		return Promise.try(function()
			local avatarReport = buildAvatarReport(p, p2)
			Players:ReportAvatarAbuse(tonumber(p.data.targetIdStr), avatarReport)
			return { responseBody = {} }
		end)
	end
	local avatarReport = buildAvatarReport(p, p2)
	return Promise.try(function()
		Players:ReportAvatarAbuse(tonumber(p.data.targetIdStr), avatarReport)
		return { responseBody = {} }
	end)
end

local function submitPlaceReport(a, b)
	local placeReport = buildPlaceReport(a, b)
	return Promise.try(function()
		Players:ReportAbuseV3(Players.LocalPlayer, placeReport)
		return { responseBody = {} }
	end)
end

return {
	submitVoiceReport = submitVoiceReport,
	submitChatReport = submitChatReport,
	submitChatReportWithoutMessage = submitChatReportWithoutMessage,
	submitAvatarReport = submitAvatarReport,
	submitPlaceReport = submitPlaceReport,
	buildVoiceReport = buildVoiceReport,
	buildChatReport = buildChatReport,
	buildAvatarReport = buildAvatarReport,
	buildPlaceReport = buildPlaceReport,
}