local HttpService = game:GetService("HttpService")
local LocalizationService = game:GetService("LocalizationService")

local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local AcpProtocol = require(script.Parent.Acp.AcpProtocol)
local Localization = require(parent.RobloxAppLocales).Localization
local parseFrame = require(script.Parent.Acp.parseFrame)
local types = require(script.Parent.types)

local set = {
	studio_ask_user = true,
	ask_user = true,
	present_plan = true,
	propose_plan = true,
}

local function extractRawFrame(value)
	if typeof(value) == "string" then
		return value
	end
	if typeof(value) ~= "table" then
		return nil
	end
	for _, key in { "frame", "payload", "message", "data", "body" } do
		local entry = value[key]
		if typeof(entry) == "string" and entry ~= "" then
			return entry
		end
	end
	return nil
end

local function normalizeUniverseId(universeId) -- 2 equivalent calls inferred from this helper
	if typeof(universeId) == "number" and universeId ~= 0 then
		return universeId
	end
	if typeof(universeId) == "string" and universeId ~= "" then
		local number = tonumber(universeId)
		return if number ~= nil and number ~= 0 then number else nil
	end
	return nil
end

local function getUniverseId(params) -- 1 equivalent call inferred from this helper
	local universeId = normalizeUniverseId(params.universeId) -- inferred equivalent call
	if universeId ~= nil then
		return universeId
	end

	local roblox = params._meta and params._meta._roblox
	if typeof(roblox) == "table" then
		return normalizeUniverseId(roblox.universeId) -- inferred equivalent call
	end
	return nil
end

local function valueLooksLikeLocalTool(text): boolean -- 4 equivalent calls inferred from this helper
	return typeof(text) == "string" and set[string.lower(text)] == true
end

local function updateLooksLikeLocalTool(sessionUpdate) -- 1 equivalent call inferred from this helper
	if valueLooksLikeLocalTool(sessionUpdate.kind) or valueLooksLikeLocalTool(sessionUpdate.title) then -- inferred equivalent call
		return true
	end

	local rawInput = sessionUpdate.rawInput
	if typeof(rawInput) == "table" then
		return valueLooksLikeLocalTool(rawInput.name) or valueLooksLikeLocalTool(rawInput.toolName) -- inferred equivalent call
	end

	return false
end

local function getSessionUpdate(frame)
	if frame.kind ~= "notification" then
		return nil, nil, nil, nil
	end

	local notification = frame.notification
	if notification.method ~= AcpProtocol.Notifications.SessionUpdate then
		return nil, nil, nil, nil
	end

	local params = notification.params
	local sessionId = params.sessionId
	local update = params.update
	if typeof(sessionId) ~= "string" or sessionId == "" or typeof(update) ~= "table" then
		return nil, nil, nil, nil
	end

	return update, sessionId, getUniverseId(params), params.pinForBuild == true -- inferred equivalent call
end

local function classifyFrame(frame)
	local sessionUpdate, sessionId, universeId, v = getSessionUpdate(frame)
	if sessionUpdate == nil or sessionId == nil then
		return nil
	end
	if v ~= true then
		return nil
	end

	if sessionUpdate.sessionUpdate == "state_change" and sessionUpdate.state == "idle" then
		return {
			kind = "turn_end",
			sessionId = sessionId,
			universeId = universeId,
		}
	end

	if sessionUpdate.sessionUpdate == "tool_call_update" then
		local status = sessionUpdate.status
		if
			status ~= "completed"
			and status ~= "failed"
			and status ~= "cancelled"
			and updateLooksLikeLocalTool(sessionUpdate) -- inferred equivalent call
		then
			local toolCallId = sessionUpdate.toolCallId
			return {
				kind = "local_tool_call",
				sessionId = sessionId,
				universeId = universeId,
				toolCallId = if typeof(toolCallId) == "string" and toolCallId ~= "" then toolCallId else nil,
			}
		end
	end

	return nil
end

local function classifyRtnDetail(value)
	local rawFrame = extractRawFrame(value)
	if rawFrame == nil then
		return nil
	end

	local frame = parseFrame(rawFrame)
	if frame == nil then
		return nil
	end

	return classifyFrame(frame)
end

