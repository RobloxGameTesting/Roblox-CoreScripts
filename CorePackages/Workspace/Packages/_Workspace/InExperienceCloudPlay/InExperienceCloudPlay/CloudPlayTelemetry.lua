local UserInputService = game:GetService("UserInputService")

local InExperienceCloudPlay = script:FindFirstAncestor("InExperienceCloudPlay")
local parent = InExperienceCloudPlay.Parent
local TelemetryService = require(parent.MockableProxyServices).TelemetryService
local getCloudClientService = require(InExperienceCloudPlay.getCloudClientService)

local lastUpdated = { 2026, 11, 13 }

local v = {
	WeakConnectionSnackbarShown = {
		eventName = "coreui_cloudplay_weak_connection_snackbar_shown",
		backends = { "EventIngest" },
		throttlingPercentage = game:DefineFastInt(
			"CloudPlayWeakConnectionSnackbarShownThrottleHundredthsPercent",
			10000
		),
		lastUpdated = lastUpdated,
		description = "Weak connection snackbar shown during a Cloud Play or Restyle stream",
		links = "https://roblox.atlassian.net/wiki/spaces/APEX/pages/5408458399/Core+UI+support+for+Cloud+Streaming+Restyle",
	},
	DisconnectDialogShown = {
		eventName = "coreui_cloudplay_disconnect_dialog_shown",
		backends = { "EventIngest" },
		throttlingPercentage = game:DefineFastInt("CloudPlayDisconnectDialogShownThrottleHundredthsPercent", 10000),
		lastUpdated = lastUpdated,
		description = "Dialog shown after a Cloud Play or Restyle stream ends unexpectedly or runs out of time",
		links = "https://roblox.atlassian.net/wiki/spaces/APEX/pages/5408458399/Core+UI+support+for+Cloud+Streaming+Restyle",
	},
	DisconnectDialogAction = {
		eventName = "coreui_cloudplay_disconnect_dialog_action",
		backends = { "EventIngest" },
		throttlingPercentage = game:DefineFastInt("CloudPlayDisconnectDialogActionThrottleHundredthsPercent", 10000),
		lastUpdated = lastUpdated,
		description = "Action taken on the Cloud Play or Restyle disconnect dialog, action can be play or leave",
		links = "https://roblox.atlassian.net/wiki/spaces/APEX/pages/5408458399/Core+UI+support+for+Cloud+Streaming+Restyle",
	},
	JoinWithoutCloudPlayActions = {
		eventName = "coreui_cloudplay_join_without_cloudplay_actions",
		backends = { "EventIngest" },
		throttlingPercentage = game:DefineFastInt(
			"CloudPlayJoinWithoutCloudPlayActionsThrottleHundredthsPercent",
			10000
		),
		lastUpdated = lastUpdated,
		description = "User chose whether to leave Cloud Play and join the experience locally",
		links = "https://roblox.atlassian.net/wiki/spaces/APEX/pages/5408458399/Core+UI+support+for+Cloud+Streaming+Restyle",
	},
	UnsuccessfulJoinSnackbarShown = {
		eventName = "coreui_cloudplay_unsuccessful_join_snackbar_shown",
		backends = { "EventIngest" },
		throttlingPercentage = game:DefineFastInt(
			"CloudPlayUnsuccessfulJoinSnackbarShownThrottleHundredthsPercent",
			10000
		),
		lastUpdated = lastUpdated,
		description = "Snackbar shown in a locally launched experience after Cloud Play or Restyle failed to start",
		links = "https://roblox.atlassian.net/wiki/spaces/APEX/pages/5408458399/Core+UI+support+for+Cloud+Streaming+Restyle",
	},
	UnsupportedFeatureShown = {
		eventName = "coreui_cloudplay_unsupported_feature_shown",
		backends = { "EventIngest" },
		throttlingPercentage = game:DefineFastInt("CloudPlayUnsupportedFeatureShownThrottleHundredthsPercent", 10000),
		lastUpdated = lastUpdated,
		description = "User reached a feature that is unavailable on the Cloud Client, feature can be gallery, capture, or self_view",
		links = "https://roblox.atlassian.net/wiki/spaces/APEX/pages/5408458399/Core+UI+support+for+Cloud+Streaming+Restyle",
	},
	RestyleChipShown = {
		eventName = "coreui_restyle_chip_shown",
		backends = { "EventIngest" },
		throttlingPercentage = game:DefineFastInt("RestyleChipShownThrottleHundredthsPercent", 10000),
		lastUpdated = lastUpdated,
		description = "Restyle TopBar chip shown for the first time in a Restyle session",
		links = "https://roblox.atlassian.net/wiki/spaces/APEX/pages/5408458399/Core+UI+support+for+Cloud+Streaming+Restyle",
	},
	RestylePopoverOpen = {
		eventName = "coreui_restyle_popover_open",
		backends = { "EventIngest" },
		throttlingPercentage = game:DefineFastInt("RestylePopoverOpenThrottleHundredthsPercent", 10000),
		lastUpdated = lastUpdated,
		description = "Restyle TopBar popover opened",
		links = "https://roblox.atlassian.net/wiki/spaces/APEX/pages/5408458399/Core+UI+support+for+Cloud+Streaming+Restyle",
	},
	RestylePopoverClose = {
		eventName = "coreui_restyle_popover_close",
		backends = { "EventIngest" },
		throttlingPercentage = game:DefineFastInt("RestylePopoverCloseThrottleHundredthsPercent", 10000),
		lastUpdated = lastUpdated,
		description = "Restyle TopBar popover closed, source can be chip, outside, or hidden",
		links = "https://roblox.atlassian.net/wiki/spaces/APEX/pages/5408458399/Core+UI+support+for+Cloud+Streaming+Restyle",
	},
	RestyleToggle = {
		eventName = "coreui_restyle_toggle",
		backends = { "EventIngest" },
		throttlingPercentage = game:DefineFastInt("RestyleToggleThrottleHundredthsPercent", 10000),
		lastUpdated = lastUpdated,
		description = "Restyle filter toggled on or off from the TopBar popover",
		links = "https://roblox.atlassian.net/wiki/spaces/APEX/pages/5408458399/Core+UI+support+for+Cloud+Streaming+Restyle",
	},
	RestyleSessionSummary = {
		eventName = "coreui_restyle_session_summary",
		backends = { "EventIngest" },
		throttlingPercentage = game:DefineFastInt("RestyleSessionSummaryThrottleHundredthsPercent", 10000),
		lastUpdated = lastUpdated,
		description = "Sent once per Restyle session when the timer reaches zero or the Restyle chip unmounts",
		links = "https://roblox.atlassian.net/wiki/spaces/APEX/pages/5408458399/Core+UI+support+for+Cloud+Streaming+Restyle",
	},
}

