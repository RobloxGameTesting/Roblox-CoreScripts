local BugReporting = script:FindFirstAncestor("BugReporting")
local parent = BugReporting.Parent

local Dash = require(parent.Dash)
local React = require(parent.React)
local AppCommonLib = require(parent.AppCommonLib)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local RobloxLocaleIdKey = require(parent.Localization).RobloxLocaleIdKey
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useNavigation = require(parent.Navigation).useNavigation
local getCurrentRouteState = require(parent.Navigation).getCurrentRouteState
local useCurrentCamera = require(parent.RobloxAppHooks).useCurrentCamera
local useProperty = require(parent.GuiObjectUtils).useProperty
local SystemInfoProtocol = require(parent.SystemInfoProtocol)
local systemInfoProtocol = SystemInfoProtocol.SystemInfoProtocol
local InfoNames = systemInfoProtocol.InfoNames
local UIBlox = require(parent.UIBlox)
local useStyle = UIBlox.Core.Style.useStyle
local BugReporterModal = require(script.Parent.BugReporterModal)
local BugReporterTypes = require(script.Parent.BugReporterTypes)
local BugReporterCounterName = BugReporterTypes.BugReporterCounterName
local SharedConstants = require(script.Parent.SharedConstants)

local FFlagInAppBugReporterReportMenuEntry = require(parent.SharedFlags).FFlagInAppBugReporterReportMenuEntry
local FFlagBugReporterInExpShowBeforeScreenshot = require(script.Parent.Flags.FFlagBugReporterInExpShowBeforeScreenshot)

local dict = {
	[InfoNames.APP_VERSION] = "Feature.InAppBugReporting.Message.AppVersion",
	[InfoNames.DEVICE_NAME] = "Feature.InAppBugReporting.Message.DeviceName",
	[InfoNames.SYSTEM_VERSION] = "Feature.InAppBugReporting.Message.SystemVersion",
	[SharedConstants.SCREEN_SUMMARY_KEY] = "Feature.InAppBugReporting.Message.Screen",
}

local function validateCommentText(p, state: string, minCommentLength: number) -- 2 equivalent calls inferred from this helper
	local flag = false
	local commmentTooShortError

	if type(state) ~= "string" or state == "" then
		local commentEmptyError = p.commentEmptyError
		return flag, commentEmptyError
	end

	if minCommentLength > #state then
		commmentTooShortError = p.commmentTooShortError
	end

	if minCommentLength <= #state then
		flag = true
	end

	return flag, commmentTooShortError
end

local function makeDeviceLocalizationKeys(systemInfo, p)
	return Dash.reduce(SharedConstants.DEVICE_SUMMARY_ORDERED_KEYS, function(dict2, key)
		local value = systemInfo[key] or p[key] or `Unknown ({key})`
		dict2[key] = { dict[key], value = value }
		return dict2
	end, {})
end

local function formatDeviceSummaryString(localizedStrings): string -- 1 equivalent call inferred from this helper
	local mapped = Dash.map(SharedConstants.DEVICE_SUMMARY_ORDERED_KEYS, function(deviceSummaryOrderedKey)
		return localizedStrings[deviceSummaryOrderedKey]
	end)

	return table.concat(mapped, "\n")
end

local function fn(navigation) -- 2 equivalent calls inferred from this helper
	local currentRouteState = getCurrentRouteState(navigation)
	return currentRouteState and currentRouteState.routeName or "Unknown"
end

local function round(value: number): number -- 2 equivalent calls inferred from this helper
	return math.floor(value or 0.5)
end

