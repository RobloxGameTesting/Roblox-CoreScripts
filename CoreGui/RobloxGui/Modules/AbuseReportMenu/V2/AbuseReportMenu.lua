local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")
local LocalizationService = game:GetService("LocalizationService")
local RunService = game:GetService("RunService")

local RobloxGui = CoreGui.RobloxGui
local abuseReportMenu = script:FindFirstAncestor("AbuseReportMenu")

local CoreScriptsRootProvider = require(CorePackages.Workspace.Packages.CoreScriptsRoactCommon).CoreScriptsRootProvider
local React = require(CorePackages.Packages.React)
local requestInternalWrapper = require(CorePackages.Workspace.Packages.Http).NetworkLayers.requestInternalWrapper
local RoactNetworking = require(CorePackages.Workspace.Packages.RoactServiceTags).RoactNetworking
local RoactServices = require(CorePackages.Workspace.Packages.RoactServices).RoactServices

local FocusNavigationUtils = require(CorePackages.Workspace.Packages.FocusNavigationUtils)
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local FocusRoot = FocusNavigationUtils.FocusRoot
local useRegistryEntry = FocusNavigationUtils.FocusNavigableSurfaceRegistry.useRegistryEntry

local DynamicReportInExpContainer = require(CorePackages.Workspace.Packages.GenericAbuseReporting.DynamicReportInExpContainer)

local Localization = require(CorePackages.Workspace.Packages.InExperienceLocales).Localization
local LocalizationProvider = require(CorePackages.Workspace.Packages.Localization).LocalizationProvider

local default = require(RobloxGui.Modules.VoiceChat.VoiceChatServiceManager).default

local useCaptureScreenshotV2 = require(abuseReportMenu.Hooks.useCaptureScreenshotV2)
local useSettingsHubCloseButton = require(script.Parent.useSettingsHubCloseButton)
local isAbuseReportMenuOpenCloseSignalEnabled = require(abuseReportMenu.Flags.isAbuseReportMenuOpenCloseSignalEnabled)
local FFlagReportFocusNavCloseButton = require(abuseReportMenu.Flags.FFlagReportFocusNavCloseButton)

local FIntAbuseReportTabClearCapturedScreenshotOnCloseFixDelay = require(abuseReportMenu.Flags.FIntAbuseReportTabClearCapturedScreenshotOnCloseFixDelay)
local safetyServiceSignals = require(script.Parent.safetyServiceSignals)
local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagInAppBugReporterReportMenuEntry = SharedFlags.FFlagInAppBugReporterReportMenuEntry
local GetFFlagEnableInAppBugReporting = SharedFlags.GetFFlagEnableInAppBugReporting

local inExpChatMessagesLoader = require(script.Parent.inExpChatMessagesLoader)
local inExpVoiceUsersLoader = require(script.Parent.inExpVoiceUsersLoader)

local LuauPolyfill = require(CorePackages.Packages.LuauPolyfill)
local setTimeout = LuauPolyfill.setTimeout

local function shouldEmitMenuOpenCloseSignal() -- 2 equivalent calls inferred from this helper
	return isAbuseReportMenuOpenCloseSignalEnabled()
end

local function AbuseReportMenuContentInner(props)
	local registryEntry = useRegistryEntry(FocusNavigableSurfaceIdentifierEnum.CentralOverlay)
	local isFocusable = registryEntry == nil

	local nextSelectionUp, v
	if FFlagReportFocusNavCloseButton then
		nextSelectionUp, v = useSettingsHubCloseButton(props.getSettingsHubRef, props.isReportTabVisible)
	end

	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 0, 0, 0),
		Size = UDim2.new(1, 0, 1, 0),
	}, {
		FocusNavigationCoreScriptsWrapper = React.createElement(FocusRoot, {
			frameProps = {
				Size = UDim2.new(1, 0, 1, 0),

				SelectionBehaviorUp = if FFlagReportFocusNavCloseButton and nextSelectionUp ~= nil
					then Enum.SelectionBehavior.Escape
					else nil,

				NextSelectionUp = nextSelectionUp,
			},
			isFocusable = isFocusable,
			isAutoFocusRoot = not FFlagReportFocusNavCloseButton or not v,
			isIsolated = true,
			surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.RouterView,
		}, {
			DynamicReportInExpContainer = React.createElement(DynamicReportInExpContainer, {
				onClose = props.onClose,
				isReportTabVisible = props.isReportTabVisible,
				reportAnythingSnapshotRef = props.reportAnythingSnapshotRef,
				inExpChatMessagesLoader = inExpChatMessagesLoader,
				inExpVoiceUsersLoader = inExpVoiceUsersLoader,
				voiceChatServiceManager = default,
				preselectedPlayer = props.preselectedPlayer,
				onReportFinish = props.onReportFinish,
				isInAppBugReportAvailable = props.isInAppBugReportAvailable,
				openInAppBugReport = props.openInAppBugReport,
			}),
		}),
	})
