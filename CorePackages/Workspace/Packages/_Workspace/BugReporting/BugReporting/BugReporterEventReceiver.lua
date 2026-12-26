local BugReporting = script:FindFirstAncestor("BugReporting")
local parent = BugReporting.Parent

local Dash = require(parent.Dash)
local React = require(parent.React)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useUserExperiment = require(parent.RoactAppExperiment).useUserExperiment
local AppUserLayers = require(parent.ExperimentLayers).AppUserLayers
local CentralOverlayType = require(parent.RobloxAppEnums).CentralOverlayType
local setCentralOverlay = require(parent.CentralOverlay).Actions.SetCentralOverlay
local ScreenshotManager = require(parent.TnSScreenshot).ScreenshotManager
local Signal = require(parent.AppCommonLib).Signal
local SystemInfoProtocol = require(parent.SystemInfoProtocol)
local setCurrentToastMessage = require(parent.ToastRodux).Actions.SetCurrentToastMessage
local reportDeviceLogs = require(parent.LogReporting).reportDeviceLogs
local mutedError = require(parent.Loggers).mutedError
local BugReporterTypes = require(script.Parent.BugReporterTypes)
local BugReporterCounterName = BugReporterTypes.BugReporterCounterName
local postBugReportApi = require(script.Parent.api.postBugReportApi)
local SharedConstants = require(script.Parent.SharedConstants)

local dependencies = require(script.Parent.dependencies)
local bugReporterService = dependencies.bugReporterService
local guiService = dependencies.guiService
local loggingProtocol = dependencies.loggingProtocol
local logReporterService = dependencies.logReporterService
local runService = dependencies.runService
local userInputService = dependencies.userInputService
local voiceChatService = dependencies.voiceChatService
local systemInfoProtocol = dependencies.systemInfoProtocol
local localPlayer = dependencies.localPlayer
local getPlaceId = dependencies.getPlaceId
local makeLogger = dependencies.makeLogger
local networking = dependencies.networking

local defineFastFlag = game:DefineFastFlag("InAppBugReporterIxpEnabled", false)
local defineFastFlag2 = game:DefineFastFlag("InAppBugReporterIxpBypass", false)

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
		local reportDeviceLogs2 = reportDeviceLogs(logReporterService, userId, placeId, voiceEnabled)
		return reportDeviceLogs2.url
	end)

	if not success then
		mutedError(`Failed to report device logs: {result}`)
	end

	return success and result or ""
end

local function BugReporterEventReceiver()
	local dispatch = useDispatch()
	local placeId = getPlaceId()
	local userExperiment

	if defineFastFlag2 then
		userExperiment = true
	elseif defineFastFlag then
		userExperiment = useUserExperiment(
			{ AppUserLayers.ConsumerPlatformsBugReporting },
			function(dict)
				local v = dict[AppUserLayers.ConsumerPlatformsBugReporting] or {}
				return v.inAppBugReportingEnabled or nil
			end
		)
	end

	local isAvailable = userExperiment and bugReporterService and bugReporterService:IsAvailable()

	local onSubmitBugReport = React.useCallback(
		function(data, p)
			local userId = localPlayer and localPlayer.UserId or 0
			local displayName = localPlayer and localPlayer.DisplayName or ""
			local voiceEnabled = isVoiceEnabled(voiceChatService, userId) -- inferred equivalent call
			local logUrl = safeReportDeviceLogs(logReporterService, userId, placeId, voiceEnabled) -- inferred equivalent call

			data.reportCounter(BugReporterCounterName.ReportSubmitted)
			data.reportMilestone(BugReporterCounterName.ReportSubmitted, {
				screen = p.additionalInfo.screen,
			})

			postBugReportApi(
				networking,
				Dash.join(p, {
					userId = userId,
					userDisplayName = displayName,
					logUrl = logUrl,
				})
			)
				:andThen(function(p)
					data.reportCounter(BugReporterCounterName.ReportSucceeded)
					data.reportMilestone(BugReporterCounterName.ReportSucceeded, { issueId = p.issue.id })

					dispatch(setCurrentToastMessage({
						toastMessage = "Feature.InAppBugReporting.Message.ToastSuccess",
					}))
				end)
				:catch(function(err)
					data.reportError(err.type, {
						screen = p.additionalInfo.screen,
						message = err.message,
					})

					dispatch(setCurrentToastMessage({
						toastMessage = "Feature.InAppBugReporting.Message.ToastFailure",
					}))
				end)
		end,
		{ dispatch, placeId }
	)

	React.useEffect(function()
		local bugReportRequestedConnection

		if isAvailable and bugReporterService then
			bugReportRequestedConnection = bugReporterService.BugReportRequested:Connect(function(p: string)
				local logger = makeLogger(loggingProtocol, p)
				local signal = Signal.new()

				logger.reportCounter(BugReporterCounterName.ReportInitiated)

				ScreenshotManager:TakeScreenshotWithCallback(function(screenshotRemoteId: string)
					logger.reportCounter(BugReporterCounterName.ScreenshotUploaded, {
						screenshotRemoteId = screenshotRemoteId,
					})
					signal:fire(screenshotRemoteId)
				end, function(screenshotLocalId: string)
					logger.reportCounter(BugReporterCounterName.ScreenshotCaptured, {
						screenshotLocalId = screenshotLocalId,
					})
					dispatch(setCentralOverlay(CentralOverlayType.BugReporter, {
						guiService = guiService,
						runService = runService,
						userInputService = userInputService,
						systemInfoProtocol = systemInfoProtocol,
						screenshotLocalId = screenshotLocalId,
						onScreenshotUploaded = signal,
						onSubmitBugReport = onSubmitBugReport,
						logger = logger,
					}))
				end, SharedConstants.SCREENSHOT_BUCKET)
			end)
		end

		return function()
			if bugReportRequestedConnection then
				bugReportRequestedConnection:Disconnect()
			end
		end
	end, { dispatch, isAvailable, onSubmitBugReport })
end

return React.memo(BugReporterEventReceiver)