local function useBugReporterModalProps(data)
	local navigation = useNavigation()
	local dispatch = useDispatch()
	local tokens = useStyle().Tokens
	local currentCamera = useCurrentCamera()

	local vector = if FFlagBugReporterInExpShowBeforeScreenshot
		then useProperty(currentCamera, "ViewportSize")
		else currentCamera.ViewportSize
	local vector2 = React.useMemo(function()
		return Vector2.new(round(vector.X), round(vector.Y)) -- inferred equivalent call
	end, { vector.X, vector.Y })

	local state, setState = React.useState("")
	local isScreenshotIncluded, setIsScreenshotIncluded = React.useState(true)
	local scrollContentHeight, setScrollContentHeight = React.useState(0)

	local state2, setState2 = React.useState("")
	local commentErrorMessage, setCommentErrorMessage = React.useState(nil)
	local currentCount = #(state2 or "")

	local bottomInset = React.useMemo(function()
		local _, bottomRightInset = data.guiService:GetGuiInset()
		return bottomRightInset.Y
	end, { data.guiService })

	local screen = if FFlagInAppBugReporterReportMenuEntry
		then React.useMemo(function()
			return data.screen or fn(navigation) -- inferred equivalent call
		end, { navigation, data.screen })
		else React.useMemo(function()
			return fn(navigation) -- inferred equivalent call
		end, { navigation })
	local systemInfo = React.useMemo(function()
		return (data.systemInfoProtocol:getSystemInfo(systemInfoProtocol.ALL_INFO_NAMES))
	end, { data.systemInfoProtocol })

	local onScreenKeyboardSize = useProperty(data.userInputService, "OnScreenKeyboardSize")

	local deviceLocalizationKeys = React.useMemo(function()
		return makeDeviceLocalizationKeys(systemInfo, {
			[SharedConstants.SCREEN_SUMMARY_KEY] = screen,
		})
	end, { systemInfo, screen })

	local localizedStrings = useLocalization(Dash.assign({
		title = "Feature.InAppBugReporting.Message.Title",
		commentLabel = "Feature.InAppBugReporting.Message.CommentLabel",
		commentPlaceholder = "Feature.InAppBugReporting.Message.CommentPlaceholder",
		commentCharacterCount = {
			"Feature.InAppBugReporting.Message.MinCharacterCount",
			currentCount = currentCount,
			minCount = data.minCommentLength,
		},
		commentEmptyError = "Feature.InAppBugReporting.Message.CommentEmptyError",
		commentTooShortError = {
			"Feature.InAppBugReporting.Message.CommentTooShortError",
			minLength = data.minCommentLength,
		},
		screenshotAnnotation = "Feature.InAppBugReporting.Message.ScreenshotAnnotation",
		submit = "CommonUI.Controls.Action.Submit",
	}, deviceLocalizationKeys))
	local localizedDeviceSummary = formatDeviceSummaryString(localizedStrings) -- inferred equivalent call
	local locale = localizedStrings[RobloxLocaleIdKey]
	local additionalInfo = React.useMemo(function()
		return {
			[SharedConstants.SCREEN_SUMMARY_KEY] = screen,
			locale = locale,
			clientChannel = data.runService:GetRobloxClientChannel(),
			coreScriptVersion = data.runService:GetCoreScriptVersion(),
		}
	end, { screen, locale, data.runService })

	local result = React.useMemo(function()
		return {
			commentEmptyError = localizedStrings.commentEmptyError,
			commmentTooShortError = localizedStrings.commmentTooShortError,
		}
	end, { localizedStrings.commentEmptyError, localizedStrings.commmentTooShortError })
	local canSubmit = validateCommentText(result, state2, data.minCommentLength) -- inferred equivalent call
	if
		FFlagBugReporterInExpShowBeforeScreenshot
		and FFlagInAppBugReporterReportMenuEntry
		and isScreenshotIncluded
		and state == ""
	then
		canSubmit = false
	end

	local onLoad = React.useCallback(function()
		data.logger.reportCounter(BugReporterCounterName.ReportOpened)
		data.logger.reportMilestone(BugReporterCounterName.ReportOpened, { screen = screen })
	end, { data.logger, screen })

	local onSubmit = React.useCallback(
		function()
			local success, result2 = validateCommentText(result, state2, data.minCommentLength) -- inferred equivalent call
			if success then
				data.onSubmitBugReport(data.logger, {
					screenshotId = FFlagInAppBugReporterReportMenuEntry and not isScreenshotIncluded and "" or state,

					description = state2,
					systemInfo = systemInfo,
					additionalInfo = additionalInfo,
				})
				setCommentErrorMessage(nil)
				if FFlagInAppBugReporterReportMenuEntry and data.onDismiss then
					data.onDismiss()
				elseif data.closeCentralOverlayThunk then
					dispatch(data.closeCentralOverlayThunk())
				end
			else
				setCommentErrorMessage(result2)
			end
		end,
		{
			dispatch,
			result,
			state,
			isScreenshotIncluded,
			state2,
			systemInfo,
			additionalInfo,
			data.minCommentLength,
			data.closeCentralOverlayThunk,
			data.onDismiss,
			data.onSubmitBugReport,
			data.logger,
		}
	)

	local onClose = React.useCallback(function()
		data.logger.reportCounter(BugReporterCounterName.ReportAbandoned)
		data.logger.reportMilestone(BugReporterCounterName.ReportAbandoned, { screen = screen })
		if FFlagInAppBugReporterReportMenuEntry and data.onDismiss then
			data.onDismiss()
		elseif data.closeCentralOverlayThunk then
			dispatch(data.closeCentralOverlayThunk())
		end
	end, { dispatch, data.closeCentralOverlayThunk, data.onDismiss, data.logger, screen })

	local onCommentTextChange = React.useCallback(function(guiObject)
		setState2(guiObject.Text)
	end, {})

	local onListLayoutSizeChange = React.useCallback(function(p)
		setScrollContentHeight(p.AbsoluteContentSize.Y)
	end, {})

	React.useEffect(function()
		local onScreenshotUploadedConnection = data.onScreenshotUploaded:connect(function(p)
			setState(p)
		end)

		return function()
			onScreenshotUploadedConnection:disconnect()
		end
	end, { data.onScreenshotUploaded })

	local result2 = React.useMemo(
		function()
			return {
				screenSize = vector2,
				bottomInset = bottomInset,
				systemInfo = systemInfo,
				localizedDeviceSummary = localizedDeviceSummary,
				screenshotContentId = data.screenshotLocalId,
				isScreenshotIncluded = isScreenshotIncluded,
				onScreenshotIncludedChange = setIsScreenshotIncluded,
				onScreenKeyboardSize = onScreenKeyboardSize,
				scrollContentHeight = scrollContentHeight,
				onListLayoutSizeChange = onListLayoutSizeChange,
				commentText = state2,
				commentErrorMessage = commentErrorMessage,
				onCommentTextChange = onCommentTextChange,
				canSubmit = canSubmit,
				onSubmit = onSubmit,
				onLoad = onLoad,
				onClose = onClose,
			}
		end,
		{
			vector2,
			bottomInset,
			systemInfo,
			localizedDeviceSummary,
			data.screenshotLocalId,
			isScreenshotIncluded,
			onScreenKeyboardSize,
			scrollContentHeight,
			onListLayoutSizeChange,
			state2,
			commentErrorMessage,
			onCommentTextChange,
			canSubmit,
			onSubmit,
			onLoad,
			onClose,
		}
	)

	return Dash.assign(result2, {
		designTokens = tokens,
		localizedStrings = localizedStrings,
	})
end

return useBugReporterModalProps