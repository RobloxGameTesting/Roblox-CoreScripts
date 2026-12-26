local AbuseReportMenu = script:FindFirstAncestor("AbuseReportMenu")
local Constants = require(AbuseReportMenu.Components.Constants)
local ReportSuccessToast = Constants.ReportSuccessToast
local PlayerAbuseTypes = Constants.PlayerAbuseTypes

local function getToastMessageFromAbuseReason(text: string, flag: boolean?)
	local toastMessage = ReportSuccessToast.ChatGeneric

	if text == PlayerAbuseTypes.Cheating then
		toastMessage = ReportSuccessToast.Cheating
	elseif text == PlayerAbuseTypes.Username then
		toastMessage = ReportSuccessToast.BadUserName
	elseif text == PlayerAbuseTypes.Links or text == Constants.InappropriateContentAbuseReason then
		toastMessage = ReportSuccessToast.Place
	end

	if flag then
		toastMessage = ReportSuccessToast.ReportAnythingGeneric
	end

	return toastMessage
end

return getToastMessageFromAbuseReason