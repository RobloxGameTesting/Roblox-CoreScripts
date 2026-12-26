local CoreGui = game:GetService("CoreGui")
local HttpRbxApiService = game:GetService("HttpRbxApiService")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local Players = game:GetService("Players")
local CorePackages = game:GetService("CorePackages")
local RunService = game:GetService("RunService")

local Dash = require(CorePackages.Packages.Dash)

local default = require(RobloxGui.Modules.VoiceChat.VoiceChatServiceManager).default
local createVoiceAbuseReportRequest = require(RobloxGui.Modules.VoiceChat.createVoiceAbuseReportRequest)
local Url = require(CorePackages.Workspace.Packages.CoreScriptsCommon).Url

local Package = script.Parent.Parent
local Constants = require(Package.Resources.Constants)
local SendAnalytics = require(Package.Utility.SendAnalytics)
local SessionUtility = require(Package.Utility.SessionUtility)

function sendAnalytics(reportType: string, reportedEntityId: number, reason: string, abuseVector: string?)
	SendAnalytics(reportType, Constants.Analytics.ReportSubmittedName, {
		reportType = reportType,
		reportedEntityId = tostring(reportedEntityId),
		reportSource = Constants.Analytics.ReportSourceInGame,
		reason = reason,
		abuseVector = abuseVector,
	})
end

function getAbuseVectorFromReportCategory(reportCategory: string): string
	if reportCategory == Constants.Category.Voice then
		return "voice"
	elseif reportCategory == Constants.Category.Text then
		return "chat"
	end
	return "other"
end

function submitUserAbuseReport(data, callback)
	local isVoice = data.reportCategory == Constants.Category.Voice
	local localPlayer = Players.LocalPlayer
	if localPlayer then
		pcall(function()
			coroutine.wrap(function()
				local abuseVector = getAbuseVectorFromReportCategory(data.reportCategory)

				if isVoice then
					local voiceAbuseReportRequest = createVoiceAbuseReportRequest(Players, default, {
						localUserId = localPlayer.UserId,
						abuserUserId = data.abusingPlayer.UserId,
						abuseComment = data.comment,
						abuseReason = data.reason,
						inExpMenuOpenedUnixMilli = math.floor(data.beginningTimestamp * 1000),
						sortedPlayerListUserIds = data.sortedUserIds,
						abuseVector = abuseVector,
					})

					if game:GetEngineFeature("AbuseReportV3") then
						Players:ReportAbuseV3(localPlayer, voiceAbuseReportRequest)
					else
						HttpRbxApiService:PostAsyncFullUrl(
							Url.APIS_URL .. "/abuse-reporting/v2/abuse-report",
							voiceAbuseReportRequest
						)
					end
				else
					Players:ReportAbuse(data.abusingPlayer, data.reason, data.comment)
				end

				sendAnalytics(Constants.Analytics.ReportTypeUser, data.abusingPlayer.UserId, data.reason, abuseVector)
				SessionUtility.endAbuseReportSession()

				if callback then
					callback()
				end
			end)()
		end)
	end
end

function submitPlaceAbuseReport(data, callback)
	if data.placeName ~= "" then
		coroutine.wrap(function()
			if not RunService:IsStudio() then
				local text = string.format(
					"User Report: \n    %s \nPlace Title: \n    %s \nPlaceId: \n    %s \nPlace Description: \n    %s \n",
					data.comment,
					data.placeName,
					tostring(data.placeId),
					data.placeDescription
				)

				Players:ReportAbuse(nil, data.reason, text)
			end

			sendAnalytics(Constants.Analytics.ReportTypeGame, data.placeId, data.reason)
			SessionUtility.endAbuseReportSession()

			if callback then
				callback()
			end
		end)()
	end
end

return {
	submitUserAbuseReport = submitUserAbuseReport,
	submitPlaceAbuseReport = submitPlaceAbuseReport,
}