local AvatarExperienceAnalytics = script:FindFirstAncestor("AvatarExperienceAnalytics")
local parent = AvatarExperienceAnalytics.Parent

local UnifiedEventLogEnums = require(script.Parent.Parent.UnifiedEventLogEnums)
local UnifiedEventTypes = require(script.Parent.Parent.Generated.UnifiedEventTypes)
local MarketplaceUnifiedAction = UnifiedEventLogEnums.MarketplaceUnifiedAction
local MarketplaceUnifiedActionNumbers = UnifiedEventLogEnums.MarketplaceUnifiedActionNumbers
local sendAXCounterV2 = require(script.Parent.Parent.sendAXCounterV2)

local UnifiedEventEnums = require(parent.UnifiedEventEnums)

local isRunningInStudio = require(parent.AppCommonLib).isRunningInStudio

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FIntAXUnifiedEventCounterFlushSeconds = AvatarExperienceFlags.FIntAXUnifiedEventCounterFlushSeconds

local FIntAXUnifiedEventCounterImpressionFlushSeconds = AvatarExperienceFlags.FIntAXUnifiedEventCounterImpressionFlushSeconds
local FIntAXUnifiedEventCounterMaxKeys = AvatarExperienceFlags.FIntAXUnifiedEventCounterMaxKeys
local FIntAXUnifiedEventCounterIdleSeconds = AvatarExperienceFlags.FIntAXUnifiedEventCounterIdleSeconds
local FFlagAXUnifiedEventCounterDebugLogs = AvatarExperienceFlags.FFlagAXUnifiedEventCounterDebugLogs
local FFlagAXUnifiedEventStrictPayloads = AvatarExperienceFlags.FFlagAXUnifiedEventStrictPayloads

local actionSet = {
	[MarketplaceUnifiedAction.PURCHASE_ATTEMPT] = true,
	[MarketplaceUnifiedAction.PURCHASE_SUCCESS] = true,
}

local actionSet2 = {
	[MarketplaceUnifiedAction.ITEM_IMPRESSION] = true,
	[MarketplaceUnifiedAction.WIDGET_IMPRESSION] = true,
	[MarketplaceUnifiedAction.UI_ELEMENT_IMPRESSION] = true,
	[MarketplaceUnifiedAction.WIDGET_LOADED] = true,
}

local UnifiedEventCounterAggregator = {}

local function newWindow(label: string, maxSeconds: number, tracksPhase: boolean)
	return {
		label = label,
		maxSeconds = maxSeconds,
		buckets = {},
		keyCount = 0,
		pendingFlush = nil,
		recordCount = 0,
		armedAtCount = 0,
		waitedSeconds = 0,
		tracksPhase = tracksPhase,
	}
end

local window = newWindow("short", FIntAXUnifiedEventCounterFlushSeconds, false)
local window2 = newWindow("long", FIntAXUnifiedEventCounterImpressionFlushSeconds, true)

local lastNavigationOpaquePage
local set = {}

local function invertEnum(items)
	local texts = {}
	for k, item in items do
		texts[tostring(item)] = tostring(k)
	end
	return texts
end

local invertedEnum = invertEnum(
	if FFlagAXUnifiedEventStrictPayloads then MarketplaceUnifiedActionNumbers else MarketplaceUnifiedAction
)
local invertedEnum2 = invertEnum(UnifiedEventEnums.MarketplaceUnifiedSurfaceNumbers)

local function toDimensionString(kind: string?): string -- 2 equivalent calls inferred from this helper
	if kind == nil or kind == "" then
		return "Unknown"
	end
	return tostring(kind)
end

local function toElementNameDimension(elementName: string?)
	local lastText = toDimensionString(elementName) -- inferred equivalent call
	while true do
		local text = string.gsub(lastText, "[_:%-]%d+$", "")
		if text == lastText or text == "" then
			return lastText
		end
		lastText = text
	end
end

local function toEnumName(kind, invertedEnum) -- 2 equivalent calls inferred from this helper
	if FFlagAXUnifiedEventStrictPayloads then
		local v = kind == nil and "" or tostring(kind)
		if v == "" then
			return "Unknown"
		end
		return invertedEnum[v] or v
	elseif kind == nil or kind == "" then
		return "Unknown"
	end
	local text = tostring(kind)
	return invertedEnum[text] or text
end

local function debugEnabled() -- 5 equivalent calls inferred from this helper
	return FFlagAXUnifiedEventCounterDebugLogs and isRunningInStudio()
end

local function describe(dimensions): string
	return string.format(
		"action=%s surface=%s page=%s element=%s filterPass=%s conforms=%s",
		dimensions.action,
		dimensions.surface,
		dimensions.navigationPage,
		dimensions.elementName or "-",
		dimensions.filterPass or "-",
		dimensions.conforms or "-"
	)
end

local function bucketKey(dimensions): string
	return table.concat({
		dimensions.action,
		dimensions.surface,
		dimensions.navigationPage,
		dimensions.elementName or "",
		dimensions.filterPass or "",
		dimensions.conforms or "",
	}, "|")
end

