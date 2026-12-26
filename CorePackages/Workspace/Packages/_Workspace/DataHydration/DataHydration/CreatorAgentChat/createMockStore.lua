local HttpService = game:GetService("HttpService")

local AcpProtocol = require(script.Parent.Acp.AcpProtocol)
local types = require(script.Parent.types)
local parent = script:FindFirstAncestor("DataHydration").Parent
local FFlagDataHydrationAccountReset = require(parent.SharedFlags).FFlagDataHydrationAccountReset
local createCreatorAgentChatStore = require(script.Parent.createCreatorAgentChatStore)
local FFlagBuildExperiencePromptQueue = require(script.Parent.FFlagBuildExperiencePromptQueue)
local mockQueueServerTypes = require(script.Parent.Queue.mockQueueServerTypes)

local function isoNow() -- 7 equivalent calls inferred from this helper
	return DateTime.now():ToIsoDate()
end

local function jsonError(id, code: number, message: string, statusCode: number)
	return {
		statusCode = statusCode,
		responseBody = HttpService:JSONEncode({
			jsonrpc = "2.0",
			id = id,
			error = { code = code, message = message },
		}),
	}
end

local function jsonOk(id, result)
	return {
		statusCode = 200,
		responseBody = HttpService:JSONEncode({ jsonrpc = "2.0", id = id, result = result }),
	}
end

local function streamWords(text: string)
	local result = {}
	local first = true
	for match in text:gmatch("%S+") do
		if first then
			table.insert(result, match)
			first = false
		else
			table.insert(result, " " .. match)
		end
	end
	return result
end

local function httpStatusForCode(p: number): number
	if p == AcpProtocol.ErrorCodes.NotFound then
		return 404
	elseif p == AcpProtocol.ErrorCodes.Gone then
		return 410
	elseif p == AcpProtocol.ErrorCodes.Conflict then
		return 409
	elseif p == AcpProtocol.ErrorCodes.UpstreamUnavailable then
		return 502
	elseif p == AcpProtocol.ErrorCodes.Unauthorized then
		return 401
	elseif p == AcpProtocol.ErrorCodes.Forbidden then
		return 403
	elseif p == AcpProtocol.ErrorCodes.InternalError then
		return 500
	end
	return 400
end

