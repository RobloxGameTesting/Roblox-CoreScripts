local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local Players = game:GetService("Players")

local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagEnableGameLeftMessage = SharedFlags.FFlagEnableGameLeftMessage
local FFlagSurvBloxEventTypeEnabled = SharedFlags.FFlagSurvBloxEventTypeEnabled
local rbxAnalyticsServiceExposePlaySessionId = game:GetEngineFeature("RbxAnalyticsServiceExposePlaySessionId")
local isExitModalRemoved = require(RobloxGui.Modules.Settings.Flags.isExitModalRemoved)
local FFlagErrorPromptUseLeaveGameHelper = SharedFlags.FFlagErrorPromptUseLeaveGameHelper
local isPioneerLaunch = require(CorePackages.Workspace.Packages.PioneerUtils).isPioneerLaunch
local v = FFlagErrorPromptUseLeaveGameHelper or isPioneerLaunch()

local fFlagVoiceVolumeControlsEnableVoiceVolumeImpressionsTelemetry = require(CorePackages.Workspace.Packages.VoiceChatCore).Flags.GetFFlagVoiceVolumeControlsEnableVoiceVolumeImpressionsTelemetry()

local FFlagLeaveGameButtonKeepsFocusWhileLeaving = require(RobloxGui.Modules.Settings.Flags.FFlagLeaveGameButtonKeepsFocusWhileLeaving)

local PerfUtils = require(RobloxGui.Modules.Common.PerfUtils)
local Cryo = require(CorePackages.Packages.Cryo)
local MessageBus = require(CorePackages.Workspace.Packages.MessageBus).MessageBus
local ExperienceService = require(CorePackages.Workspace.Packages.ExperienceService).ExperienceService
local SurveyEventPublisher = require(CorePackages.Workspace.Packages.OnPlatformSurveys.SurveyEventPublisher)
local WebViewEventType = require(CorePackages.Workspace.Packages.OnPlatformSurveys.WebViewEventType)
local coreGuiFinalStateAnalytics = require(script:FindFirstAncestor("Settings").Analytics.CoreGuiFinalStateAnalytics).new()

RobloxGui:WaitForChild("Modules"):WaitForChild("TenFootInterface")

local GetFFlagEnableInGameMenuDurationLogger = require(RobloxGui.Modules.Common.Flags.GetFFlagEnableInGameMenuDurationLogger)
local FFlagLeaveActionChromeShortcutTelemetry = require(RobloxGui.Modules.Chrome.Flags.FFlagLeaveActionChromeShortcutTelemetry)

local GetDefaultQualityLevel = require(CorePackages.Workspace.Packages.AppCommonLib).GetDefaultQualityLevel

local Constants = require(
	RobloxGui.Modules:WaitForChild("InGameMenu"):WaitForChild("Resources"):WaitForChild("Constants")
)
local ReactSchedulingTracker = require(RobloxGui.Modules.Common.ReactSchedulingTracker)

local default
if fFlagVoiceVolumeControlsEnableVoiceVolumeImpressionsTelemetry and not v then
	default = require(RobloxGui.Modules.VoiceChat.VoiceChatServiceManager).default
end

local function leaveGame(flag: boolean, data)
	local skipSessionTelemetry = v and data ~= nil and data.skipSessionTelemetry == true

	if FFlagEnableGameLeftMessage and (not data or not data.inhibitAppRating) then
		MessageBus.publish(Constants.OnAppRatingPromptEventDescriptor, { gameTime = game:getGameTime() })
	end

	if GetFFlagEnableInGameMenuDurationLogger() and not skipSessionTelemetry then
		PerfUtils.leavingGame()
	end
	ReactSchedulingTracker:reportSession()
	local memoryTracker = require(CorePackages.Workspace.Packages.Memory).MemoryTracker
	local memoryTracker2 = memoryTracker()
	if memoryTracker2 then
		memoryTracker2:destroy()
	end

	if not FFlagLeaveGameButtonKeepsFocusWhileLeaving or not data or not data.keepSelection then
		GuiService.SelectedCoreObject = nil
	end

	local playSessionId = ""
	if rbxAnalyticsServiceExposePlaySessionId then
		playSessionId = RbxAnalyticsService:GetPlaySessionId()
	end

	local v2 = {
		confirmed = Constants.AnalyticsConfirmedName,
		universeid = tostring(game.GameId),
		source = Constants.AnalyticsLeaveGameSource,
		playsessionid = playSessionId,
	}
	if FFlagLeaveActionChromeShortcutTelemetry and data and data.telemetryFields then
		v2 = Cryo.Dictionary.join(v2, data.telemetryFields)
	end
	RbxAnalyticsService:SetRBXEventStream(
		Constants.AnalyticsTargetName,
		if data and data.telemetryContext then data.telemetryContext else Constants.AnalyticsInGameMenuName,
		Constants.AnalyticsLeaveGameName,
		v2
	)

	if flag then
		if FFlagSurvBloxEventTypeEnabled then
			SurveyEventPublisher.publishSurveyEvent(WebViewEventType.LeaveButtonClick)
		else
			local customProps = { chromeSeenCount = tostring(0) }

			local userId = tostring(Players.LocalPlayer.UserId)
			MessageBus.publish(Constants.OnSurveyEventDescriptor, {
				eventType = Constants.SurveyEventType,
				userId = userId,
				customProps = customProps,
			})
		end
	end

	coreGuiFinalStateAnalytics:sendCoreGuiFinalAnalytic()
	if fFlagVoiceVolumeControlsEnableVoiceVolumeImpressionsTelemetry and not skipSessionTelemetry then
		if v then
			default = require(RobloxGui.Modules.VoiceChat.VoiceChatServiceManager).default
		end
		default:ReportVoiceVolumeImpressionsIfNeeded()
	end

	for _ = 1, 2 do
		RunService.RenderStepped:wait()
	end

	if data and data.leaveReason then
		ExperienceService:LeaveExperienceWithReason(data.leaveReason)
		settings().Rendering.QualityLevel = GetDefaultQualityLevel()
		return
	end

	if not isExitModalRemoved or not data or not data.shouldNativeExit then
		game:Shutdown()
	end

	settings().Rendering.QualityLevel = GetDefaultQualityLevel()

	if isExitModalRemoved and data and data.shouldNativeExit then
		local notificationTypeList = GuiService:GetNotificationTypeList()
		GuiService:BroadcastNotification("", notificationTypeList.NATIVE_EXIT)
	end
end

return leaveGame