local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)

local getCurrentExperienceProject = require(script.Parent.getCurrentExperienceProject)
local getDefaultTemplatePlaceId = require(script.Parent.getDefaultTemplatePlaceId)

local Debug = CreatorAgentChat.debug

local function awaitRequestHandle(state, endTime: number)
	while state(false).status == "pending" do
		if os.clock() >= endTime then
			return state(false)
		end
		task.wait()
	end
	return state(false)
end

local function runSyncRpc(method: string, callback, callback2)
	local startTime = os.clock()
	local result = callback()
	local result2 = awaitRequestHandle(result.state, os.clock() + 30)
	local elapsedMs = math.floor((os.clock() - startTime) * 1000)

	if result2.status == "succeeded" then
		local detail = "succeeded"
		if callback2 then
			detail = callback2(result2.result)
		end
		return {
			method = method,
			status = "ok",
			detail = detail,
			elapsedMs = elapsedMs,
		}
	elseif result2.status == "pending" then
		return {
			method = method,
			status = "fail",
			detail = "timed out (still pending)",
			elapsedMs = elapsedMs,
		}
	end
	return {
		method = method,
		status = "fail",
		detail = result2.error or "failed",
		elapsedMs = elapsedMs,
	}
end

local function skipResult(method: string, detail: string) -- 6 equivalent calls inferred from this helper
	return {
		method = method,
		status = "skip",
		detail = detail,
		elapsedMs = nil,
	}
end

local function formatResultLine(data): string -- 1 equivalent call inferred from this helper
	local text = data.status == "ok" and "OK" or data.status == "skip" and "SKIP" or "FAIL"
	local text2 = if data.elapsedMs then ` ({data.elapsedMs}ms)` else ""
	return `[{text}] {data.method}{text2} — {data.detail}`
end

local function buildSummary(url: string, results): string
	local list = {
		"CAS API smoke test",
		url,
		"",
	}
	for _, result in results do
		table.insert(list, formatResultLine(result)) -- inferred equivalent call
	end

	local count = 0
	local count2 = 0
	local count3 = 0
	for _, result in results do
		if result.status == "ok" then
			count += 1
		elseif result.status == "skip" then
			count3 += 1
		else
			count2 += 1
		end
	end
	table.insert(list, "")
	table.insert(list, `Summary: {count} ok, {count2} fail, {count3} skip`)

	return table.concat(list, "\n")
end

local function runSessionPromptSmoke(data, sessionId: string?, universeId: number?) -- 1 equivalent call inferred from this helper
	if sessionId == nil then
		return skipResult("session/prompt", "requires session/new to succeed first") -- inferred equivalent call
	end

	local startTime = os.clock()
	local state = {
		sessionId = sessionId,
		prompt = "smoke test",
	}
	if universeId ~= nil then
		state._meta = {
			_roblox = {
				providerConfig = { universeId = universeId },
			},
		}
	end

	local sessionPrompt = data.sessionPrompt(state)
	local endTime = os.clock() + 30
	while sessionPrompt.state(false).status == "queued" do
		if os.clock() >= endTime then
			return {
				method = "session/prompt",
				status = "fail",
				detail = "timed out waiting for POST ack (still queued)",
				elapsedMs = math.floor((os.clock() - startTime) * 1000),
			}
		end

		task.wait()
	end

	while not sessionPrompt.state(false).isDone do
		if os.clock() >= endTime then
			return {
				method = "session/prompt",
				status = "fail",
				detail = "timed out waiting for CAP completion",
				elapsedMs = math.floor((os.clock() - startTime) * 1000),
			}
		end

		task.wait()
	end

	local elapsedMs = math.floor((os.clock() - startTime) * 1000)
	local state2 = sessionPrompt.state(false)
	if state2.status == "failed" then
		return {
			method = "session/prompt",
			status = "fail",
			detail = state2.error or "POST failed",
			elapsedMs = elapsedMs,
		}
	end

	local detail
	if state2.isDone then
		detail = `CAP completed ({state2.status}, stopReason={state2.stopReason or "?"})`
	else
		detail = "POST accepted (202); CAP stream not completed in window"
	end

	return {
		method = "session/prompt",
		status = "ok",
		detail = detail,
		elapsedMs = elapsedMs,
	}
