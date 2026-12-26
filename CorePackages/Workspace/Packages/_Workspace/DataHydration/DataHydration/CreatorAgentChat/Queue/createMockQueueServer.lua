local HttpService = game:GetService("HttpService")

local types = require(script.Parent.Parent.types)

local mockQueueServerTypes = require(script.Parent.mockQueueServerTypes)

local function clone(value) -- 6 equivalent calls inferred from this helper
	return HttpService:JSONDecode(HttpService:JSONEncode(value))
end

local function isValidId(id): boolean -- 5 equivalent calls inferred from this helper
	return typeof(id) == "string" and string.match(id, "^[%w_%-]+$") ~= nil and #id >= 1 and #id <= 64
end

local function createMockQueueServer(player)
	local sum = 0
	local now2 = if player ~= nil and player.now ~= nil then player.now else nil
	local function now() -- 9 equivalent calls inferred from this helper
		local v = if now2 ~= nil then now2() else 1_800_000_000_000
		return v + sum
	end

	local doc = { items = {}, paused = false, pauseReason = nil, inflight = nil, accepted = nil, sent = {} }
	local version = 0
	local flag = false
	local currentSession = "ok"

	local dict = { get = {}, apply = {} }
	local sum2 = 0
	local state = { get = 0, apply = 0 }
	local applied = {}
	local currentServerDispatch
	local claimIds = {}

	local mockQueueServer = ({})

	local function addSent(items)
		for _, item in items do
			table.insert(doc.sent, item)
		end
		while #doc.sent > 100 do
			table.remove(doc.sent, 1)
		end
	end

	local function isSent(id: string): boolean -- 3 equivalent calls inferred from this helper
		return table.find(doc.sent, id) ~= nil
	end

	local function isClaimed(id: string): boolean -- 6 equivalent calls inferred from this helper
		return doc.inflight ~= nil and table.find(doc.inflight.itemIds, id) ~= nil
	end

	local function findItem(id: string) -- 5 equivalent calls inferred from this helper
		for k, item in doc.items do
			if item.id == id then
				return k, item
			end
		end
		return nil, nil
	end

	local function expire()
		local i = 1
		while i <= #doc.items do
			local item = doc.items[i]
			if now() - (item.addedAt or 0) > 86_400_000 and not isClaimed(item.id) then -- inferred equivalent call
				table.remove(doc.items, i)
			else
				i += 1
			end
		end
	end

	local function resolve(): boolean -- 3 equivalent calls inferred from this helper
		local inflight = doc.inflight
		if inflight ~= nil and inflight.state == "claimed" and now() - inflight.claimedAt > 30000 then -- inferred equivalent call
			doc.inflight = nil
			return true
		end
		return false
	end

	local function accept(claimId: string)
		local inflight = doc.inflight
		if inflight == nil or inflight.claimId ~= claimId then
			return
		end
		local items = {}
		for _, item in doc.items do
			if table.find(inflight.itemIds, item.id) == nil then
				table.insert(items, item)
			end
		end
		doc.items = items
		addSent(inflight.itemIds)
		doc.accepted = { claimId = claimId, at = now() } -- inferred equivalent call
		doc.inflight = nil
	end

	local function snapshot()
		local items = {}
		for _, item in doc.items do
			if not isClaimed(item.id) and now() - (item.addedAt or 0) <= 86_400_000 then -- inferred equivalent call
				table.insert(items, clone(item))
			end
		end
		local inflight = doc.inflight
		return {
			version = version,
			items = items,
			inflight = if inflight ~= nil
				then {
					claimId = inflight.claimId,
					itemIds = clone(inflight.itemIds), -- inferred equivalent call
					state = inflight.state,
					claimedAt = inflight.claimedAt,
				}
				else nil,

			paused = doc.paused,
			pauseReason = if doc.paused then doc.pauseReason else nil,
			limits = {
				maxItems = 20,
				maxItemBytes = 40000,
				maxBatch = 1,
				itemTtlSeconds = 86400,
			},
			serverTime = now(), -- inferred equivalent call
		}
	end

	local function dispatchNext(sessionId: string): boolean
		local currentServerDispatch2 = currentServerDispatch
		if currentServerDispatch2 == nil or currentSession ~= "ok" or not currentServerDispatch2.isIdle(sessionId) then
			return false
		end
		resolve() -- inferred equivalent call
		expire()
		if doc.paused or doc.inflight ~= nil then
			return false
		end
		local item = doc.items[1]
		if item == nil then
			return false
		end
		local claimId = `srv-{#claimIds + 1}`
		table.insert(claimIds, claimId)
		doc.inflight = {
			claimId = claimId,
			itemIds = { item.id },
			state = "claimed",
			claimedAt = now(), -- inferred equivalent call
			sendNow = false,
		}
		accept(claimId)
		version += 1
		flag = true
		currentServerDispatch2.start(sessionId, clone(item), claimId) -- inferred equivalent call
		return true
	end

	local function sessionError()
		if currentSession == "notfound" then
			return { code = -32002, message = "session not found" }
		elseif currentSession == "gone" then
			return { code = -32005, message = "session is closed" }
		elseif currentSession == "disabled" then
			return {
				code = -32001,
				message = "server prompt queue is not available: disabled",
				data = { reason = "disabled" },
			}
		elseif currentSession == "cohort_unavailable" then
			return {
				code = -32001,
				message = "server prompt queue is not available: cohort_unavailable",
				data = { reason = "cohort_unavailable" },
			}
		elseif currentSession == "product" then
			return {
				code = -32001,
				message = "server prompt queue is not available: product",
				data = { reason = "product" },
			}
		elseif currentSession == "unrouted" then
			return { code = -32601, message = "Method not found" }
		end
		return nil
	end

	local function takeFailure(key: string) -- 2 equivalent calls inferred from this helper
		local list = dict[key]
		local item = list[1]
		if item == nil then
			return false, nil
		end
		item.times -= 1
		if item.times <= 0 then
			table.remove(list, 1)
		end
		return true, item.error
	end

	local function validateItem(value): string?
		local text = value.text
		local resources = value.resources
		local images = value.images
		if text ~= nil and typeof(text) ~= "string" then
			return "invalid_item"
		end
		local len = if typeof(resources) == "table" then #resources else 0
		local len2 = if typeof(images) == "table" then #images else 0
		if (text == nil or text == "") and len == 0 and len2 == 0 then
			return "invalid_item"
		end
		if text ~= nil and #text > 65536 then
			return "item_too_large"
		end
		if len > 8 or len2 > 2 then
			return "invalid_item"
		end
		if len2 > 0 then
			for _, image in images do
				if
					typeof(image) ~= "table"
					or typeof(image.uri) ~= "string"
					or string.match(image.uri, "^rbxassetid://%d+$") == nil
				then
					return "invalid_item"
				end
			end
		end
		if #HttpService:JSONEncode(value) > 40000 then
			return "item_too_large"
		end
		return nil
	end

	local function opAdd(op)
		local item = op.item
		local id = item.id
		if isClaimed(id) or isSent(id) then -- inferred equivalent call
			return "already_sent"
		elseif findItem(id) ~= nil then -- inferred equivalent call
			return "noop"
		end
		local result = validateItem(item)
		if result ~= nil then
			return result
		end
		if #doc.items >= 20 then
			return "queue_full"
		end
		table.insert(doc.items, {
			id = id,
			text = if item.text ~= nil and item.text ~= "" then item.text else nil,
			resources = if typeof(item.resources) == "table" and #item.resources > 0 then clone(item.resources) else nil, -- inferred equivalent call

			images = if typeof(item.images) == "table" and #item.images > 0 then clone(item.images) else nil, -- inferred equivalent call
			addedAt = now(), -- inferred equivalent call
		})
		return "ok"
	end

	local function opRemove(op)
		if isClaimed(op.id) then -- inferred equivalent call
			return "already_sent"
		end
		local item = findItem(op.id) -- inferred equivalent call
		if item == nil then
			return isSent(op.id) and "noop" or "not_found" -- inferred equivalent call
		end
		table.remove(doc.items, item)
		addSent({ op.id })
		return "ok"
	end

	local function opMove(op): string
		if isClaimed(op.id) then -- inferred equivalent call
			return "already_sent"
		end
		if findItem(op.id) == nil then -- inferred equivalent call
			return "not_found"
		end
		local keys = {}
		local list = {}
		for key, item in doc.items do
			if not isClaimed(item.id) then -- inferred equivalent call
				table.insert(keys, key)
				table.insert(list, item)
			end
		end
		local index = 0
		for k, item in list do
			if item.id == op.id then
				index = k
			end
		end
		local toIndex = math.clamp(op.toIndex, 1, #list)
		if index == toIndex then
			return "noop"
		end
		local v = table.remove(list, index)
		table.insert(list, toIndex, v)
		for k, key in keys do
			doc.items[key] = list[k]
		end
		return "ok"
	end

	local function opClaim(op)
		local inflight = doc.inflight
		if inflight ~= nil and inflight.claimId == op.claimId then
			return "ok", inflight
		end
		if inflight ~= nil then
			return "busy", inflight
		end
		if doc.accepted ~= nil and doc.accepted.claimId == op.claimId then
			return "already_sent", nil
		end
		local ids = op.ids
		if #ids > 1 then
			return "batch_too_large", nil
		end
		local sendNow = op.sendNow == true
		if doc.paused and not sendNow then
			return "paused", nil
		end
		for _, id in ids do
			if findItem(id) == nil and isSent(id) then -- inferred equivalent call
				return "already_sent", nil
			end
		end
		for _, id in ids do
			if findItem(id) == nil then -- inferred equivalent call
				return "not_found", nil
			end
		end
		local itemIds = {}
		for _, item in doc.items do
			if table.find(ids, item.id) ~= nil then
				table.insert(itemIds, item.id)
			end
		end
		local inflight2 = {
			claimId = op.claimId,
			itemIds = itemIds,
			state = "claimed",
			claimedAt = now(), -- inferred equivalent call
			sendNow = sendNow,
		}
		doc.inflight = inflight2
		return "ok", inflight2
	end

	local function opRelease(op): string -- 1 equivalent call inferred from this helper
		local inflight = doc.inflight
		if inflight == nil or inflight.claimId ~= op.claimId then
			return "claim_not_found"
		end
		if inflight.state == "submitting" then
			return "claim_submitting"
		end
		doc.inflight = nil
		return "ok"
	end

	local function validateOps(ops)
		if typeof(ops) ~= "table" or #ops < 1 or #ops > 20 then
			return { code = -32602, message = "ops must hold 1 to 20 ops" }
		end
		for i, op in ops do
			local op2 = if typeof(op) == "table" then op.op else nil
			if op2 == "add" then
				if typeof(op.item) ~= "table" or not isValidId(op.item.id) then -- inferred equivalent call
					return { code = -32602, message = `ops[{i - 1}]: add needs item.id` }
				end
			elseif op2 == "remove" then
				if not isValidId(op.id) then -- inferred equivalent call
					return { code = -32602, message = `ops[{i - 1}]: remove needs id` }
				end
			elseif op2 == "move" then
				if not isValidId(op.id) or typeof(op.toIndex) ~= "number" then -- inferred equivalent call
					return { code = -32602, message = `ops[{i - 1}]: move needs id and toIndex` }
				end
			elseif op2 == "pause" then
				if op.reason ~= "failed" and op.reason ~= "stopped" then
					return { code = -32602, message = `ops[{i - 1}]: pause needs a reason` }
				end
			elseif op2 ~= "resume" then
				if op2 == "claim" then
					if not isValidId(op.claimId) or typeof(op.ids) ~= "table" or #op.ids < 1 then -- inferred equivalent call
						return { code = -32602, message = `ops[{i - 1}]: claim needs claimId and ids` }
					end
				elseif op2 == "release" then
					if not isValidId(op.claimId) then -- inferred equivalent call
						return { code = -32602, message = `ops[{i - 1}]: release needs claimId` }
					end
				else
					return { code = -32602, message = `ops[{i - 1}]: unknown op` }
				end
			end
		end
		return nil
	end

	mockQueueServer.doc = doc
	function mockQueueServer.getVersion()
		return version
	end

	function mockQueueServer.get(p)
		state.get += 1
		local success, err = takeFailure("get") -- inferred equivalent call
		if success then
			return nil, err or { code = -32603, message = "internal error" }
		end
		local result = sessionError()
		if result ~= nil then
			return nil, result
		end
		local previousVersion = version
		if flag and resolve() then -- inferred equivalent call
			version += 1
		end
		if p.sinceVersion == nil and typeof(p.sessionId) == "string" then
			dispatchNext(p.sessionId)
		end
		local flag2 = version ~= previousVersion
		if p.sinceVersion ~= nil and p.sinceVersion == version and not flag2 then
			return { version = version, unchanged = true }, nil
		end
		local snapshot2 = snapshot()
		snapshot2.unchanged = false
		return snapshot2, nil
	end

	function mockQueueServer.apply(p)
		state.apply += 1
		table.insert(applied, clone(p.ops or {}))
		local success, err = takeFailure("apply") -- inferred equivalent call
		if success then
			return nil, err or { code = -32603, message = "internal error" }
		end
		local result = sessionError()
		if result ~= nil then
			return nil, result
		end
		local result2 = validateOps(p.ops)
		if result2 ~= nil then
			return nil, result2
		end
		if sum2 > 0 then
			sum2 -= 1
			return { status = "contended", version = version, results = {}, snapshot = snapshot() }, nil
		end
		local result3 = resolve() -- inferred equivalent call
		expire()
		local results = {}
		local v
		for i, op in p.ops do
			local outcome
			local v2
			if op.op == "add" then
				outcome = opAdd(op)
			elseif op.op == "remove" then
				outcome = opRemove(op)
			elseif op.op == "move" then
				outcome = opMove(op)
			elseif op.op == "pause" then
				if doc.paused then
					outcome = "noop"
				else
					doc.paused = true
					doc.pauseReason = op.reason
					outcome = "ok"
				end
			elseif op.op == "resume" then
				if doc.paused then
					doc.paused = false
					doc.pauseReason = nil
					outcome = "ok"
				else
					outcome = "noop"
				end
			elseif op.op == "claim" then
				local v3
				outcome, v3 = opClaim(op)
				if outcome == "busy" then
					v2 = v3
				elseif outcome == "ok" then
					v = v3
				end
			else
				outcome = opRelease(op) -- inferred equivalent call
			end

			if outcome == "ok" then
				result3 = true
			end
			local state2 = { op = i - 1, outcome = outcome }
			if v2 ~= nil then
				state2.inflight = {
					claimId = v2.claimId,
					itemIds = clone(v2.itemIds), -- inferred equivalent call
					state = v2.state,
					claimedAt = v2.claimedAt,
				}
			end
			table.insert(results, state2)
		end
		if result3 then
			version += 1
			flag = true
		end

		local flag2 = false
		for _, op in p.ops do
			if op.op == "add" or op.op == "resume" then
				flag2 = true
			end
		end
		if flag2 and typeof(p.sessionId) == "string" then
			dispatchNext(p.sessionId)
		end
		local claim
		if v ~= nil then
			local items = {}
			for _, item in doc.items do
				if table.find(v.itemIds, item.id) ~= nil then
					table.insert(items, clone(item))
				end
			end
			claim = { claimId = v.claimId, itemIds = clone(v.itemIds), items = items } -- inferred equivalent call
		end
		return { status = "ok", version = version, results = results, claim = claim, snapshot = snapshot() }, nil
	end

	function mockQueueServer.beginSubmitting(claimId: string)
		local inflight = doc.inflight
		if inflight ~= nil and inflight.claimId == claimId and inflight.state == "claimed" then
			inflight.state = "submitting"
			inflight.submittingAt = now() -- inferred equivalent call
			version += 1
		end
	end

	function mockQueueServer.submitClaim(claimId: string, p): string?
		local inflight = doc.inflight
		if inflight == nil then
			if doc.accepted ~= nil and doc.accepted.claimId == claimId then
				return nil
			end
			return "claim_not_found"
		end
		if inflight.claimId ~= claimId then
			return "claim_not_found"
		end
		if inflight.state == "submitting" then
			return "claim_submitting"
		end
		if p ~= nil and p.idle == false and not inflight.sendNow then
			doc.inflight = nil
			version += 1
			return "not_idle"
		end
		accept(claimId)
		version += 1
		flag = true
		return nil
	end

	function mockQueueServer.hasPending(): boolean
		return #doc.items > 0 or doc.inflight ~= nil
	end

	function mockQueueServer.setServerDispatch(serverDispatch)
		currentServerDispatch = serverDispatch
	end

	mockQueueServer.dispatchNext = dispatchNext

	function mockQueueServer.serverPause(pauseReason: string)
		if not doc.paused then
			doc.paused = true
			doc.pauseReason = pauseReason
			version += 1
			flag = true
		end
	end

	function mockQueueServer.getServerClaims()
		return claimIds
	end

	function mockQueueServer.mutate(callback)
		callback(doc)
		version += 1
		flag = true
	end

	function mockQueueServer.failNext(key: string, err, times: number?)
		table.insert(dict[key], { error = err, times = times or 1 })
	end

	function mockQueueServer.contendNext(value: number?)
		sum2 += value or 1
	end

	function mockQueueServer.setSession(session)
		currentSession = session
	end

	function mockQueueServer.reset()
		doc.items = {}
		doc.paused = false
		doc.pauseReason = nil
		doc.inflight = nil
		doc.accepted = nil
		doc.sent = {}
		version = 0
		flag = false
		claimIds = {}
	end

	function mockQueueServer.advance(seconds: number)
		sum += seconds
	end

	function mockQueueServer.requestCount(key: string)
		return state[key]
	end

	function mockQueueServer.getApplied()
		return applied
	end

	return mockQueueServer
end

return createMockQueueServer