local function targetMatchesNotification(p, p2): boolean
	if p == nil then
		return false
	end

	if p.sessionId ~= nil and p.sessionId ~= "" and p.sessionId == p2.sessionId then
		return true
	end

	return p.universeId ~= nil and p2.universeId ~= nil and p.universeId == p2.universeId
end

local function getNotificationId(data): string -- 1 equivalent call inferred from this helper
	if data.kind == "local_tool_call" and data.toolCallId ~= nil then
		return `CreatorAgentResume-{data.sessionId}-{data.toolCallId}`
	end
	return `CreatorAgentResume-{data.sessionId}-{data.kind}`
end

local function getResumeDeepLink(data): string
	local texts = {}
	if data.universeId ~= nil then
		table.insert(texts, `universeid={HttpService:UrlEncode(tostring(data.universeId))}`)
	end
	table.insert(texts, `sessionid={HttpService:UrlEncode(data.sessionId)}`)

	return `roblox://navigation/build?{table.concat(texts, "&")}`
end

local function getToastCopy(data)
	local flag = data.kind == "local_tool_call"
	local localization = Localization.new(LocalizationService.RobloxLocaleId)
	return {
		title = localization:Format(
			flag and "Feature.Build.Notification.Title.NeedInput" or "Feature.Build.Notification.Title.Finished"
		),

		label = localization:Format(
			flag and "Feature.Build.Notification.Message.Continue" or "Feature.Build.Notification.Message.Review"
		),

		dismiss = localization:Format("Feature.Build.Action.Dismiss"),
		resume = localization:Format("Feature.Build.Action.Resume"),
	}
end

local function getActionEventParams(data): string -- 1 equivalent call inferred from this helper
	return HttpService:JSONEncode({
		sessionId = data.sessionId,
		universeId = data.universeId,
		kind = data.kind,
		deepLink = getResumeDeepLink(data),
	})
end

local function getToastVisualItems(data, toastCopy, actionEventParams: string)
	local toastVisualItems = {}

	if data.universeId ~= nil then
		table.insert(toastVisualItems, {
			thumbnail = {
				id = tostring(data.universeId),
				idType = "gameThumbnail",
				visualItemType = "thumbnail",
			},
		})
	end

	table.insert(toastVisualItems, {
		textBody = {
			title = { text = toastCopy.title },
			label = { text = toastCopy.label },
			actions = {},
			eventName = "CreatorAgentResume",
			visualItemType = "textBody",
			actionEventParams = actionEventParams,
		},
	})
	table.insert(toastVisualItems, {
		button = {
			label = { text = toastCopy.dismiss },
			actions = {
				{ actionType = "dismiss" },
			},
			buttonStyle = "Secondary",
			eventName = "CreatorAgentResumeDismiss",
			visualItemType = "button",
		},
	})
	table.insert(toastVisualItems, {
		button = {
			label = { text = toastCopy.resume },
			actions = {},
			buttonStyle = "Primary",
			eventName = "CreatorAgentResume",
			visualItemType = "button",
			actionEventParams = actionEventParams,
		},
	})

	return toastVisualItems
end

local function buildToastNotification(data)
	local toastCopy = getToastCopy(data)
	local unixTimestampMillis = DateTime.now().UnixTimestampMillis
	local actionEventParams = getActionEventParams(data) -- inferred equivalent call
	return {
		notificationType = "CreatorAgentResume",
		deliverTimestamp = unixTimestampMillis,
		notificationReceivedTimestampMs = unixTimestampMillis,
		content = {
			currentState = "Default",
			notificationType = "CreatorAgentResume",
			id = getNotificationId(data), -- inferred equivalent call
			minVersion = 0,
			priority = 1,
			clientEventsPayload = {},
			states = {
				Default = {
					layoutKey = "CreatorAgentResume",
					name = "Default",
					timeOnScreenMs = 12000,
					visualItems = getToastVisualItems(data, toastCopy, actionEventParams),
				},
			},
		},
	}
end

return {
	NotificationType = "CreatorAgentResume",
	ResumeEventName = "CreatorAgentResume",
	CapRtnNamespace = AcpProtocol.CapRtnNamespace,
	classifyFrame = classifyFrame,
	classifyRtnDetail = classifyRtnDetail,
	targetMatchesNotification = targetMatchesNotification,
	getNotificationId = getNotificationId,
	getResumeDeepLink = getResumeDeepLink,
	buildToastNotification = buildToastNotification,
}