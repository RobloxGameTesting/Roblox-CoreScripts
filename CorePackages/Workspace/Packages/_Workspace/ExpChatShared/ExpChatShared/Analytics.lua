local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local TelemetryService = game:GetService("TelemetryService")
local TextChatService = game:GetService("TextChatService")

local ExpChatShared = script:FindFirstAncestor("ExpChatShared")
local parent = ExpChatShared.Parent
local Dictionary = require(parent.llama).Dictionary

local result = require(ExpChatShared.Logger):new("ExpChat/" .. script.Name)

local Analytics = {}
local v = RbxAnalyticsService

local function withDefaultArgs(options)
	return Dictionary.join(options, {
		gameId = tostring(game.GameId),
		placeId = tostring(game.PlaceId),
	})
end

local function setRbxEventStream(p: string, p2: string, value: string, options)
	if v then
		result:debug("Event: {}", value)
		v:SetRBXEventStream(p, p2, value, withDefaultArgs(options or {}))
	end
end

local function sendEventDeferred(p: string, p2: string, p3: string, options)
	if v then
		result:debug("SendEventDeferred: {}", p3)
		v:SendEventDeferred(p, p2, p3, withDefaultArgs(options or {}))
	end
end

function Analytics.with(node)
	v = node or RbxAnalyticsService
end

function Analytics.FireRccAnalyticsWithEventName(p: string, options)
	setRbxEventStream("rcc", "experienceChat", p, options)
end

function Analytics.FireClientAnalyticsWithEventName(p: string, options)
	setRbxEventStream("client", "experienceChat", p, options)
end

function Analytics.reportHistoryReplayed(receivedCount: number, keptCount: number, latencyMs: number)
	Analytics.FireClientAnalyticsWithEventName("HistoryReplayed", {
		receivedCount = receivedCount,
		keptCount = keptCount,
		latencyMs = latencyMs,
	})
end

function Analytics.reportCounter(p: string, value: number?)
	if v then
		result:debug("Counter: {}", p)
		v:ReportCounter(p, value or 1)
	end
end

Analytics.ExpChatChatEnabledUserCountFetchConfig = {
	eventName = "ExpChatChatEnabledUserCountFetch",
	backends = { "RobloxTelemetryCounter" },
	lastUpdated = { 2026, 7, 22 },
	description = "Counts successful and failed attempts to fetch the local chat-enabled system message user count.",
	links = "",
}

function Analytics.reportChatEnabledUserCountFetchResult(flag: boolean)
	TelemetryService:LogCounter(Analytics.ExpChatChatEnabledUserCountFetchConfig, {
		customFields = {
			result = flag and "success" or "failure",
		},
	}, 1)
end

function Analytics.FireRccAnalyticsDeferred(p: string, options)
	sendEventDeferred("RCC", "experienceChat", p, options)
end

function Analytics.TelemetryLogEvent(_, p, customFields, standardizedFields)
	TelemetryService:LogEvent(p, { customFields = customFields, standardizedFields = standardizedFields })
end

Analytics.DefaultStandardizedFields = {
	Enum.TelemetryStandardizedField.AddOsInfo,
	Enum.TelemetryStandardizedField.AddSessionInfo,
	Enum.TelemetryStandardizedField.AddUniverseId,
	Enum.TelemetryStandardizedField.AddPlaceId,
}

function Analytics.reportTextChatCommandClientSent(p, commandName: string)
	TextChatService:SendTextChatCommandClientSent(commandName)
	p.FireClientAnalyticsWithEventName("CommandSent", { commandName = commandName })
end

Analytics.RewriteDropdownToggledConfig = {
	eventName = "RewriteDropdownToggled",
	backends = { "EventIngest" },
	throttlingPercentage = game:DefineFastInt("ExpChatRewriteDropdownToggledThrottlePerMyriad", 10000),
	lastUpdated = { 26, 4, 21 },
	description = "When a user activates the AI rewrite dropdown toggle on a rewritten chat message.",
	links = "",
}

Analytics.ExpChatGlobalChatTabClickedConfig = {
	eventName = "ExpChatGlobalChatTabClicked",
	backends = { "EventIngest" },
	throttlingPercentage = game:DefineFastInt("ExpChatGlobalChatTabClickedThrottlePerMyriad", 0),
	lastUpdated = { 26, 5, 13 },
	description = "When a user selects the Global channel tab in the experience chat channel bar.",
	links = "",
}

Analytics.ExpChatTabClickedConfig = {
	eventName = "ExpChatTabClicked",
	backends = { "EventIngest" },
	throttlingPercentage = game:DefineFastInt("ExpChatTabClickedThrottlePerMyriad", 10000),
	lastUpdated = { 26, 8, 12 },
	description = "When a user clicks any tab in the experience chat channel bar.",
	links = "https://roblox.atlassian.net/wiki/spaces/SOCIAL/pages/4777640083/Friends+Chat+In+Exp+Tech+Spec#Experience-Chat-Tab-Events-Proposal",
}

Analytics.ExpChatTabImpressionConfig = {
	eventName = "ExpChatTabImpression",
	backends = { "EventIngest" },
	throttlingPercentage = game:DefineFastInt("ExpChatTabImpressionThrottlePerMyriad", 10000),
	lastUpdated = { 26, 7, 27 },
	description = "When an experience chat tab is rendered or a tracked field (index, overflow, visibility, badge count) changes.",
	links = "https://roblox.atlassian.net/wiki/spaces/SOCIAL/pages/4777640083/Friends+Chat+In+Exp+Tech+Spec#Experience-Chat-Tab-Events-Proposal",
}

Analytics.ExpChatPresetActionConfig = {
	eventName = "ExpChatPresetAction",
	backends = { "EventIngest" },
	throttlingPercentage = game:DefineFastInt("ExpChatPresetActionThrottlePerMyriad", 10000),
	lastUpdated = { 26, 6, 1 },
	description = "When a user interacts with the preset chat UI.",
	links = "https://roblox.atlassian.net/browse/EXPCHAT-1243",
}

Analytics.ExpChatTabStabilizedConfig = {
	eventName = "ExpChatTabStabilized",
	backends = { "EventIngest" },
	throttlingPercentage = game:DefineFastInt("ExpChatTabStabilizedThrottlePerMyriad", 10000),
	lastUpdated = { 26, 11, 13 },
	description = "Once per play session, when the selected chat tab stabilizes after join or the sticky tab time limit runs out. Logs the intended tab and the stabilized tab.",
	links = "https://docs.google.com/document/d/1cme2Fmmf7CM1A8MuOnsnsErn_MSlWCuGy8-1RgZYmds/edit?tab=t.ctakky1uch8n#heading=h.lkwbj74uj15v",
}

return Analytics