end

local function runCreatorAgentSmokeTest(data, p: number?, p2: number?)
	local creatorAgentAcp = CreatorAgentChat.resolveCreatorAgentAcp()
	local results = {}
	local currentExperienceProject = getCurrentExperienceProject()
	local universeId = p or currentExperienceProject.universeId
	local placeId = p2 or currentExperienceProject.placeId or getDefaultTemplatePlaceId()

	Debug.log("info", "CAS smoke test starting", {
		acpUrl = creatorAgentAcp.url,
		universeId = universeId,
		placeId = placeId,
	})

	local sessionId

	local initialize = runSyncRpc("initialize", function()
		return data.initialize({ protocolVersion = 2 })
	end, function(p): string
		if typeof(p) == "table" and typeof(p.agentInfo) == "table" then
			return `agent={p.agentInfo.name or "?"} v{p.agentInfo.version or "?"}`
		end
		return "succeeded"
	end)
	table.insert(results, initialize)

	local v = if universeId == nil
		then skipResult("session/new", "requires universeId (game.GameId is 0 or not in an experience)") -- inferred equivalent call
		else runSyncRpc("session/new", function()
			return data.sessionNew({
				project = {
					universeId = universeId,
					placeId = placeId,
				},
				application = "build",
			})
		end, function(p): string
			if typeof(p) ~= "table" or typeof(p.sessionId) ~= "string" or p.sessionId == "" then
				return "succeeded but missing sessionId"
			end
			sessionId = p.sessionId
			return `sessionId={sessionId}`
		end)

	if v.status == "ok" and sessionId == nil then
		v = {
			method = "session/new",
			status = "fail",
			detail = "succeeded but missing sessionId in result",
			elapsedMs = v.elapsedMs,
		}
	elseif v.status == "fail" then
		v.detail = Debug.rpcFailureMessage("session/new", {
			status = "failed",
			error = v.detail,
		})
	end
	table.insert(results, v)

	local list = runSyncRpc("session/list", function()
		return data.sessionList()
	end, function(p): string
		local sessions = if typeof(p) == "table" and p.sessions then p.sessions else {}
		return `{#sessions} session(s)`
	end)
	table.insert(results, list)

	if sessionId == nil then
		table.insert(results, skipResult("session/load", "requires session/new")) -- inferred equivalent call
		table.insert(results, skipResult("_roblox/session/update_info", "requires session/new")) -- inferred equivalent call
		table.insert(results, skipResult("session/cancel", "requires session/new")) -- inferred equivalent call
		table.insert(results, skipResult("_roblox/session/delete", "requires session/new")) -- inferred equivalent call
		table.insert(results, runSessionPromptSmoke()) -- inferred equivalent call
	else
		local load = runSyncRpc("session/load", function()
			return data.sessionLoad(sessionId)
		end)
		table.insert(results, load)

		local updateInfo = runSyncRpc("_roblox/session/update_info", function()
			return data.sessionUpdateInfo(sessionId, "BuildExperience smoke test")
		end)
		table.insert(results, updateInfo)

		table.insert(results, runSessionPromptSmoke(data, sessionId, universeId))

		local cancel = runSyncRpc("session/cancel", function()
			return data.sessionCancel(sessionId)
		end)
		table.insert(results, cancel)

		local delete = runSyncRpc("_roblox/session/delete", function()
			return data.sessionDelete(sessionId)
		end)
		table.insert(results, delete)
	end

	local summary = buildSummary(creatorAgentAcp.url, results)
	Debug.log("info", "CAS smoke test complete", {
		results = results,
		summary = summary,
	})

	return {
		acpUrl = creatorAgentAcp.url,
		results = results,
		summary = summary,
	}
end

return runCreatorAgentSmokeTest