local function peekPhase(key: string) -- 2 equivalent calls inferred from this helper
	return set[key] and "Continued" or "Initial"
end

local function takePhase(key: string) -- 1 equivalent call inferred from this helper
	local result = peekPhase(key) -- inferred equivalent call
	set[key] = true
	return result
end

local function emit(dimensions, p: number, phase: string?)
	local state = {
		action = dimensions.action,
		surface = dimensions.surface,
		navigationPage = dimensions.navigationPage,
	}
	if dimensions.elementName ~= nil then
		state.elementName = dimensions.elementName
	end
	if dimensions.filterPass ~= nil then
		state.filterPass = dimensions.filterPass
	end
	if dimensions.conforms ~= nil then
		state.conforms = dimensions.conforms
	end
	if phase ~= nil then
		state.phase = phase
	end
	if debugEnabled() then -- inferred equivalent call
		print(
			string.format(
				"%s SEND increment=%d phase=%s %s",
				"[AXUnifiedEventCounters]",
				p,
				phase or "-",
				describe(dimensions)
			)
		)
	end

	sendAXCounterV2("AXUnifiedEventSent", state, p)
end

local function flushWindow(window)
	if window.pendingFlush ~= nil then
		task.cancel(window.pendingFlush)
		window.pendingFlush = nil
	end

	local buckets = window.buckets
	local keyCount = window.keyCount
	window.buckets = {}
	window.keyCount = 0
	window.waitedSeconds = 0
	if debugEnabled() and keyCount > 0 then -- inferred equivalent call
		print(string.format("%s FLUSH %s %d key(s)", "[AXUnifiedEventCounters]", window.label, keyCount))
	end

	for k, bucket in buckets do
		emit(bucket.dimensions, bucket.count, if window.tracksPhase then takePhase(k) else nil) -- inferred equivalent call
	end
end

function UnifiedEventCounterAggregator.flush()
	flushWindow(window)
	flushWindow(window2)
end

local function scheduleFlush(window)
	if window.pendingFlush ~= nil then
		return
	end

	local duration = math.max(FIntAXUnifiedEventCounterIdleSeconds, 1)
	if debugEnabled() and window.waitedSeconds == 0 then -- inferred equivalent call
		print(
			string.format(
				"%s SCHEDULE %s idle=%ds max=%ds",
				"[AXUnifiedEventCounters]",
				window.label,
				duration,
				window.maxSeconds
			)
		)
	end

	window.armedAtCount = window.recordCount
	window.pendingFlush = task.delay(duration, function()
		window.pendingFlush = nil
		window.waitedSeconds += duration

		local flag = window.recordCount == window.armedAtCount
		if flag or window.waitedSeconds >= window.maxSeconds then
			if debugEnabled() then -- inferred equivalent call
				print(
					string.format(
						"%s CLOSE %s after %ds (%s)",
						"[AXUnifiedEventCounters]",
						window.label,
						window.waitedSeconds,
						flag and "idle" or "max"
					)
				)
			end
			flushWindow(window)
			return
		end

		scheduleFlush(window)
	end)
end

function UnifiedEventCounterAggregator.record(data, flag: boolean?, flag2: boolean?)
	local action = data.action
	if action == nil then
		return
	end

	local navigationOpaquePage = data.navigationOpaquePage or data.navigationPage
	if navigationOpaquePage ~= nil and navigationOpaquePage ~= lastNavigationOpaquePage then
		lastNavigationOpaquePage = navigationOpaquePage
		set = {}
	end

	local dimensions = {
		action = toEnumName(action, invertedEnum), -- inferred equivalent call
		surface = toEnumName(data.surface, invertedEnum2), -- inferred equivalent call
		navigationPage = toDimensionString(data.navigationPage), -- inferred equivalent call
		elementName = if action == MarketplaceUnifiedAction.UI_ELEMENT_CLICK
			then toElementNameDimension(data.elementName)
			else nil,

		filterPass = if flag ~= nil then tostring(flag) else nil,
		conforms = FFlagAXUnifiedEventStrictPayloads and flag2 == false and "false" or nil,
	}

	if actionSet[action] then
		emit(dimensions, 1)
		return
	end

	local window3 = if actionSet2[action] then window2 else window
	window3.recordCount += 1

	local bucketKey2 = bucketKey(dimensions)
	local bucket = window3.buckets[bucketKey2]
	if bucket == nil then
		window3.buckets[bucketKey2] = { dimensions = dimensions, count = 1 }
		window3.keyCount += 1
		if debugEnabled() then -- inferred equivalent call
			print(
				string.format(
					"%s OPEN %s bucket (%d open) phase=%s %s",
					"[AXUnifiedEventCounters]",
					window3.label,
					window3.keyCount,
					if window3.tracksPhase then peekPhase(bucketKey2) else "-", -- inferred equivalent call
					describe(dimensions)
				)
			)
		end
	else
		bucket.count += 1
	end

	if window3.keyCount >= FIntAXUnifiedEventCounterMaxKeys then
		flushWindow(window3)
		return
	end

	scheduleFlush(window3)
end

return UnifiedEventCounterAggregator