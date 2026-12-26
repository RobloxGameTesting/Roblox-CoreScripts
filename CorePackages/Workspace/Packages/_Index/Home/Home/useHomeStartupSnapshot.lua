local GuiService = game:GetService("GuiService")
local TelemetryService = game:GetService("TelemetryService")

local Home = script:FindFirstAncestor("Home")
local parent = Home.Parent

local React = require(parent.React)
local getSduiApiStore = require(parent.SduiSharedUtilities).getSduiApiStore

local HomeConstants = require(Home.HomeConstants)

local durations = { 3, 10 }

local v = {
	eventName = "sduiHomeStartupSnapshot",
	backends = { "EventIngest", "Points" },
	throttlingPercentage = game:DefineFastInt("SduiHomeStartupSnapshotHundredthsPercent", 10000),

	lastUpdated = { 26, 11, 12 },
	description = "SDUI Home feed, mount and selection state shortly after Home mounts",
}

local function getSelectionBucket(ancestor) -- 1 equivalent call inferred from this helper
	local selectedCoreObject = GuiService.SelectedCoreObject or GuiService.SelectedObject
	if selectedCoreObject == nil then
		return "none"
	end
	return ancestor and selectedCoreObject:IsDescendantOf(ancestor) and "home" or "outside"
end

local function getSelectableBucket(instance): string
	if instance == nil then
		return "noFrame"
	end
	local count = 0
	for _, guiObject in instance:GetDescendants() do
		if guiObject:IsA("GuiObject") and guiObject.Selectable and guiObject.Visible then
			count += 1
			if count >= 6 then
				return "6+"
			end
		end
	end
	return count == 0 and "0" or "1-5"
end

local function logSnapshot(stage: string, p, p2)
	local sduiApiStore = getSduiApiStore()
	local configKey = HomeConstants.ConfigKey
	local status = sduiApiStore.getData(configKey).status(false)
	TelemetryService:LogEvent(v, {
		customFields = {
			stage = stage,
			status = if status == "Ready" or status == "NotReady" or status == "Failed" then status else "unknown",
			hasRoot = tostring(sduiApiStore.getRootConfig(configKey, false, HomeConstants.FeedEntryCacheKey) ~= nil),
			inFlight = tostring(sduiApiStore.isInFlight(configKey)),

			navFocused = if p2 then tostring(p2.isFocused()) else "unknown",
			selection = getSelectionBucket(p), -- inferred equivalent call
			selectables = getSelectableBucket(p),
		},
		standardizedFields = {
			Enum.TelemetryStandardizedField.AddSessionInfo,
			Enum.TelemetryStandardizedField.AddOsInfo,
		},
	})
end

local function useHomeStartupSnapshot(current, current2)
	local ref = React.useRef(current)
	ref.current = current
	local ref2 = React.useRef(current2)
	ref2.current = current2

	React.useEffect(function()
		local threads = {}
		for k, duration in durations do
			threads[k] = task.delay(duration, function()
				threads[k] = nil
				pcall(logSnapshot, `{duration}s`, ref.current, ref2.current)
			end)
		end

		return function()
			for _, thread in threads do
				task.cancel(thread)
			end
		end
	end, {})
end

return useHomeStartupSnapshot