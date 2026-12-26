local FriendsCalling = script:FindFirstAncestor("FriendsCalling")
local parent = FriendsCalling.Parent

local FloatingWindow = require(parent.FloatingWindow)
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local SignalsReact = require(parent.SignalsReact)

local FFlagFriendsCallingBugBashReport = require(FriendsCalling.Flags.FFlagFriendsCallingBugBashReport)
local FFlagFriendsCallingBugBashReportInChat = require(FriendsCalling.Flags.FFlagFriendsCallingBugBashReportInChat)

local friendsChatOverlayDisplayOrder = if FFlagFriendsCallingBugBashReportInChat
	then require(parent.InExperienceSideSheetStore.Constants).FriendsChatOverlayDisplayOrder
	else nil

local FFlagFriendsCallingCallEndedSnackbar = require(FriendsCalling.Flags.FFlagFriendsCallingCallEndedSnackbar)
local FFlagFriendsCallingDebugTraceLua = require(FriendsCalling.Flags.FFlagFriendsCallingDebugTraceLua)
local FFlagFriendsCallingPipRequiresCallId = require(FriendsCalling.Flags.FFlagFriendsCallingPipRequiresCallId)

local BugBashReportContainer = if FFlagFriendsCallingBugBashReport
	then require(FriendsCalling.Components.BugBashReport.BugBashReportContainer)
	else nil

local GetFriendsCallingStore = require(FriendsCalling.Stores.GetFriendsCallingStore)
local CallEndedSnackbarContainer = require(FriendsCalling.Components.CallEndedSnackbar.CallEndedSnackbarContainer)
local logFriendsCallingTelemetry = require(FriendsCalling.Telemetry.logFriendsCallingTelemetry)
local FriendsCallingTelemetryEvent = require(FriendsCalling.Enums.FriendsCallingTelemetryEvent)
local FriendsCallingTelemetryEventType = require(FriendsCalling.Enums.FriendsCallingTelemetryEventType)
local FriendsCallingTelemetrySurface = require(FriendsCalling.Enums.FriendsCallingTelemetrySurface)
local CallPipContainer = require(script.Parent.CallPipContainer)

local ColorMode = Foundation.Enums.ColorMode
local FoundationProvider = Foundation.FoundationProvider
local useSelectedTheme = RoactUtils.Hooks.useSelectedTheme
local useSignalState = SignalsReact.useSignalState

local function getPipCall(signalState) -- 1 equivalent call inferred from this helper
	if signalState == nil or signalState.callId == "" then
		return nil
	end
	return signalState
end

local function CallPip(props)
	local signalState = useSignalState(GetFriendsCallingStore(false).getCall)
	local call
	if FFlagFriendsCallingPipRequiresCallId then
		call = getPipCall(signalState) -- inferred equivalent call
	else
		call = signalState
	end

	if FFlagFriendsCallingDebugTraceLua then
		local callId = if call ~= nil then call.callId else nil
		React.useEffect(function()
			if callId == nil then
				return
			end
			logFriendsCallingTelemetry(
				FriendsCallingTelemetrySurface.CallPip,
				FriendsCallingTelemetryEvent.PipMounted,
				FriendsCallingTelemetryEventType.CheckPoint,
				callId
			)
			return function()
				logFriendsCallingTelemetry(
					FriendsCallingTelemetrySurface.CallPip,
					FriendsCallingTelemetryEvent.PipUnmounted,
					FriendsCallingTelemetryEventType.CheckPoint,
					callId
				)
			end
		end, { callId })
	end
	local selectedTheme = useSelectedTheme()
	local colorMode
	if props.host.followsAppColorMode and selectedTheme == "light" then
		colorMode = ColorMode.Light
	else
		colorMode = ColorMode.Dark
	end

	local bugBashReport
	if FFlagFriendsCallingBugBashReport and BugBashReportContainer then
		bugBashReport = React.createElement(BugBashReportContainer, {
			displayOrder = if FFlagFriendsCallingBugBashReportInChat and friendsChatOverlayDisplayOrder and props.host.isInExperience
				then friendsChatOverlayDisplayOrder
				else props.host.displayOrder + 1,
			isInExperience = props.host.isInExperience,
		})
	end

	if not FFlagFriendsCallingCallEndedSnackbar then
		return React.createElement(
			FoundationProvider,
			{ colorMode = colorMode },
			if call ~= nil then {
				[call.callId] = React.createElement(CallPipContainer, {
					call = call,
					host = props.host,
				}),
				BugBashReport = bugBashReport,
			} elseif FFlagFriendsCallingBugBashReport and bugBashReport then { BugBashReport = bugBashReport } else nil
		)
	end

	local elementsByCallId = {}
	if call ~= nil then
		elementsByCallId[call.callId] = React.createElement(CallPipContainer, {
			call = call,
			host = props.host,
		})
	end
	elementsByCallId.CallEndedSnackbar = React.createElement(CallEndedSnackbarContainer, {
		displayOrder = props.host.displayOrder + 1,
	})
	if FFlagFriendsCallingBugBashReport then
		elementsByCallId.BugBashReport = bugBashReport
	end

	return React.createElement(FoundationProvider, { colorMode = colorMode }, elementsByCallId)
end

return CallPip