local standardizedFields = {
	Enum.TelemetryStandardizedField.AddPlaySessionId,
	Enum.TelemetryStandardizedField.AddSessionInfo,
}

local function getCloudClientContext()
	local cloudClientService = getCloudClientService()
	local isRobloxRealityEnvironment = cloudClientService ~= nil and cloudClientService.IsRobloxRealityEnvironment
	return {
		placeId = game.PlaceId,
		universeId = game.GameId,
		sessionType = isRobloxRealityEnvironment and "restyle" or "cloud",
		isRestyleActive = if cloudClientService and isRobloxRealityEnvironment
			then cloudClientService.RobloxRealityFilterEnabled
			else false,
		sessionElapsedSeconds = if cloudClientService and cloudClientService.IsCloudClient
			then cloudClientService:GetSessionElapsedTime()
			else nil,
	}
end

local function getRestyleTimeFields()
	local cloudClientService = getCloudClientService()
	if not cloudClientService or cloudClientService.SessionTimeLimit <= 0 then
		return {}
	end
	return {
		session_time_limit_seconds = math.floor(cloudClientService.SessionTimeLimit),
		time_remaining_seconds = math.max(
			0,
			math.ceil(cloudClientService.SessionTimeLimit - cloudClientService:GetSessionElapsedTime())
		),
	}
