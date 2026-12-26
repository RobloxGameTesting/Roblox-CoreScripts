local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local FFlagBuildExperienceUnreadDotPolish = require(parent.SharedFlags).FFlagBuildExperienceUnreadDotPolish
local sendBuildExperienceEvent = require(script.Parent.sendBuildExperienceEvent)

local dict = {
	openGame = "OpenGame",
	leaveChat = "LeaveChat",
	launchPlaytest = "LaunchPlaytest",
}
local byKind = {
	timeout = "Timeout",
	transport = "Transport",
	http = "Http",
	rpc_error = "RpcError",
	unknown = "Unknown",
}

local set = {}

local set2 = {}

local dict2 = {}

local function elapsedMs(at: number): string -- 1 equivalent call inferred from this helper
	return tostring(math.round((os.clock() - at) * 1000))
end

local function joinReasons(list): string? -- 1 equivalent call inferred from this helper
	if list == nil or #list == 0 then
		return nil
	end
	local clone = table.clone(list)
	table.sort(clone)
	return table.concat(clone, ",")
end

local function toBooleanString(flag: boolean): string -- 1 equivalent call inferred from this helper
	return flag and "true" or "false"
end

local function rowGranularity(universeId: number?, p) -- 2 equivalent calls inferred from this helper
	return {
		universeId = universeId,
		placeId = if p ~= nil then p.placeId else nil,
		conversationId = if p ~= nil then p.conversationId else nil,
	}
end

local function mergeIds(ids, p) -- 2 equivalent calls inferred from this helper
	if p == nil then
		return ids
	end
	if ids == nil then
		return p
	end
	return {
		placeId = p.placeId or ids.placeId,
		conversationId = p.conversationId or ids.conversationId,
	}
end

local function shownParameters(trigger: string, kind: string, p) -- 2 equivalent calls inferred from this helper
	return {
		trigger = trigger,
		kind = kind,
		msSinceShown = if p ~= nil then elapsedMs(p.at) else nil, -- inferred equivalent call
		shownReasons = if p ~= nil then p.reasons else nil,
	}
end

local function reportUnreadAck(data)
	local trigger = (if FFlagBuildExperienceUnreadDotPolish then data.trigger else nil)
		or dict[data.event or ""]
		or data.kind == "playtest" and "LaunchPlaytest"
		or "OpenGame"
	local kind = data.kind == "playtest" and "Playtest" or "Game"
	local text = data.kind .. ":" .. data.universeId
	local entry = dict2[text]

	local rowGranularity2 = rowGranularity( -- inferred equivalent call
		tonumber(data.universeId),
		if FFlagBuildExperienceUnreadDotPolish and entry ~= nil and trigger == "OpenGame" then entry.ids else nil
	)
	if data.result == "Cleared" then
		sendBuildExperienceEvent("BUILD_UNREAD_DOT_CLEARED", rowGranularity2, shownParameters(trigger, kind, entry)) -- inferred equivalent call
		dict2[text] = nil
	elseif data.result == "StillUnread" then
		sendBuildExperienceEvent(
			"BUILD_UNREAD_ACK_STILL_UNREAD",
			rowGranularity2,
			shownParameters(trigger, kind, entry) -- inferred equivalent call
		)
	else
		local failure = data.failure
		sendBuildExperienceEvent("BUILD_UNREAD_ACK_FAILED", rowGranularity2, {
			trigger = trigger,
			kind = kind,
			error = failure ~= nil and byKind[failure.kind] or "Unknown",
			httpStatusCode =
				if failure ~= nil and failure.httpStatusCode ~= nil then tostring(failure.httpStatusCode) else nil,
		})
	end
end

local function reportUnreadDotShown(surface: string, kind: string, value: string?, list, p)
	local text = surface .. ":" .. (value or "")
	local text2
	if value ~= nil then
		text2 = (kind == "Playtest" and "playtest:" or "game:") .. value
	end

	local v = if FFlagBuildExperienceUnreadDotPolish then p else nil
	local v2 = if text2 ~= nil then dict2[text2] else nil
	if set[text] then
		if v2 ~= nil then
			v2.ids = mergeIds(v2.ids, v) -- inferred equivalent call
		end
		return
	end
	set[text] = true
	local reasons = joinReasons(list) -- inferred equivalent call
	if text2 ~= nil then
		dict2[text2] = {
			at = os.clock(),
			reasons = reasons,
			ids = mergeIds(if v2 ~= nil then v2.ids else nil, v), -- inferred equivalent call
		}
	end
	sendBuildExperienceEvent(
		"BUILD_UNREAD_DOT_SHOWN",
		rowGranularity(if value ~= nil then tonumber(value) else nil, v), -- inferred equivalent call
		{
			surface = surface,
			kind = kind,
			reasons = reasons,
		}
	)
end

local function forgetDot(p: string, value: string?)
	local text = p .. ":" .. (value or "")
	set[text] = nil
	set2[text] = nil
end

local function reportUnreadDotOpened(surface: string)
	local text = surface .. ":"
	if set2[text] then
		return
	end
	set2[text] = true
	sendBuildExperienceEvent("BUILD_UNREAD_DOT_OPENED", {}, { surface = surface })
end

local function reasonsByUniverseId(items)
	local reasonsByUniverseId2 = {}
	if items == nil then
		return reasonsByUniverseId2
	end
	for _, item in items do
		reasonsByUniverseId2[item.universeId] = item.reasons
	end
	return reasonsByUniverseId2
end

local requests = {
	summary = "Summary",
	game = "GameList",
	playtest = "PlaytestList",
}

local function optionalString(value) -- 5 equivalent calls inferred from this helper
	if value == nil then
		return nil
	end
	if typeof(value) == "boolean" then
		return toBooleanString(value) -- inferred equivalent call
	end
	return tostring(value)
end

local function reportUnreadRefresh(data)
	local failure = data.failure
	local summary = data.summary
	sendBuildExperienceEvent("BUILD_UNREAD_REFRESH", {}, {
		request = requests[data.request] or "Unknown",
		context = data.source,
		result = failure == nil and "Ready" or "Failed",
		durationMs = tostring(math.round(data.durationMs)),
		count = optionalString(data.count), -- inferred equivalent call
		summaryHasGames = optionalString(if summary ~= nil then summary.hasUnreadGames else nil), -- inferred equivalent call
		summaryHasPlaytests = optionalString(if summary ~= nil then summary.hasUnreadPlaytests else nil), -- inferred equivalent call
		reasonsVersion = optionalString(if summary ~= nil then summary.reasonsVersion else nil), -- inferred equivalent call
		error = if failure ~= nil then byKind[failure.kind] or "Unknown" else nil,
		httpStatusCode = optionalString(if failure ~= nil then failure.httpStatusCode else nil), -- inferred equivalent call
	})
end

return {
	reportUnreadAck = reportUnreadAck,
	reportUnreadDotShown = reportUnreadDotShown,
	forgetDot = forgetDot,
	reportUnreadDotOpened = reportUnreadDotOpened,
	reportUnreadRefresh = reportUnreadRefresh,
	reasonsByUniverseId = reasonsByUniverseId,
	resetShownDots = function()
		table.clear(set)
		table.clear(set2)
		table.clear(dict2)
	end,
}