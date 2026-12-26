local v = game:GetService("TelemetryService")

local throttlingPercentage = game:DefineFastInt("PlayerListReskinViewChangeTelemetryThrottleHundredthsPercent", 10000)

local lastUpdated = { 2026, 8, 13 }

local v2 = {
	eventName = "coreui_playerlist_leaderboard_view_change",
	backends = { "EventIngest" },
	throttlingPercentage = throttlingPercentage,
	lastUpdated = lastUpdated,
	description = "Fired when the leaderboard is shown, hidden, the user switches tabs, a Friends/Global tab fails to load, or the user retries after a load error.",
}

local v3 = {
	eventName = "coreui_playerlist_leaderboard_view_change",
	backends = { "RobloxTelemetryCounter" },
	throttlingPercentage = throttlingPercentage,
	lastUpdated = lastUpdated,
	description = "Counter for leaderboard show / hide / tab-switch / load-error / retry-error view changes.",
}

local v4
local flag = false
local flag2 = false

local function log(action: string, tab: string?)
	local standardizedFields = {
		Enum.TelemetryStandardizedField.AddPlaceId,
		Enum.TelemetryStandardizedField.AddUniverseId,
		Enum.TelemetryStandardizedField.AddSessionInfo,
		Enum.TelemetryStandardizedField.AddPlaySessionId,
	}
	local customFields = { action = action }
	if tab ~= nil then
		customFields.tab = tab
	end

	local fields = { standardizedFields = standardizedFields, customFields = customFields }
	v:LogEvent(v2, fields)
	v:LogCounter(v3, fields, 1)
end

local function logSwitchTab(tab: string)
	v4 = tab
	flag = true
	log("switch_tab", tab)
end

local function logVisibility(flag3: boolean, flag4: boolean?)
	if flag3 and flag4 and not flag then
		flag2 = true
		return
	end
	flag2 = false
	log(flag3 and "show_leaderboard" or "hide_leaderboard", v4)
end

local function logLoadError(tab: string)
	log("load_error", tab)
end

local function logRetryError(tab: string)
	log("retry_error", tab)
end

local function setCurrentTab(currentTab: string?)
	v4 = currentTab
	flag = true
	if flag2 then
		flag2 = false
		log("show_leaderboard", v4)
	end
end

local function clearCurrentTab()
	v4 = nil
	flag = false
end

return {
	logSwitchTab = logSwitchTab,
	logVisibility = logVisibility,
	logLoadError = logLoadError,
	logRetryError = logRetryError,
	setCurrentTab = setCurrentTab,
	clearCurrentTab = clearCurrentTab,
	_setServicesForTesting = function(p)
		v = p
		v4 = nil
		flag = false
		flag2 = false
	end,
}