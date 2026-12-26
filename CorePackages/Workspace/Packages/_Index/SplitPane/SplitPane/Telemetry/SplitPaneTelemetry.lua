local SplitPane = script:FindFirstAncestor("SplitPane")
local parent = SplitPane.Parent
local TelemetryService = require(parent.MockableProxyServices).TelemetryService
local LoggingProtocol = require(parent.LoggingProtocol)
local AppSplitView = require(parent.AppSplitView)

local view = { Shown = 1, Hidden = 2 }
local action = { Launch = 1, Toggle = 2, ViewportChanged = 3 }

local control = {
	Back = "back",
	Expand = "expand",
	Close = "close",
}

local v = {
	eventName = "splitPaneViewChange",
	backends = { LoggingProtocol.TelemetryBackends.EventIngest },
	throttlingPercentage = game:DefineFastInt("SplitPaneViewChangeTelemetryThrottleHundredthsPercent", 1),
	lastUpdated = { 2026, 10, 12 },
	description = "Resolved split pane visibility at user-session launch, explicit control activation, or viewport change.",
}
local v2 = {
	eventName = "appLaunchViewport",
	backends = { LoggingProtocol.TelemetryBackends.EventIngest },
	throttlingPercentage = game:DefineFastInt("AppLaunchViewportTelemetryThrottleHundredthsPercent", 10),
	lastUpdated = { 2026, 10, 12 },
	description = "Initial resolved user-session viewport in design-space pixels.",
}

local v3 = {
	eventName = "SplitPane_StateChanged",
	backends = { LoggingProtocol.TelemetryBackends.Counter },
	lastUpdated = { 2026, 10, 12 },
	description = "Resolved pane mode at user-session launch and changes from toggles or viewport changes.",
}
local v4 = {
	eventName = "SplitPane_PaneControlPressed",
	backends = { LoggingProtocol.TelemetryBackends.Counter },
	lastUpdated = { 2026, 10, 12 },
	description = "Activations of the support host Back, Expand/Restore, and Close controls.",
}
local v5 = {
	eventName = "SplitPane_SupportRouteOpened",
	backends = { LoggingProtocol.TelemetryBackends.Counter },
	lastUpdated = { 2026, 10, 12 },
	description = "Root support pane transitions from zero routes to one or more, including remounts and fallback returns.",
}
local causes = { [action.Launch] = "launch", [action.Toggle] = "toggle", [action.ViewportChanged] = "viewport_changed" }

local function getTelemetryStateFromMode(value: string?)
	return value or "inactive"
end

local function logStateChanged(to_state, key: number)
	TelemetryService:LogCounter(v3, { customFields = { to_state = to_state, cause = causes[key] } }, 1)
end

local function logPaneControlPressed(control: string)
	TelemetryService:LogCounter(v4, { customFields = { control = control } }, 1)
end

local function logSupportRouteOpened()
	TelemetryService:LogCounter(v5, {}, 1)
end

local function getIsViewportReady(p): boolean -- 2 equivalent calls inferred from this helper
	local userId = tonumber(p.userId)
	return userId ~= nil and userId > 0 and p.viewportSize ~= nil
end

local function logSplitPaneViewChange(p, action: number): boolean
	if not getIsViewportReady(p) then -- inferred equivalent call
		return false
	end
	local viewportSize = p.viewportSize
	TelemetryService:LogEvent(v, {
		customFields = {
			view = p.view,
			action = action,
			viewport_width = viewportSize.X,
			viewport_height = viewportSize.Y,
		},
	})
	return true
end

local function logAppLaunchViewport(p): boolean
	if not getIsViewportReady(p) then -- inferred equivalent call
		return false
	end
	local viewportSize = p.viewportSize
	TelemetryService:LogEvent(v2, {
		customFields = {
			viewport_width = viewportSize.X,
			viewport_height = viewportSize.Y,
			is_landscape = p.isLandscape,
		},
	})
	return true
end

return {
	View = view,
	Action = action,
	Control = control,
	getTelemetryStateFromMode = getTelemetryStateFromMode,
	logStateChanged = logStateChanged,
	logPaneControlPressed = logPaneControlPressed,
	logSupportRouteOpened = logSupportRouteOpened,
	logSplitPaneViewChange = logSplitPaneViewChange,
	logAppLaunchViewport = logAppLaunchViewport,
}