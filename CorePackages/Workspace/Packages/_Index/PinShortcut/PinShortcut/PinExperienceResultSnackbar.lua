local PinShortcut = script:FindFirstAncestor("PinShortcut")
local parent = PinShortcut.Parent

local AppBlox = require(parent.AppBlox)
local CentralOverlay = require(parent.CentralOverlay)
local Localization = require(parent.Localization)
local LoggingProtocol = require(parent.LoggingProtocol)
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local SharedFlags = require(parent.SharedFlags)
local UniversalAppPolicy = require(parent.UniversalAppPolicy)

local CloseCentralOverlay = CentralOverlay.Thunks.CloseCentralOverlay
local Enums = Foundation.Enums
local getAppFeaturePolicies = UniversalAppPolicy.getAppFeaturePolicies
local SnackbarWrapper = AppBlox.SnackbarWrapper
local TelemetryCounters = require(script.Parent.TelemetryCounters)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useLocalization = Localization.Hooks.useLocalization

local FFlagAddPinExperienceTargetDestinationGUACPolicy = SharedFlags.FFlagAddPinExperienceTargetDestinationGUACPolicy
local FFlagPinShortcutSnackbarTelemetryEnabled = require(script.Parent.Flags.FFlagPinShortcutSnackbarTelemetryEnabled)

local function PinExperienceResultSnackbar(props)
	local dispatch = useDispatch()

	local closeSnackbar = React.useCallback(function()
		dispatch(CloseCentralOverlay())
	end, { dispatch })

	local isSuccess = props.status == Enum.PinExperienceStatus.Success

	local isAlreadyExists = props.status == Enum.PinExperienceStatus.AlreadyExists
	local experienceName = props.experienceName

	local localization = useLocalization({
		successDesktop = {
			"InstantApps.Shortcuts.Label.SuccessAddingExperienceToDesktop",
			experience_name = experienceName,
		},
		successHomeScreen = {
			"InstantApps.Shortcuts.Label.SuccessAddingExperienceToHomeScreen",
			experience_name = experienceName,
		},
		alreadyExists = { "InstantApps.Shortcuts.Label.ShortcutAlreadyExists", experience_name = experienceName },
		failedDesktop = {
			"InstantApps.Shortcuts.Label.FailedToAddExperienceToDesktop",
			experience_name = experienceName,
		},
		failedHomeScreen = {
			"InstantApps.Shortcuts.Label.FailedToAddExperienceToHomeScreen",
			experience_name = experienceName,
		},
		viewShortcut = { "InstantApps.Shortcuts.Label.ViewShortcut" },
		tryAgain = { "InstantApps.Shortcuts.Label.TryAgain" },
	})

	local pinExperienceTargetDestination
	if FFlagAddPinExperienceTargetDestinationGUACPolicy then
		pinExperienceTargetDestination = getAppFeaturePolicies().getPinExperienceTargetDestination()
	else
		pinExperienceTargetDestination = "HomeScreen"
	end

	local titleText, icon

	if isSuccess then
		if pinExperienceTargetDestination == "Desktop" then
			titleText = localization.successDesktop
		else
			titleText = localization.successHomeScreen
		end

		icon = { name = Enums.IconName.CircleCheck, variant = Enums.IconVariant.Filled }
	elseif isAlreadyExists then
		titleText = localization.alreadyExists
		icon = { name = Enums.IconName.CircleI }
	else
		if pinExperienceTargetDestination == "Desktop" then
			titleText = localization.failedDesktop
		else
			titleText = localization.failedHomeScreen
		end

		icon = { name = Enums.IconName.TriangleExclamation }
	end

	if FFlagPinShortcutSnackbarTelemetryEnabled then
		React.useEffect(function()
			local action = isSuccess and "Success" or isAlreadyExists and "AlreadyExists" or "Failure"
			LoggingProtocol.default:logRobloxTelemetryCounter(TelemetryCounters.SnackbarShown, 1, { action = action })
		end, {})
	end

	local buttonText
	local onButtonActivated

	if isSuccess and props.onViewShortcut then
		buttonText = localization.viewShortcut
		onButtonActivated = function()
			if FFlagPinShortcutSnackbarTelemetryEnabled then
				LoggingProtocol.default:logRobloxTelemetryCounter(TelemetryCounters.SnackbarButtonPressed, 1, {
					action = "ViewShortcut",
				})
			end

			closeSnackbar()
			props.onViewShortcut()
		end
	elseif not isSuccess and not isAlreadyExists and props.onRetry then
		buttonText = localization.tryAgain
		onButtonActivated = function()
			if FFlagPinShortcutSnackbarTelemetryEnabled then
				LoggingProtocol.default:logRobloxTelemetryCounter(TelemetryCounters.SnackbarButtonPressed, 1, {
					action = "TryAgain",
				})
			end

			closeSnackbar()
			props.onRetry()
		end
	end

	local v = isSuccess or isAlreadyExists

	return React.createElement(SnackbarWrapper, {
		titleText = titleText,
		icon = icon,
		buttonText = buttonText,
		onButtonActivated = onButtonActivated,
		closeSnackbar = closeSnackbar,
		autoDismissDelaySeconds = if v then 5 else nil,
		hideCloseAffordance = if v then true else false,
	})
end

return React.memo(PinExperienceResultSnackbar)