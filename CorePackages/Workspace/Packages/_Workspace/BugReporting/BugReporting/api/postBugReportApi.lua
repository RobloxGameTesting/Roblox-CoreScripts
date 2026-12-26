local BugReporting = script:FindFirstAncestor("BugReporting")
local parent = BugReporting.Parent

local mutedError = require(parent.Loggers).mutedError
local Promise = require(parent.Promise)
local t = require(parent.t)
local tutils = require(parent.tutils)
local Http = require(parent.Http)
local Url = Http.Url
local StatusCodes = Http.StatusCodes
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local isInAppFeedbackAbuseReportEnabled = require(script.Parent.Parent.isInAppFeedbackAbuseReportEnabled)
local formatBugReportContent = require(script.Parent.formatBugReportContent)
local SharedConstants = require(script.Parent.Parent.SharedConstants)
local BugReporterTypes = require(script.Parent.Parent.BugReporterTypes)
local BugReporterErrorType = BugReporterTypes.BugReporterErrorType

local defineFastInt = game:DefineFastInt("InAppBugReporterMaxTitleLength", 100)
local FFlagInAppBugReporterReportMenuEntry = require(parent.SharedFlags).FFlagInAppBugReporterReportMenuEntry

local systemInfo = t.interface({
	manufacturer = t.string,
	deviceName = t.string,
	baseOs = t.string,
	systemVersion = t.string,
	appVersion = t.string,
	networkType = t.string,
})

local additionalInfo = t.strictInterface({
	screen = t.string,
	locale = t.string,
	clientChannel = t.string,
	coreScriptVersion = t.string,
})

local strictInterface = t.strictInterface({
	userId = t.number,
	userDisplayName = t.string,
	screenshotId = t.string,
	description = t.string,
	logUrl = t.string,
	systemInfo = systemInfo,
	additionalInfo = additionalInfo,
})

local interface = t.interface({
	responseBody = t.strictInterface({
		issue = t.interface({ id = t.string }),
	}),
	responseCode = t.number,
})

local urlBuilder = UrlBuilder.new({
	base = Url.APIS_URL,
	path = "feedback/v1/issues",
})

return function(callback, p)
	local success, result = strictInterface(p)
	local defineFastInt2 = defineFastInt

	if not _G.__TEST_SUITE_PACKAGE__ and not _G.__TESTEZ_RUNNING_TEST__ and not success then
		mutedError(result)
	end

	local result2 = formatBugReportContent(p, defineFastInt2)

	local postBody = {
		channel = if FFlagInAppBugReporterReportMenuEntry and isInAppFeedbackAbuseReportEnabled()
			then SharedConstants.WASM_ISSUE_CHANNEL
			else SharedConstants.ISSUE_CHANNEL,
		title = result2.title,
		description = result2.description,
		attachmentUniformResourceNames = if FFlagInAppBugReporterReportMenuEntry and p.screenshotId == ""
			then {}
			else { `{SharedConstants.SCREENSHOT_URN_PREFIX}:{p.screenshotId}` },
	}

	local result3 = urlBuilder()

	return callback(result3, "POST", { postBody = postBody }):andThen(function(p)
		if p.responseCode ~= StatusCodes.OK then
			return Promise.reject({
				type = BugReporterErrorType.UnexpectedResponseCode,
				message = `Unexpected response code: {p.responseCode}`,
			})
		end

		local success, result = interface(p)
		if not success then
			return Promise.reject({
				type = BugReporterErrorType.UnexpectedResponseBody,
				message = `Unexpected response body: {result} \n{tutils.toString(p.responseBody)}`,
			})
		end

		return Promise.resolve(p.responseBody)
	end, function(err)
		return Promise.reject({
			type = BugReporterErrorType.FailedToUploadBugReport,
			message = `Request failure {err.StatusCode} {err.StatusMessage}`,
		})
	end)
end