end

local function AbuseReportMenuContent(props)
	local isReportTabVisible, setIsReportTabVisible = React.useState(false)
	local preselectedPlayer, setPreselectedPlayer = React.useState(nil)

	local captureScreenshotV2 = useCaptureScreenshotV2()

	local ref = React.useRef(props.hideReportTab)
	ref.current = props.hideReportTab
	local ref2 = React.useRef(props.showReportTab)
	ref2.current = props.showReportTab

	local ref3 = React.useRef(false)

	local ref4 = React.useRef(false)

	React.useEffect(
		function()
			local function onOpen()
				if ref3.current then
					return
				end

				ref3.current = true
				setIsReportTabVisible(true)
				captureScreenshotV2.captureIfApplicable({
					hide = ref.current,
					show = ref2.current,
				})
			end

			props.registerOnReportTabDisplaying(onOpen)

			props.registerOnReportTabHidden(function()
				if captureScreenshotV2.getIsCapturing() then
					return
				end

				ref3.current = false
				ref4.current = false
				setIsReportTabVisible(false)
				setPreselectedPlayer(nil)
				if shouldEmitMenuOpenCloseSignal() then -- inferred equivalent call
					safetyServiceSignals.reportMenuTabClose()
				end
			end)

			props.registerSetNextPlayerToReport(function(p)
				setPreselectedPlayer(p)
			end)

			props.registerOnSettingsHidden(function()
				setTimeout(function()
					if not ref3.current then
						captureScreenshotV2.reset()
					end
				end, FIntAbuseReportTabClearCapturedScreenshotOnCloseFixDelay)
			end)
		end,
		{
			props.registerOnReportTabHidden,
			props.registerSetNextPlayerToReport,
			props.registerOnSettingsHidden,
			props.registerOnReportTabDisplaying,
			captureScreenshotV2.captureIfApplicable,
			captureScreenshotV2.getIsCapturing,
			captureScreenshotV2.reset,
		}
	)

	React.useEffect(
		function()
			if not isReportTabVisible or ref4.current then
				return
			elseif not shouldEmitMenuOpenCloseSignal() then -- inferred equivalent call
				return
			end
			if not captureScreenshotV2.isCaptureApplicable or captureScreenshotV2.isScreenshotTaken then
				ref4.current = true
				safetyServiceSignals.reportMenuTabOpen()
			end
		end,
		{
			isReportTabVisible,
			captureScreenshotV2.isScreenshotTaken,
			captureScreenshotV2.isCaptureApplicable,
		}
	)

	local inAppFeedbackAbuseReportEnabled = FFlagInAppBugReporterReportMenuEntry
		and GetFFlagEnableInAppBugReporting()
		and require(CorePackages.Workspace.Packages.BugReporting).isInAppFeedbackAbuseReportEnabled()

	local v = if FFlagInAppBugReporterReportMenuEntry and GetFFlagEnableInAppBugReporting()
		then React.useCallback(function()
			RunService.Heartbeat:Once(function()
				require(CorePackages.Workspace.Packages.BugReporting).GetInExpBugReportStore(false).open()
			end)
		end, {})
		else nil

	return React.createElement(AbuseReportMenuContentInner, {
		isReportTabVisible = isReportTabVisible,
		preselectedPlayer = preselectedPlayer,
		reportAnythingSnapshotRef = captureScreenshotV2.snapshotRef,
		getSettingsHubRef = if FFlagReportFocusNavCloseButton then props.getSettingsHubRef else nil,
		onClose = props.hideReportTab,
		onReportFinish = function()
			setPreselectedPlayer(nil)
		end,
		isInAppBugReportAvailable = inAppFeedbackAbuseReportEnabled,
		openInAppBugReport =
			if FFlagInAppBugReporterReportMenuEntry and GetFFlagEnableInAppBugReporting() then v else nil,
	})
end

local function AbuseReportMenu(props)
	local localization = Localization.new(LocalizationService.RobloxLocaleId)

	return React.createElement(
		CoreScriptsRootProvider,
		nil,
		React.createElement(LocalizationProvider, { localization = localization }, {
			ServicesProvider = React.createElement(RoactServices.ServiceProvider, {
				services = {
					[RoactNetworking] = requestInternalWrapper(HttpService),
				},
			}, {
				AbuseReportMenuContent = React.createElement(AbuseReportMenuContent, props),
			}),
		})
	)
end

return AbuseReportMenu