end

local function logEvent(p, data, p2)
	local clone = table.clone(p2)
	if data then
		clone.place_id = if data.placeId then tonumber(data.placeId) else nil
		clone.universe_id = if data.universeId then tonumber(data.universeId) else nil
		clone.session_type = data.sessionType
		clone.is_restyle_active = data.isRestyleActive
		if data.sessionElapsedSeconds then
			clone.session_elapsed_seconds = math.floor(data.sessionElapsedSeconds)
		else
			clone.session_elapsed_seconds = nil
		end
	end

	TelemetryService:LogEvent(p, {
		standardizedFields = standardizedFields,
		customFields = clone,
	})
end

local function logRestyleEvent(p, restyleTimeFields) -- 5 equivalent calls inferred from this helper
	local restyleTimeFields2 = getRestyleTimeFields()
	for k, restyleTimeField in restyleTimeFields do
		restyleTimeFields2[k] = restyleTimeField
	end
	logEvent(p, getCloudClientContext(), restyleTimeFields2)
end

local CloudPlayTelemetry = {}

CloudPlayTelemetry.getCloudClientContext = getCloudClientContext

function CloudPlayTelemetry.logWeakConnectionSnackbarShown(data, stage: string, weak_duration_seconds: number)
	logEvent(v.WeakConnectionSnackbarShown, data, {
		stage = stage,
		weak_duration_seconds = weak_duration_seconds,
	})
end

function CloudPlayTelemetry.logDisconnectDialogShown(data, dialog_type: string, disconnect_reason: string?)
	logEvent(v.DisconnectDialogShown, data, {
		dialog_type = dialog_type,
		disconnect_reason = disconnect_reason,
	})
end

function CloudPlayTelemetry.logDisconnectDialogAction(data, dialog_type: string, action: string)
	logEvent(v.DisconnectDialogAction, data, {
		dialog_type = dialog_type,
		action = action,
	})
end

function CloudPlayTelemetry.logJoinWithoutCloudPlayAction(data, action_type: string)
	logEvent(v.JoinWithoutCloudPlayActions, data, { action_type = action_type })
end

function CloudPlayTelemetry.logUnsuccessfulJoinSnackbarShown(sessionType: string?, reason: string)
	logEvent(v.UnsuccessfulJoinSnackbarShown, {
		placeId = game.PlaceId,
		universeId = game.GameId,
		sessionType = sessionType,
		isRestyleActive = if sessionType == "cloud" then false else nil,
	}, { reason = reason })
end

function CloudPlayTelemetry.logUnsupportedFeatureShown(feature: string)
	logEvent(v.UnsupportedFeatureShown, getCloudClientContext(), { feature = feature })
end

function CloudPlayTelemetry.logRestyleChipShown()
	logRestyleEvent(v.RestyleChipShown, {}) -- inferred equivalent call
end

function CloudPlayTelemetry.logRestylePopoverOpened()
	logRestyleEvent(v.RestylePopoverOpen, { input_type = UserInputService:GetLastInputType().Name }) -- inferred equivalent call
end

function CloudPlayTelemetry.logRestylePopoverClosed(source: string, open_duration_ms: number)
	logRestyleEvent(v.RestylePopoverClose, { -- inferred equivalent call
		source = source,
		open_duration_ms = math.floor(open_duration_ms),
	})
end

function CloudPlayTelemetry.logRestyleToggled(enabled: boolean, toggle_count_in_session: number)
	logRestyleEvent(v.RestyleToggle, { -- inferred equivalent call
		enabled = enabled,
		toggle_count_in_session = toggle_count_in_session,
	})
end

function CloudPlayTelemetry.logRestyleSessionSummary(data)
	logRestyleEvent(v.RestyleSessionSummary, { -- inferred equivalent call
		end_reason = data.endReason,
		filter_enabled_at_end = data.filterEnabledAtEnd,
		seconds_with_filter_off = math.floor(data.secondsWithFilterOff),
		toggle_count = data.toggleCount,
		popover_open_count = data.popoverOpenCount,
	})
end

return CloudPlayTelemetry