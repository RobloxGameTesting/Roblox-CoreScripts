local BugReporting = script:FindFirstAncestor("BugReporting")
local parent = BugReporting.Parent

local Dash = require(parent.Dash)
local React = require(parent.React)
local ScreenshotManager = require(parent.TnSScreenshot).ScreenshotManager
local AppCommonLib = require(parent.AppCommonLib)
local reportDeviceLogs = require(parent.LogReporting).reportDeviceLogs
local mutedError = require(parent.Loggers).mutedError
local BugReporterInExpBackdrop = require(script.Parent.BugReporterInExpBackdrop)
local BugReporterModalContainer = require(script.Parent.BugReporterModalContainer)
local BugReporterTypes = require(script.Parent.BugReporterTypes)
local BugReporterCounterName = BugReporterTypes.BugReporterCounterName
local postBugReportApi = require(script.Parent.api.postBugReportApi)
local SharedConstants = require(script.Parent.SharedConstants)
local FFlagBugReporterInExpShowBeforeScreenshot = require(script.Parent.Flags.FFlagBugReporterInExpShowBeforeScreenshot)

local dependencies = require(script.Parent.dependencies)

local defineFastFlag = game:DefineFastFlag("BugReportOmitDeviceLogUserId", false)

local guiService = dependencies.guiService
local runService = dependencies.runService
local userInputService = dependencies.userInputService

local function isVoiceEnabled(voiceChatService, userId: number) -- 1 equivalent call inferred from this helper
	local success, result = pcall(function()
		if userId then
			return voiceChatService:IsVoiceEnabledForUserIdAsync(userId)
		end
		return false
	end)

	return success and result
end

local function safeReportDeviceLogs(logReporterService, userId: number, placeId: number, voiceEnabled: boolean) -- 1 equivalent call inferred from this helper
	local success, result = pcall(function()
		local reportDeviceLogs2
		if defineFastFlag then
			reportDeviceLogs2 = reportDeviceLogs(logReporterService, userId, placeId, voiceEnabled, {
				omitUserId = true,
			})
		else
			reportDeviceLogs2 = reportDeviceLogs(logReporterService, userId, placeId, voiceEnabled)
		end
		return reportDeviceLogs2.url
	end)

	if not success then
		mutedError(`Failed to report device logs: {result}`)
	end

	return success and result or ""
end

local function BugReporterInExpContainer(props)
	local state, setState = React.useState(nil)

	local onClose = props.onClose

	React.useEffect(function()
		local logger = dependencies.makeLogger(dependencies.loggingProtocol, "reportMenu")
		local signal = AppCommonLib.Signal.new()
		local flag = true

		logger.reportCounter(BugReporterCounterName.ReportInitiated)

		local result = ScreenshotManager:TakeScreenshotWithCallback(function(screenshotRemoteId: string)
			logger.reportCounter(BugReporterCounterName.ScreenshotUploaded, { screenshotRemoteId = screenshotRemoteId })
			signal:fire(screenshotRemoteId)
		end, function(screenshotLocalId: string)
			logger.reportCounter(BugReporterCounterName.ScreenshotCaptured, { screenshotLocalId = screenshotLocalId })
			if flag then
				setState({
					logger = logger,
					screenshotLocalId = screenshotLocalId,
					onScreenshotUploaded = signal,
				})
			end
		end, SharedConstants.SCREENSHOT_BUCKET)

		if not result then
			onClose()
		end

		local heartbeatConnection
		if FFlagBugReporterInExpShowBeforeScreenshot and result then
			local count = 2
			heartbeatConnection = runService.Heartbeat:Connect(function()
				count -= 1
				if count > 0 then
					return
				end
				if heartbeatConnection then
					heartbeatConnection:Disconnect()
					heartbeatConnection = nil
				end
				if flag then
					setState(function(p)
						return p or {
							logger = logger,
							screenshotLocalId = "",
							onScreenshotUploaded = signal,
						}
					end)
				end
			end)
		end

		return function()
			flag = false
			if heartbeatConnection then
				heartbeatConnection:Disconnect()
			end
		end
	end, {})

	local onReportComplete = props.onReportComplete
	local onSubmitBugReport = React.useCallback(
		function(data, p)
			local localPlayer = dependencies.localPlayer
			local userId = localPlayer and localPlayer.UserId or 0
			local displayName = localPlayer and localPlayer.DisplayName or ""

			local logUrl = safeReportDeviceLogs( -- inferred equivalent call
				dependencies.logReporterService,
				userId,
				dependencies.getPlaceId(),
				isVoiceEnabled(dependencies.voiceChatService, userId) -- inferred equivalent call
			)

			data.reportCounter(BugReporterCounterName.ReportSubmitted)
			data.reportMilestone(BugReporterCounterName.ReportSubmitted, {
				screen = p.additionalInfo.screen,
			})

			postBugReportApi(
				dependencies.networking,
				Dash.join(p, {
					userId = userId,
					userDisplayName = displayName,
					logUrl = logUrl,
				})
			)
				:andThen(function(p)
					data.reportCounter(BugReporterCounterName.ReportSucceeded)
					data.reportMilestone(BugReporterCounterName.ReportSucceeded, { issueId = p.issue.id })
					onReportComplete(true)
				end)
				:catch(function(err)
					data.reportError(err.type, {
						screen = p.additionalInfo.screen,
						message = err.message,
					})
					onReportComplete(false)
				end)
		end,
		{ onReportComplete }
	)

	if state == nil then
		return nil
	end

	return React.createElement(BugReporterInExpBackdrop, nil, {
		Modal = React.createElement(BugReporterModalContainer, {
			guiService = guiService,
			runService = runService,
			userInputService = userInputService,
			systemInfoProtocol = dependencies.systemInfoProtocol,
			screenshotLocalId = state.screenshotLocalId,
			onScreenshotUploaded = state.onScreenshotUploaded,
			onSubmitBugReport = onSubmitBugReport,
			logger = state.logger,
			onDismiss = onClose,
			screen = "InExperienceReportMenu",
		}),
	})
end

return BugReporterInExpContainer