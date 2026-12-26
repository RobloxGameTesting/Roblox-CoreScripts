local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local UrlBase = require(parent.UrlBuilder).UrlBase
local FFlagDataHydrationAccountReset = require(parent.SharedFlags).FFlagDataHydrationAccountReset
local model = require(script.Parent.Parent.Types.model)

local defineFastString = game:DefineFastString("MyStatsExperienceStatsPath", "/my-stats-service/v1")

local function acpUrl()
	return UrlBase.APIS .. defineFastString
end

local function extractSessionNewProject(p)
	if typeof(p) ~= "table" then
		return nil
	end
	local roblox = p._meta and p._meta._roblox
	if typeof(roblox) == "table" and typeof(roblox.universeId) == "number" and typeof(roblox.placeId) == "number" then
		return roblox
	end
	return nil
end

local function buildSessionNewWireParams(data)
	local roblox = {
		universeId = data.project.universeId,
		placeId = data.project.placeId,
	}
	if data.experiment ~= nil then
		roblox.experiment = data.experiment
	end
	if FFlagDataHydrationAccountReset and data.model ~= nil then
		roblox.model = data.model
	end
	if data.application ~= nil then
		roblox.application = data.application
	end
	if data.chatOpenId ~= nil then
		roblox.chatOpenId = data.chatOpenId
	end
	return {
		cwd = data.cwd,
		mcpServers = data.mcpServers,
		_meta = { _roblox = roblox },
	}
end

local function buildSessionPromptWireParams(data)
	local sessionPromptWireParams = {
		sessionId = data.sessionId,
		prompt = data.prompt,
	}
	if FFlagDataHydrationAccountReset and (data.model ~= nil or data.experiment ~= nil) then
		local clone = if data.meta ~= nil then table.clone(data.meta) else {}
		local clone2 = if clone._roblox ~= nil then table.clone(clone._roblox) else {}
		if data.model ~= nil then
			clone2.model = data.model
		end
		if data.experiment ~= nil then
			clone2.experiment = data.experiment
		end
		clone._roblox = clone2
		sessionPromptWireParams._meta = clone
		return sessionPromptWireParams
	end
	if data.experiment ~= nil then
		local roblox = {}
		if data.meta ~= nil and data.meta._roblox ~= nil then
			for k, v in data.meta._roblox do
				roblox[k] = v
			end
		end
		roblox.experiment = data.experiment
		sessionPromptWireParams._meta = { _roblox = roblox }
	elseif data.meta ~= nil then
		sessionPromptWireParams._meta = data.meta
	end
	return sessionPromptWireParams
end

return {
	acpUrl = acpUrl,
	ACP_PATH = defineFastString,
	ProtocolVersion = 2,
	QueueClientMarker = "v1",
	Methods = {
		Initialize = "initialize",
		SessionNew = "session/new",
		SessionList = "session/list",
		SessionLoad = "session/load",
		SessionPrompt = "session/prompt",
		SessionCancel = "session/cancel",
		SessionFindByUniverse = "_roblox/session/find_by_universe",
		SessionDelete = "_roblox/session/delete",
		SessionUpdateInfo = "_roblox/session/update_info",
		SessionReadTasks = "_roblox/session/read_tasks",
		SessionSaveAndPublish = "_roblox/session/save_and_publish",
		UnreadSummary = "_roblox/unread/summary",
		UnreadList = "_roblox/unread/list",
		UnreadAck = "_roblox/unread/ack",
		QueueGet = "_roblox/queue/get",
		QueueApply = "_roblox/queue/apply",
		AdCampaignEligibility = "_roblox/ad_campaign/eligibility",
		AdCampaignCheckFunds = "_roblox/ad_campaign/check_funds",
		AdCampaignCreate = "_roblox/ad_campaign/create",
		AdCampaignToolCallStatus = "_roblox/ad_campaign/tool_call_status",
	},

	Notifications = { SessionUpdate = "session/update" },

	ErrorCodes = {
		ParseError = -32700,
		InvalidRequest = -32600,
		MethodNotFound = -32601,
		InvalidParams = -32602,
		InternalError = -32603,
		Unauthorized = -32000,
		Forbidden = -32001,
		NotFound = -32002,
		Conflict = -32003,
		UpstreamUnavailable = -32004,
		Gone = -32005,
		OutOfCredits = -32006,
		PayloadTooLarge = -32007,
		InsufficientFunds = -32008,
		MissingThumbnail = -32009,
		AdCreditFundedNotCreated = -32010,
	},

	AskTool = { Name = "ask_tool" },
	CapRtnNamespace = "AssistantPlugin",

	extractSessionNewProject = extractSessionNewProject,
	buildSessionNewWireParams = buildSessionNewWireParams,
	buildSessionPromptWireParams = buildSessionPromptWireParams,
}