local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local TelemetryService = game:GetService("TelemetryService")

local FriendsChatTabName = require(parent.FriendsChat.FriendsChatTabName)

local v = {
	eventName = "ExpChatStickyTabStarted",
	backends = { "RobloxTelemetryCounter" },
	lastUpdated = { 2026, 11, 12 },
	description = "The sticky tab observer started, once per join. customFields: tab (the saved tab's category, or none), has_restorable_tab.",
	links = "",
}

local v2 = {
	eventName = "ExpChatStickyTabRestored",
	backends = { "RobloxTelemetryCounter" },
	lastUpdated = { 2026, 11, 12 },
	description = "The pending sticky tab was resolved. customFields: tab, outcome (switched/already_on_tab/other_tab_pinned/too_late/developer_default/tab_removed).",
	links = "",
}

local function getTabCategory(text: string): string -- 2 equivalent calls inferred from this helper
	if text == "RBXGeneral" then
		return "general"
	elseif text == "RBXGlobal" then
		return "global"
	elseif text == FriendsChatTabName then
		return "friends"
	elseif string.sub(text, 1, 7) == "RBXTeam" then
		return "team"
	elseif string.sub(text, 1, 11) == "RBXWhisper:" then
		return "whisper"
	elseif string.sub(text, 1, 3) == "RBX" then
		return "other"
	end
	return "developer"
end

local function logCounter(p, customFields) -- 2 equivalent calls inferred from this helper
	TelemetryService:LogCounter(p, { customFields = customFields }, 1)
end

local StickyTabCounters = {}

StickyTabCounters.getTabCategory = getTabCategory

function StickyTabCounters.reportStarted(text: string?, has_restorable_tab: boolean)
	logCounter(v, { -- inferred equivalent call
		tab = if text then getTabCategory(text) else "none", -- inferred equivalent call
		has_restorable_tab = tostring(has_restorable_tab),
	})
end

function StickyTabCounters.reportRestored(text: string, outcome: string)
	logCounter(v2, { -- inferred equivalent call
		tab = getTabCategory(text), -- inferred equivalent call
		outcome = outcome,
	})
end

return StickyTabCounters