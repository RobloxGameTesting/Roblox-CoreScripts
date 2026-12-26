local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local Promise = require(parent.Promise)
local React = require(parent.React)

local AbuseSheetFlowTypes = require(GenericAbuseReporting.BeduiV2.Hooks.AbuseSheetFlow.AbuseSheetFlowTypes)
local computeImpactedUserCount = require(GenericAbuseReporting.BeduiV2.Utils.computeImpactedUserCount)
local LoaderContext = require(GenericAbuseReporting.BeduiV2.Loaders.LoaderContext)
local reportHelper = require(GenericAbuseReporting.BeduiV2.Utils.reportHelper)
local useVoiceSnapshot = require(GenericAbuseReporting.BeduiV2.Hooks.Enrichment.useVoiceSnapshot).useVoiceSnapshot

local appendReportAnythingTags = require(GenericAbuseReporting.BeduiV2.Utils.appendReportAnythingTags)

local submitVoiceReport = reportHelper.submitVoiceReport
local submitChatReport = reportHelper.submitChatReport
local submitChatReportWithoutMessage = reportHelper.submitChatReportWithoutMessage
local submitAvatarReport = reportHelper.submitAvatarReport
local submitPlaceReport = reportHelper.submitPlaceReport

local function useInExpCustomSubmit(data)
	local voiceSnapshot = useVoiceSnapshot(data.voiceChatServiceManager)

	return React.useCallback(
		function(p)
			if not p.endpoint then
				error("SubmissionConfig must have an endpoint")
			end

			if p.endpoint == "voice" then
				local current = voiceSnapshot.current
				local v = {
					sortedPlayerListUserIds = current.sortedPlayerListUserIds,
					channelId = current.channelId,
					voiceUserCount = current.voiceUserCount,
					voiceImpactedUserCount = computeImpactedUserCount(
						data.voiceChatServiceManager,
						p.data.targetIdStr
					),
					menuOpenedUnixMilli = data.menuOpenTimeRef.current,
				}
				return submitVoiceReport(p, v)
			end

			if p.endpoint == "chat" then
				local inExpChatMessagesLoader = data.inExpChatMessagesLoader
				if not inExpChatMessagesLoader then
					return Promise.reject("inExpChatMessagesLoader is required for chat reports")
				end

				local textChatMessageId = p.data.custom and p.data.custom.textChatMessageId

				if textChatMessageId == "__MSG_NOT_SHOWN_ID" then
					return submitChatReportWithoutMessage(p)
				end

				return inExpChatMessagesLoader.fetch({}):andThen(function(options)
					local eligibleMessages = {}
					local targetMessages = {}
					for _, option in ipairs(options or {}) do
						for _, item in ipairs(option.items or {}) do
							table.insert(eligibleMessages, { channel = item.meta.textChannel, messageId = item.id })
							if item.id == textChatMessageId then
								table.insert(targetMessages, {
									channel = item.meta.textChannel,
									messageId = item.id,
									presetId = item.meta.presetId,
									presetChatVersion = item.meta.presetChatVersion,
								})
							end
						end
					end
					return submitChatReport(p, {
						eligibleMessages = eligibleMessages,
						targetMessages = targetMessages,
					})
				end)
			elseif p.endpoint == "avatar" then
				return submitAvatarReport(
					p,
					data.reportAnythingSnapshotRef and data.reportAnythingSnapshotRef.current
				)
			elseif p.endpoint == "place" then
				return submitPlaceReport(
					p,
					data.reportAnythingSnapshotRef and data.reportAnythingSnapshotRef.current
				)
			end

			return Promise.reject("Unknown in-experience submission endpoint: " .. tostring(p.endpoint))
		end,
		{
			data.voiceChatServiceManager,
			data.inExpChatMessagesLoader,
			data.menuOpenTimeRef,
			data.reportAnythingSnapshotRef,
		}
	)
end

local function useInExpClientActionHandlers(data)
	local voiceSnapshot = useVoiceSnapshot(data.voiceChatServiceManager)

	local voice = React.useCallback(
		function(p)
			local current = voiceSnapshot.current
			local v = {
				sortedPlayerListUserIds = current.sortedPlayerListUserIds,
				channelId = current.channelId,
				voiceUserCount = current.voiceUserCount,
				voiceImpactedUserCount = computeImpactedUserCount(
					data.voiceChatServiceManager,
					p.data.targetIdStr
				),
				menuOpenedUnixMilli = data.menuOpenTimeRef.current,
			}
			return submitVoiceReport(p, v)
		end,
		{
			data.voiceChatServiceManager,
			data.menuOpenTimeRef,
		}
	)

	local chat = React.useCallback(function(p)
		local inExpChatMessagesLoader = data.inExpChatMessagesLoader
		if not inExpChatMessagesLoader then
			return Promise.reject("inExpChatMessagesLoader is required for chat reports")
		end

		local textChatMessageId = p.data.custom and p.data.custom.textChatMessageId

		if textChatMessageId == "__MSG_NOT_SHOWN_ID" then
			return submitChatReportWithoutMessage(p)
		end

		return inExpChatMessagesLoader.fetch({}):andThen(function(options)
			local eligibleMessages = {}
			local targetMessages = {}
			for _, option in ipairs(options or {}) do
				for _, item in ipairs(option.items or {}) do
					table.insert(eligibleMessages, { channel = item.meta.textChannel, messageId = item.id })
					if item.id == textChatMessageId then
						table.insert(targetMessages, {
							channel = item.meta.textChannel,
							messageId = item.id,
							presetId = item.meta.presetId,
							presetChatVersion = item.meta.presetChatVersion,
						})
					end
				end
			end
			return submitChatReport(p, {
				eligibleMessages = eligibleMessages,
				targetMessages = targetMessages,
			})
		end)
	end, { data.inExpChatMessagesLoader })

	local avatar = React.useCallback(function(p)
		return submitAvatarReport(
			p,
			data.reportAnythingSnapshotRef and data.reportAnythingSnapshotRef.current
		)
	end, { data.reportAnythingSnapshotRef })

	local place = React.useCallback(function(p)
		return submitPlaceReport(
			p,
			data.reportAnythingSnapshotRef and data.reportAnythingSnapshotRef.current
		)
	end, { data.reportAnythingSnapshotRef })

	local legacyChat = React.useCallback(function(p)
		return submitChatReportWithoutMessage(p)
	end, {})

	local inAppBugReport = React.useCallback(function(_)
		local openInAppBugReport = data.openInAppBugReport
		if not openInAppBugReport then
			return Promise.reject("openInAppBugReport is required for in-app bug reports")
		end
		openInAppBugReport()
		return Promise.resolve({ responseBody = {} })
	end, { data.openInAppBugReport })

	local result = React.useMemo(function()
		return {
			voice = voice,
			chat = chat,
			avatar = avatar,
			place = place,
			legacyChat = legacyChat,
			inAppBugReport = inAppBugReport,
		}
	end, { voice, chat, avatar, place, legacyChat, inAppBugReport })

	return result
end

return {
	useInExpCustomSubmit = useInExpCustomSubmit,
	useInExpClientActionHandlers = useInExpClientActionHandlers,
	REPORT_MESSAGE_NOT_SHOWN_ITEM_ID = "__MSG_NOT_SHOWN_ID",
}