local function createMockStore(options)
	local options2 = options or {}
	local chunkDelay = options2.chunkDelay or 0.04

	local valuesByKey = {}
	local count = 0

	local sequenceNumbers = {}
	local clone = table.clone(options2.initialUnreadGames or {})
	local clone2 = table.clone(options2.initialUnreadPlaytests or {})

	if options2.initialSessions then
		for _, initialSession in options2.initialSessions do
			count += 1
			local sessionId = initialSession.sessionId or ("mock_seed_%08d"):format(count)
			local result = isoNow() -- inferred equivalent call
			valuesByKey[sessionId] = {
				sessionId = sessionId,
				title = initialSession.title,
				createdUtc = result,
				updatedUtc = result,
				closedUtc = nil,
			}
		end
	end

	local function newSessionId(): string -- 1 equivalent call inferred from this helper
		count += 1
		return ("mock_%08d"):format(count)
	end

	local creatorAgentChatStore

	local function emitNotification(sessionId: string, update, sequenceNumber: number)
		creatorAgentChatStore.ingestFrame({
			kind = "notification",
			notification = {
				method = AcpProtocol.Notifications.SessionUpdate,
				params = { sessionId = sessionId, update = update },
			},
		}, { sequenceNumber = sequenceNumber })
	end

	local function emitResponse(id, p)
		creatorAgentChatStore.ingestFrame({
			kind = "response",
			response = {
				jsonrpc = "2.0",
				id = id,
				result = p.result,
				error = p.error,
			},
		})
	end

	local function defaultResponder(data)
		local text = ("Sure! I'll work on \"%s\" for you."):format(data.promptText:sub(1, 60))
		for _, v in streamWords(text) do
			data.emitText(v)
			data.sleep(chunkDelay)
		end
		data.finish("end_turn")
	end

	local function stringResponder(respond: string) -- 1 equivalent call inferred from this helper
		return function(data)
			for _, v in streamWords(respond) do
				data.emitText(v)
				data.sleep(chunkDelay)
			end
			data.finish("end_turn")
		end
	end

	local function pickResponder() -- 1 equivalent call inferred from this helper
		local respond = options2.respond
		if respond == nil then
			return defaultResponder
		elseif typeof(respond) == "string" then
			return stringResponder(respond) -- inferred equivalent call
		end
		return respond
	end

	local count2 = 0

	local queue = if FFlagBuildExperiencePromptQueue then options2.queue else nil

	local function runResponder(id, sessionId: string, items)
		count2 += 1
		local text = tostring(id)
		local messageId = `{text}:user`
		local messageId2 = `{text}:assistant`
		local promptText = ""
		for _, item in items do
			if item.type == "text" and typeof(item.text) == "string" then
				promptText = if promptText == "" then item.text else promptText .. "\n" .. item.text
			end
		end

		local function emitSessionUpdate(update) -- 7 equivalent calls inferred from this helper
			local sequenceNumber = sequenceNumbers[sessionId] or 0
			sequenceNumbers[sessionId] = sequenceNumber + 1
			if options2.onSessionUpdate then
				options2.onSessionUpdate(update, sequenceNumber)
			end
			emitNotification(sessionId, update, sequenceNumber)
		end

		local flag = false

		local function onTurnEnded(isError: boolean) -- 2 equivalent calls inferred from this helper
			count2 -= 1
			if queue == nil then
				return
			end
			if isError then
				queue.serverPause("failed")
			else
				queue.dispatchNext(sessionId)
			end
		end

		local function finishTurn(stop_reason) -- 2 equivalent calls inferred from this helper
			if flag then
				return
			end
			flag = true
			emitSessionUpdate({ -- inferred equivalent call
				sessionUpdate = "state_change",
				state = "idle",
				stop_reason = stop_reason or "end_turn",
			})
			onTurnEnded(stop_reason == "error") -- inferred equivalent call
		end

		local function failTurn(code: number, message: string)
			if flag then
				return
			end
			flag = true
			emitResponse(id, { error = { code = code, message = message } })
			onTurnEnded(true) -- inferred equivalent call
		end

		emitSessionUpdate({ -- inferred equivalent call
			sessionUpdate = "state_change",
			state = "running",
		})
		emitSessionUpdate({ -- inferred equivalent call
			sessionUpdate = "user_message",
			messageId = messageId,
			content = items,
		})

		local v = {
			sessionId = sessionId,
			promptText = promptText,
			promptBlocks = items,
			sleep = task.wait,
			emitText = function(text)
				emitSessionUpdate({ -- inferred equivalent call
					sessionUpdate = "agent_message_chunk",
					messageId = messageId2,
					content = { type = "text", text = text },
				})
			end,
			emitToolCall = function(data)
				emitSessionUpdate({ -- inferred equivalent call
					sessionUpdate = "tool_call_update",
					toolCallId = data.toolCallId,
					title = data.title,
					kind = data.kind,
					status = data.status,
					rawInput = data.rawInput,
				})
			end,
			updateToolCall = function(toolCallId, data)
				emitSessionUpdate({ -- inferred equivalent call
					sessionUpdate = "tool_call_update",
					toolCallId = toolCallId,
					status = data.status,
					rawOutput = data.rawOutput,
					content = data.content,
				})
			end,
			setTitle = function(title)
				local value = valuesByKey[sessionId]
				if value then
					value.title = title
					value.updatedUtc = isoNow() -- inferred equivalent call
				end
				emitSessionUpdate({ sessionUpdate = "session_info_update", title = title }) -- inferred equivalent call
			end,
			finish = function(stop_reason)
				finishTurn(stop_reason) -- inferred equivalent call
			end,
			fail = function(code, message)
				failTurn(code, message)
			end,
		}

		task.spawn(function()
			local function callResponder()
				pickResponder()(v) -- inferred equivalent call
				return nil
			end
			local success, result = pcall(callResponder)
			if not success then
				failTurn(AcpProtocol.ErrorCodes.InternalError, "Mock responder errored: " .. tostring(result))
			elseif not flag then
				finishTurn() -- inferred equivalent call
			end
		end)
	end

	local function startServerSentTurn(sessionId: string, data, id: string)
		local list = {}
		if data.text ~= nil and data.text ~= "" then
			table.insert(list, { type = "text", text = data.text })
		end
		if data.resources ~= nil then
			for _, resource in data.resources do
				table.insert(list, resource)
			end
		end
		if data.images ~= nil then
			for _, image in data.images do
				table.insert(list, { type = "image", uri = image.uri })
			end
		end
		local value = valuesByKey[sessionId]
		if value ~= nil then
			value.updatedUtc = isoNow() -- inferred equivalent call
		end
		runResponder(id, sessionId, list)
	end
	if queue ~= nil then
		queue.setServerDispatch({
			isIdle = function(_: string): boolean
				return count2 == 0
			end,
			start = function(sessionId: string, data, p: string)
				startServerSentTurn(sessionId, data, p)
			end,
		})
	end

	local function findSession(sessionId: string) -- 7 equivalent calls inferred from this helper
		local value = valuesByKey[sessionId]
		if value == nil or value.closedUtc ~= nil then
			return nil, { code = AcpProtocol.ErrorCodes.NotFound, message = "session not found" }
		end
		return value, nil
	end

	local function sessionListEntry(data)
		local state = {
			sessionId = data.sessionId,
			title = data.title,
			updatedAt = data.updatedUtc,
		}
		if data.project ~= nil then
			state._meta = {
				_roblox = { universeId = data.project.universeId },
			}
		end
		return state
	end

	local function unreadPage(list, cursor: string?, limit: number)
		local v = cursor and tonumber(cursor) or 0
		local result = {}
		for i = v + 1, math.min(v + limit, #list) do
			table.insert(result, list[i])
		end
		local sum = v + #result
		return result, if sum < #list then tostring(sum) else nil
	end

	local functions = {
		[AcpProtocol.Methods.UnreadSummary] = function()
			return {
				hasUnreadGames = #clone > 0,
				hasUnreadPlaytests = #clone2 > 0,
				reasonsVersion = if options2.supportsUnreadReasons then 1 else nil,
			}, nil
		end,

		[AcpProtocol.Methods.UnreadList] = function(data)
			local limit = math.clamp(data.limit or 20, 1, 100)

			local entries, nextCursor = unreadPage(if data.kind == "game" then clone else clone2, data.cursor, limit)
			return { entries = entries, nextCursor = nextCursor }, nil
		end,
		[AcpProtocol.Methods.UnreadAck] = function(data)
			local clone3 = if data.kind == "game" then clone else clone2
			for index, v in clone3 do
				if v.universeId == data.universeId then
					if options2.supportsUnreadReasons and data.kind == "game" and data.event ~= nil then
						local reasons = v.reasons or { "activity" }
						local reasons2 = {}
						for _, reason in reasons do
							if reason == "content_rating" then
								table.insert(reasons2, reason)
							end
						end
						if #reasons2 > 0 then
							clone3[index] = { universeId = v.universeId, reasons = reasons2 }
							return { cleared = #reasons2 < #reasons, stillUnread = true, reasons = reasons2 }, nil
						end
					end
					table.remove(clone3, index)
					return { cleared = true }, nil
				end
			end

			return { cleared = false }, nil
		end,
		[AcpProtocol.Methods.Initialize] = function()
			return {
				protocolVersion = AcpProtocol.ProtocolVersion,
				capabilities = {
					session = {
						load = {},
						prompt = { image = true, audio = false, embeddedContext = true },
						mcp = { http = {} },
					},
					_meta = { _roblox = { localToolExecution = true } },
				},
				agentInfo = { name = "mock-my-stats-service", version = "0.0.1-mock" },
			}, nil
		end,
		[AcpProtocol.Methods.SessionNew] = function(p)
			local project = AcpProtocol.extractSessionNewProject(p)
			if project == nil then
				return nil, {
					code = AcpProtocol.ErrorCodes.InvalidParams,
					message = "_meta._roblox universeId/placeId is required on session/new",
				}
			end

			local sessionId: string = newSessionId() -- inferred equivalent call
			local result = isoNow() -- inferred equivalent call
			valuesByKey[sessionId] = {
				sessionId = sessionId,
				title = nil,
				createdUtc = result,
				updatedUtc = result,
				closedUtc = nil,
				project = project,
			}
			local queueCapability
			if FFlagBuildExperiencePromptQueue and options2.queue ~= nil then
				queueCapability = options2.queueCapability or { v = 1, dispatch = "server" }
			end

			if FFlagDataHydrationAccountReset and options2.models ~= nil then
				return
					{
						sessionId = sessionId,
						_meta = { _roblox = { models = options2.models, queue = queueCapability } },
					},
					nil
			end
			if queueCapability ~= nil then
				return { sessionId = sessionId, _meta = { _roblox = { queue = queueCapability } } }, nil
			end
			return { sessionId = sessionId }, nil
		end,
		[AcpProtocol.Methods.SessionList] = function(_)
			local sessions = {}
			for _, value in valuesByKey do
				if value.closedUtc == nil then
					table.insert(sessions, sessionListEntry(value))
				end
			end
			table.sort(sessions, function(a, b)
				return (a.updatedAt or "") > (b.updatedAt or "")
			end)
			return { sessions = sessions }, nil
		end,
		[AcpProtocol.Methods.SessionFindByUniverse] = function(p)
			if typeof(p.universeId) ~= "number" or p.universeId == 0 then
				return nil, {
					code = AcpProtocol.ErrorCodes.InvalidParams,
					message = "universeId is required",
				}
			end
			local sessions = {}

			for _, value in valuesByKey do
				if value.closedUtc == nil and value.project ~= nil and value.project.universeId == p.universeId then
					table.insert(sessions, sessionListEntry(value))
				end
			end
			table.sort(sessions, function(a, b)
				return (a.updatedAt or "") > (b.updatedAt or "")
			end)
			return { sessions = sessions }, nil
		end,
		[AcpProtocol.Methods.SessionLoad] = function(p)
			local session, v = findSession(p.sessionId) -- inferred equivalent call
			if v then
				return nil, v
			end
			return {
				_meta = {
					_roblox = {
						models = if FFlagDataHydrationAccountReset then options2.models else nil,
						queue = if FFlagBuildExperiencePromptQueue and options2.queue ~= nil and p.historyPageToken == nil
							then options2.queueCapability or { v = 1, dispatch = "server" }
							else nil,

						universeId = if session.project ~= nil then session.project.universeId else nil,
					},
				},
			}, nil
		end,

		[AcpProtocol.Methods.QueueGet] = function(p)
			local queue = if FFlagBuildExperiencePromptQueue then options2.queue else nil
			if queue == nil then
				return nil, { code = AcpProtocol.ErrorCodes.MethodNotFound, message = "Method not found" }
			end
			local _, v = findSession(p.sessionId) -- inferred equivalent call
			if v then
				return nil, v
			end
			return queue.get(p)
		end,
		[AcpProtocol.Methods.QueueApply] = function(p)
			local queue = if FFlagBuildExperiencePromptQueue then options2.queue else nil
			if queue == nil then
				return nil, { code = AcpProtocol.ErrorCodes.MethodNotFound, message = "Method not found" }
			end
			local _, v = findSession(p.sessionId) -- inferred equivalent call
			if v then
				return nil, v
			end
			return queue.apply(p)
		end,
		[AcpProtocol.Methods.SessionReadTasks] = function(p)
			local _, v = findSession(p.sessionId) -- inferred equivalent call
			if v then
				return nil, v
			end
			return { tasks = {} }, nil
		end,
		[AcpProtocol.Methods.SessionCancel] = function(p)
			local _, v = findSession(p.sessionId) -- inferred equivalent call
			if v then
				return nil, v
			end

			if queue ~= nil and count2 > 0 then
				queue.serverPause("stopped")
			end
			return {}, nil
		end,
		[AcpProtocol.Methods.SessionDelete] = function(p)
			local value = valuesByKey[p.sessionId]
			if value == nil then
				return nil, { code = AcpProtocol.ErrorCodes.NotFound, message = "session not found" }
			end
			value.closedUtc = isoNow() -- inferred equivalent call
			return {}, nil
		end,
		[AcpProtocol.Methods.SessionUpdateInfo] = function(p)
			local session, v = findSession(p.sessionId) -- inferred equivalent call
			if v then
				return nil, v
			end
			if p.title ~= nil then
				session.title = p.title
				session.updatedUtc = isoNow() -- inferred equivalent call
			end
			return {}, nil
		end,
		[AcpProtocol.Methods.SessionSaveAndPublish] = function(_)
			return { status = "success", version = "1" }, nil
		end,
		[AcpProtocol.Methods.AdCampaignEligibility] = function(p)
			if typeof(p.universeId) ~= "number" or p.universeId <= 0 then
				return nil, { code = AcpProtocol.ErrorCodes.InvalidParams, message = "universeId is required" }
			end
			return {
				schemaVersion = 2,
				userEligible = true,
				universeEligible = true,
				freeCreditsRemaining = 1,
				cardType = "promote_free",
				ineligibleReasons = {},
				offer = {
					displayAmountRobux = 0,
					durationDays = 3,
				},
				offers = {
					{
						campaignOption = "feedback",
						fundingType = "free",
						durationDays = 3,
						priceRobux = 500,
					},
					{
						campaignOption = "plays",
						fundingType = "paid",
						durationDays = 7,
						priceRobux = 2000,
					},
				},
			}, nil
		end,

		[AcpProtocol.Methods.AdCampaignCheckFunds] = function(p)
			if p.campaignOption ~= "feedback" and p.campaignOption ~= "plays" then
				return nil, { code = AcpProtocol.ErrorCodes.InvalidParams, message = "campaignOption is required" }
			end
			return { canFund = true, fundingSource = "robux" }, nil
		end,
		[AcpProtocol.Methods.AdCampaignCreate] = function(data)
			if typeof(data.universeId) ~= "number" or data.universeId <= 0 then
				return nil, { code = AcpProtocol.ErrorCodes.InvalidParams, message = "universeId is required" }
			end
			if typeof(data.idempotencyKey) ~= "string" or data.idempotencyKey == "" then
				return nil, { code = AcpProtocol.ErrorCodes.InvalidParams, message = "idempotencyKey is required" }
			end
			return {
				campaignId = "mock_campaign_0001",
				status = "in_review",
				toolCallId = data.toolCallId,
			}, nil
		end,
	}

	local function dispatch(data)
		if data.method == AcpProtocol.Methods.SessionPrompt then
			local session, result = findSession(data.params.sessionId) -- inferred equivalent call
			if result then
				return jsonError(data.id, result.code, result.message, httpStatusForCode(result.code))
			end

			local queue = if FFlagBuildExperiencePromptQueue then options2.queue else nil
			local roblox
			if queue ~= nil and typeof(data.params._meta) == "table" then
				roblox = data.params._meta._roblox
			end

			if queue ~= nil and typeof(roblox) == "table" and roblox.queue == "v1" then
				local queueClaim = roblox.queueClaim
				local submitClaim
				if typeof(queueClaim) == "table" and typeof(queueClaim.claimId) == "string" then
					submitClaim = queue.submitClaim(queueClaim.claimId)
				elseif queue.hasPending() then
					submitClaim = "queue_nonempty"
				end
				if submitClaim ~= nil then
					return jsonError(
						data.id,
						AcpProtocol.ErrorCodes.Conflict,
						`queued prompt refused: {submitClaim}`,
						httpStatusForCode(AcpProtocol.ErrorCodes.Conflict)
					)
				end
			end
			session.updatedUtc = isoNow() -- inferred equivalent call
			runResponder(data.id, data.params.sessionId, data.params.prompt or {})
			if FFlagDataHydrationAccountReset then
				return { statusCode = 202, responseBody = "" }
			end
			return jsonOk(data.id, {})
		end

		local callback = functions[data.method]
		if callback == nil then
			return jsonError(data.id, AcpProtocol.ErrorCodes.MethodNotFound, "Method not found: " .. data.method, 404)
		end

		local success, result, result2 = pcall(callback, data.params or {})
		if not success then
			return jsonError(data.id, AcpProtocol.ErrorCodes.InternalError, tostring(result), 500)
		end
		if result2 then
			return jsonError(data.id, result2.code, result2.message, httpStatusForCode(result2.code))
		end
		return jsonOk(data.id, result)
	end

	creatorAgentChatStore = createCreatorAgentChatStore({
		network = {
			request = function(p, callback)
				local data = HttpService:JSONDecode(p.body or "{}")

				if
					typeof(data) == "table"
					and typeof(data.result) == "table"
					and data.result.tool_name == "ask_tool"
				then
					callback(true, { statusCode = 200, responseBody = '{"jsonrpc":"2.0","id":1,"result":{}}' })
					return function() end
				end
				callback(true, dispatch(data))
				return function() end
			end,
		},
		baseUrl = "mock://my-stats/v2",
	})

	return creatorAgentChatStore
end

return createMockStore