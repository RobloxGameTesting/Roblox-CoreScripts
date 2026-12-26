local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Signals = require(parent.Signals)

local types = require(script.Parent.Parent.types)
local serverQueueStoreTypes = require(script.Parent.serverQueueStoreTypes)

local v = { maxItems = 20, maxItemBytes = 40000, maxBatch = 1, itemTtlSeconds = 86400 }
local list = { 1, 2, 4, 8, 16, 30 }

local outcomeSet = {
	queue_full = true,
	item_too_large = true,
	doc_too_large = true,
	invalid_item = true,
}

local function cloneBlocks(resources) -- 3 equivalent calls inferred from this helper
	return if resources ~= nil then table.clone(resources) else {}
end

local function toViewItem(data)
	return {
		id = data.id,
		text = data.text or "",
		resources = cloneBlocks(data.resources), -- inferred equivalent call
		images = if data.images ~= nil then table.clone(data.images) else {},
		isPending = false,
	}
end

local function defaultEncode(value): string
	return game:GetService("HttpService"):JSONEncode(value)
end

local function callProtected(callback, ...)
	local results = table.pack(pcall(callback, ...))
	return results[1], results[2]
end

local function createServerQueueStore(data)
	local transport = data.transport
	local persistence = data.persistence
	local now = data.now or function()
		return DateTime.now().UnixTimestampMillis
	end
	local delay = data.delay or function(duration: number, callback)
		local thread = task.delay(duration, callback)
		return function()
			pcall(task.cancel, thread)
		end
	end
	local newId = data.newId or function(): string
		return game:GetService("HttpService"):GenerateGUID(false)
	end
	local encode = data.encode or defaultEncode
	local log = data.log or function(_: string) end

	local flag = false

	local lastValue
	local fn
	local status = "active"
	local version = 0
	local hasSynced = false
	local list2 = {}
	local inflight
	local paused = false
	local pauseReason
	local limits = v
	local list3 = {}

	local set = {}
	local isSending = false
	local list4 = {}
	local clientCopies = {}
	local idSet = {}
	local v2 = 0
	local count = 0
	local random = data.random or math.random
	local dict = {}
	local count2 = 0

	local count3 = 0
	local fn2

	local v3 = 20

	local flag2 = false
	local flag3 = false
	local currentReason = "refresh"
	local v4 = { visible = false, turnRunning = false }
	local fn3
	local count4 = 0
	local lastValue2 = false

	local signal, callback = Signals.createSignal(nil)

	local fn4

	local function emit(p)
		for _, callback in dict do
			local success = pcall(callback, p)
			if not success then
				log(`[ServerQueue] listener_error kind={p.kind}`)
			end
		end
	end

	local function persist() -- 7 equivalent calls inferred from this helper
		if persistence ~= nil and not pcall(persistence.save, list3) then
			log("[ServerQueue] outbox_save_failed")
		end
	end

	local function findOutboxIndex(key: string) -- 1 equivalent call inferred from this helper
		for k, item in list3 do
			if item.key == key then
				return k
			end
		end
		return nil
	end

	local function removeOutboxEntry(key: string) -- 4 equivalent calls inferred from this helper
		local outboxIndex = findOutboxIndex(key) -- inferred equivalent call
		if outboxIndex ~= nil then
			table.remove(list3, outboxIndex)
		end
	end

	local function projectItems()
		local clone = table.clone(list2)
		local count = 0
		local function indexOf(id: string) -- 3 equivalent calls inferred from this helper
			for k, v in clone do
				if v.id == id then
					return k
				end
			end
			return nil
		end
		for _, item in list3 do
			local op = item.op
			if op.op == "add" then
				count += 1
				if item.optimistic and indexOf(op.item.id) == nil then -- inferred equivalent call
					table.insert(clone, {
						id = op.item.id,
						text = op.item.text or "",
						resources = cloneBlocks(op.item.resources), -- inferred equivalent call
						images = if op.item.images ~= nil then table.clone(op.item.images) else {},
						isPending = true,
					})
				end
			elseif item.optimistic and op.op == "remove" then
				local index = indexOf(op.id) -- inferred equivalent call
				if index ~= nil then
					table.remove(clone, index)
				end
			elseif item.optimistic and op.op == "move" then
				local index = indexOf(op.id) -- inferred equivalent call
				if index ~= nil then
					local v = table.remove(clone, index)
					local toIndex = math.clamp(op.toIndex, 1, #clone + 1)
					table.insert(clone, toIndex, v)
				end
			end
		end
		return clone, count
	end

	local function fn5()
		local items, pendingAddCount = projectItems()
		return {
			version = version,
			hasSynced = hasSynced,
			items = items,
			inflight = inflight,
			paused = paused,
			pauseReason = pauseReason,
			limits = limits,
			outboxCount = #list3,
			pendingAddCount = pendingAddCount,
			isSending = isSending,
			status = status,
		}
	end

	local fn6

	local function notify() -- 14 equivalent calls inferred from this helper
		local success = pcall(callback, fn5())
		if not success then
			log("[ServerQueue] state_listener_threw")
		end
		fn6()
	end

	local function applySnapshotData(data): boolean
		local viewItems = {}
		if typeof(data.items) == "table" then
			for _, item in data.items do
				table.insert(viewItems, toViewItem(item))
			end
		end
		list2 = viewItems
		inflight = data.inflight
		paused = data.paused == true
		pauseReason = if data.paused == true then data.pauseReason else nil
		if data.limits ~= nil then
			limits = data.limits
		end
		version = data.version
		hasSynced = true
		if typeof(data.serverTime) == "number" then
			v2 = data.serverTime - now()
		end
		return true
	end

	local function applySnapshot(data) -- 5 equivalent calls inferred from this helper
		if data == nil or typeof(data.version) ~= "number" then
			return false
		end
		if hasSynced and data.version <= version then
			return false
		end
		return applySnapshotData(data)
	end

	local function snapshotFromGet(data)
		return {
			version = data.version,
			items = data.items or {},
			inflight = data.inflight,
			paused = data.paused == true,
			pauseReason = data.pauseReason,
			limits = data.limits,
			serverTime = data.serverTime,
		}
	end

	local function itemOfAdd(op)
		if op.op ~= "add" then
			return nil
		end
		return {
			id = op.item.id,
			text = op.item.text or "",
			resources = cloneBlocks(op.item.resources), -- inferred equivalent call
			images = if op.item.images ~= nil then table.clone(op.item.images) else {},
			isPending = true,
		}
	end

	local function setStatus(kind, reason: string) -- 2 equivalent calls inferred from this helper
		if status == kind then
			return
		end
		status = kind
		if kind == "disabled" then
			for i = #list3, 1, -1 do
				local item = list3[i]
				local op = item.op
				if op.op == "add" then
					local clientCopy = clientCopies[op.item.id]
					clientCopies[op.item.id] = nil
					removeOutboxEntry(item.key) -- inferred equivalent call
					emit({
						kind = "rejected",
						itemId = op.item.id,
						outcome = "queue_off",
						item = itemOfAdd(op),
						clientCopy = clientCopy,
					})
				end
			end
			persist() -- inferred equivalent call
		end

		log(`[ServerQueue] status={kind} reason={reason}`)
		emit({ kind = kind == "disabled" and "disabled" or "unavailable", reason = reason })
	end

	local function isDisabledResponse(p): boolean -- 4 equivalent calls inferred from this helper
		return p.errorCode == -32601
			or p.errorCode == -32001 and (p.errorReason == "product" or p.errorReason == "disabled")
	end

	local function clearRetry() -- 4 equivalent calls inferred from this helper
		if fn2 ~= nil then
			fn2()
			fn2 = nil
		end
	end

	local function scheduleRetry()
		clearRetry() -- inferred equivalent call
		count3 += 1
		local item = list[math.min(count3, #list)]
		log(`[ServerQueue] retry_in={item} failures={count3}`)
		fn2 = delay(item, function()
			fn2 = nil
			fn4()
		end)
	end

	local function refresh(reason: string) -- 3 equivalent calls inferred from this helper
		if flag or status ~= "active" then
			return
		end
		if flag2 then
			flag3 = true
			currentReason = reason
			return
		end
		flag2 = true
		local version2 = if hasSynced then version else nil
		transport.get(version2, function(data)
			flag2 = false
			if flag then
				return
			end
			local changed = false
			if data.ok and data.result ~= nil then
				count = 0
				local result = data.result
				local flag4 = result.unchanged ~= true and version2 ~= nil and result.version < version2
				if not flag4 then
					lastValue = nil
				end
				if result.unchanged == true then
					hasSynced = true
				elseif flag4 then
					local result2 = now()
					if lastValue == nil then
						lastValue = result2
					end
					if (result2 - lastValue) / 1000 >= 6 then
						lastValue = nil
						changed = applySnapshotData(snapshotFromGet(result))
						log(`[ServerQueue] reset version={result.version} was={version2}`)
					else
						log(`[ServerQueue] older_read version={result.version} have={version2}`)
						if fn == nil then
							fn = delay(1.5, function()
								fn = nil
								if not flag then
									refresh("older_read")
								end
							end)
						end
					end
				else
					changed = applySnapshot(snapshotFromGet(result)) -- inferred equivalent call
				end
				if changed then
					count4 = 0
				else
					count4 += 1
				end
				notify() -- inferred equivalent call
				emit({ kind = "synced", reason = reason, changed = changed })
			elseif isDisabledResponse(data) then -- inferred equivalent call
				lastValue = nil
				setStatus("disabled", `get_{data.errorCode}`)
				notify() -- inferred equivalent call
			elseif data.errorCode == -32002 or data.errorCode == -32005 then
				lastValue = nil
				setStatus("unavailable", `get_{data.errorCode}`) -- inferred equivalent call
				notify() -- inferred equivalent call
			else
				lastValue = nil
				count += 1
				log(
					`[ServerQueue] get_failed reason={reason} code={data.errorCode or "none"} failures={count}`
				)
			end
			if flag3 then
				flag3 = false
				refresh(currentReason)
			end
		end)
	end

	local function hasQueueWork() -- 1 equivalent call inferred from this helper
		return #list2 > 0 or #list3 > 0 or inflight ~= nil or isSending
	end

	fn6 = function()
		if flag or status ~= "active" or not v4.visible then
			if fn3 ~= nil then
				fn3()
				fn3 = nil
			end
			count4 = 0
			return
		end
		local flag4 = not hasQueueWork() and not v4.turnRunning -- inferred equivalent call
		if fn3 ~= nil then
			if flag4 == lastValue2 then
				return
			end
			fn3()
			fn3 = nil
		end
		lastValue2 = flag4
		local maxValue = 5
		if flag4 then
			maxValue = 60
		elseif count4 >= 3 then
			maxValue = 10
		end
		if count > 0 then
			local clamped = math.min(30, 2 ^ count * 5)
			maxValue = math.max(maxValue, clamped + clamped * 0.2 * random())
		end
		fn3 = delay(maxValue, function()
			fn3 = nil
			refresh("poll") -- inferred equivalent call

			fn6()
		end)
	end

	local function dropEntry(item, outcome: string)
		removeOutboxEntry(item.key) -- inferred equivalent call
		local op = item.op
		if op.op == "add" then
			clientCopies[op.item.id] = nil
		end
		log(`[ServerQueue] outbox_dropped op={op.op} outcome={outcome}`)
		emit({ kind = "outbox_dropped", outcome = outcome })
	end

	local function settleEntry(item, outcome: string)
		removeOutboxEntry(item.key) -- inferred equivalent call
		local op = item.op
		if op.op == "add" then
			local clientCopy = clientCopies[op.item.id]
			if outcomeSet[outcome] == true then
				clientCopies[op.item.id] = nil
				log(`[ServerQueue] add_rejected outcome={outcome}`)
				emit({
					kind = "rejected",
					itemId = op.item.id,
					outcome = outcome,
					item = itemOfAdd(op),
					clientCopy = clientCopy,
				})
			else
				clientCopies[op.item.id] = nil
				emit({ kind = "acked", itemId = op.item.id, outcome = outcome })
			end
		end
	end

	local function sendOutboxBatch()
		local list = {}
		local list5 = {}
		for _, item in list3 do
			if #list >= math.min(v3, 20) then
				break
			end
			table.insert(list, item)
			table.insert(list5, item.op)
		end
		isSending = true
		for _, item in list do
			set[item.key] = true
			item.attempted = true
		end

		persist() -- inferred equivalent call
		notify() -- inferred equivalent call

		local function handleResponse(data)
			isSending = false
			set = {}
			if flag then
				return
			end
			if data.ok and data.result ~= nil then
				local result = data.result
				if result.status == "contended" then
					applySnapshot(result.snapshot) -- inferred equivalent call
					emit({ kind = "contended" })
					scheduleRetry()
					notify() -- inferred equivalent call
					return
				end
				count3 = 0
				clearRetry() -- inferred equivalent call
				applySnapshot(result.snapshot) -- inferred equivalent call
				local outcomes = {}
				if typeof(result.results) == "table" then
					for _, result2 in result.results do
						outcomes[result2.op + 1] = result2.outcome
					end
				end
				for k, item in list do
					settleEntry(item, outcomes[k] or "ok")
				end

				persist() -- inferred equivalent call
				notify() -- inferred equivalent call

				for _, outcome in outcomes do
					if outcome == "not_found" then
						refresh("op_not_found") -- inferred equivalent call
						break
					end
				end
				fn4()
				return
			end
			local errorCode = data.errorCode
			if isDisabledResponse(data) then -- inferred equivalent call
				setStatus("disabled", `apply_{errorCode}`)
				notify() -- inferred equivalent call
				return
			end
			if errorCode == -32002 or errorCode == -32005 then
				setStatus("unavailable", `apply_{errorCode}`) -- inferred equivalent call
				notify() -- inferred equivalent call
				return
			end
			if errorCode == -32007 or errorCode == -32602 then
				if #list > 1 then
					v3 = if errorCode == -32007 then math.max(1, math.floor(#list / 2)) else 1
					log(`[ServerQueue] batch_split limit={v3}`)
				else
					local item = list[1]
					local outcome = errorCode == -32007 and "item_too_large" or "invalid_item"
					if item.op.op == "add" then
						settleEntry(item, outcome)
					else
						dropEntry(item, outcome)
					end
					persist() -- inferred equivalent call
				end
				notify() -- inferred equivalent call

				fn4()
				return
			end
			log(`[ServerQueue] apply_failed code={errorCode or "none"} ops={#list}`)
			scheduleRetry()
			notify() -- inferred equivalent call
		end
		transport.apply(list5, function(p)
			local success, message = callProtected(handleResponse, p)
			if success then
				return
			end

			log(`[ServerQueue] answer_handler_threw ops={#list5}`)
			isSending = false
			set = {}
			if not flag then
				scheduleRetry()
				fn4()
			end
			error(message, 0)
		end)
	end

	local function runJob() -- 1 equivalent call inferred from this helper
		local fn = table.remove(list4, 1)
		isSending = true
		notify() -- inferred equivalent call
		fn(function()
			isSending = false
			notify() -- inferred equivalent call
			fn4()
		end)
	end

	fn4 = function()
		if flag or status ~= "active" or isSending then
			return
		end
		if #list4 > 0 then
			runJob() -- inferred equivalent call
		elseif #list3 > 0 and fn2 == nil then
			sendOutboxBatch()
		end
	end

	local function runDirect(p, fn) -- 5 equivalent calls inferred from this helper
		table.insert(list4, function(callback)
			transport.apply(p, function(data)
				if flag then
					callback()
					return
				end
				if data.ok and data.result ~= nil and data.result.status ~= "contended" then
					applySnapshot(data.result.snapshot) -- inferred equivalent call
				elseif isDisabledResponse(data) then -- inferred equivalent call
					setStatus("disabled", `apply_{data.errorCode}`)
				end

				local success, message = callProtected(fn, data)
				callback()
				if not success then
					log("[ServerQueue] direct_callback_threw")
					error(message, 0)
				end
			end)
		end)
		fn4()
	end

	local function firstOutcome(result) -- 5 equivalent calls inferred from this helper
		if not result.ok or result.result == nil then
			if isDisabledResponse(result) then -- inferred equivalent call
				return "disabled"
			end
			return "transport_error"
		end
		if result.result.status == "contended" then
			return "contended"
		end
		local result2 = result.result.results[1]
		return if result2 ~= nil then result2.outcome else "ok"
	end

	local function pushOutbox(op, optimistic: boolean)
		table.insert(list3, { key = newId(), op = op, optimistic = optimistic, addedAtMs = now() })
		persist() -- inferred equivalent call
		notify() -- inferred equivalent call
		fn4()
	end

	local function findViewItem(id: string) -- 4 equivalent calls inferred from this helper
		for _, v in (projectItems()) do
			if v.id == id then
				return v
			end
		end
		return nil
	end

	local function enqueue(data)
		if status == "disabled" then
			return false, "disabled"
		end
		local id = data.id or newId()
		if findViewItem(id) ~= nil then -- inferred equivalent call
			return true, id
		end
		local flag = string.match(data.text, "^%s*$") == nil
		local hasImages = data.images ~= nil and #data.images > 0
		local hasResources = data.resources ~= nil and #data.resources > 0
		if not flag and not hasImages and not hasResources then
			return false, "empty"
		end
		local result = fn5()
		if #result.items >= limits.maxItems then
			return false, "queue_full"
		end
		local item = {
			id = id,
			text = if data.text ~= "" then data.text else nil,
			resources = if data.resources ~= nil and #data.resources > 0 then data.resources else nil,
			images = if data.images ~= nil and #data.images > 0 then data.images else nil,
		}
		local op = { op = "add", item = item }
		local success, result2 = pcall(encode, item)
		if success and #result2 > limits.maxItemBytes then
			return false, "item_too_large"
		end
		if data.clientCopy ~= nil then
			clientCopies[id] = data.clientCopy
		end
		idSet[id] = true
		pushOutbox(op, true)
		return true, id
	end

	local function isUnsentAdd(id: string)
		for _, item in list3 do
			local op = item.op

			if op.op == "add" and op.item.id == id and set[item.key] ~= true and item.attempted ~= true then
				return item
			end
		end
		return nil
	end

	local function remove(id: string)
		if status == "disabled" then
			return
		end
		local unsentAdd = isUnsentAdd(id)
		if unsentAdd ~= nil then
			removeOutboxEntry(unsentAdd.key) -- inferred equivalent call
			clientCopies[id] = nil
			local i = 1
			while i <= #list3 do
				local op = list3[i].op
				if op.op == "move" and op.id == id then
					table.remove(list3, i)
				else
					i += 1
				end
			end

			persist() -- inferred equivalent call
			notify() -- inferred equivalent call
		else
			if findViewItem(id) == nil then -- inferred equivalent call
				return
			end
			pushOutbox({ op = "remove", id = id }, true)
		end
	end

	local function move(id: string, delta: number)
		if status == "disabled" or findViewItem(id) == nil then -- inferred equivalent call
			return
		end
		pushOutbox({ op = "move", id = id, toIndex = math.max(1, math.floor(delta)) }, true)
	end

	local function pause(reason: string, callback)
		if status ~= "active" then
			if callback ~= nil then
				callback("disabled")
			end
			return
		end
		runDirect({ { op = "pause", reason = reason } }, function(p) -- inferred equivalent call
			if callback ~= nil then
				callback(firstOutcome(p)) -- inferred equivalent call
			end
		end)
	end

	local function resume(callback)
		if status ~= "active" then
			if callback ~= nil then
				callback("disabled")
			end
			return
		end
		runDirect({ { op = "resume" } }, function(p) -- inferred equivalent call
			if callback ~= nil then
				callback(firstOutcome(p)) -- inferred equivalent call
			end
		end)
	end

	local function resumeInOrder()
		if status == "disabled" then
			return
		end
		pushOutbox({ op = "resume" }, false)
	end

	local function takeForEdit(id: string, callback)
		local viewItem = findViewItem(id) -- inferred equivalent call
		if viewItem == nil then
			callback(nil, "not_found")
			return
		end
		local unsentAdd = isUnsentAdd(id)
		if unsentAdd ~= nil then
			remove(id)
			callback(viewItem, "ok")
			return
		end
		if viewItem.isPending then
			callback(nil, "busy")
			return
		end
		if status ~= "active" then
			callback(nil, "disabled")
			return
		end
		local count = 0
		local function attempt()
			count += 1
			runDirect({ { op = "remove", id = id } }, function(p) -- inferred equivalent call
				local firstOutcome2 = firstOutcome(p) -- inferred equivalent call
				if firstOutcome2 == "transport_error" and count < 3 and status == "active" then
					delay(1, attempt)
					return
				end

				if firstOutcome2 == "ok" or (firstOutcome2 == "not_found" or firstOutcome2 == "noop") and count > 1 then
					callback(viewItem, "ok")
				else
					callback(nil, firstOutcome2)
				end
			end)
		end
		attempt()
	end

	local function claim(ids, flag: boolean, callback)
		local claimId = newId()
		if status ~= "active" then
			callback({ ok = false, outcome = "disabled", claimId = claimId })
			return
		end
		local count = 0
		local function attempt()
			count += 1

			runDirect( -- inferred equivalent call
				{ { op = "claim", claimId = claimId, ids = ids, sendNow = if flag then true else nil } },
				function(p)
					local outcome = firstOutcome(p) -- inferred equivalent call
					if outcome == "transport_error" and count < 3 and status == "active" then
						delay(1, attempt)
						return
					end
					if outcome == "transport_error" or outcome == "contended" then
						if status == "active" then
							table.insert(list4, function(callback)
								transport.apply({ { op = "release", claimId = claimId } }, function(result)
									if result.ok and result.result ~= nil and result.result.status == "ok" then
										applySnapshot(result.result.snapshot) -- inferred equivalent call
									end
									callback()
								end)
							end)
							fn4()
						end
						callback({ ok = false, outcome = outcome, claimId = claimId })
						return
					end
					local result = if p.result ~= nil then p.result else nil
					if outcome == "ok" and result ~= nil and result.claim ~= nil then
						callback({ ok = true, claim = result.claim, claimId = claimId })
						return
					end
					local result2 = if result ~= nil then result.results[1] else nil
					callback({
						ok = false,
						outcome = outcome,
						inflight = if result2 ~= nil then result2.inflight else nil,
						claimId = claimId,
					})
				end
			)
		end
		attempt()
	end

	local function release(claimId: string, callback)
		if status ~= "active" then
			if callback ~= nil then
				callback("disabled")
			end
			return
		end
		runDirect({ { op = "release", claimId = claimId } }, function(p) -- inferred equivalent call
			if callback ~= nil then
				callback(firstOutcome(p)) -- inferred equivalent call
			end
		end)
	end

	local function retryNow(reason: string)
		if flag or status == "disabled" then
			return
		end
		if status == "unavailable" then
			status = "active"
		end
		count3 = 0
		clearRetry() -- inferred equivalent call
		refresh(reason) -- inferred equivalent call
		fn4()
	end

	if persistence ~= nil then
		local success, result = pcall(persistence.load)
		if success and typeof(result) == "table" then
			local v5 = v.itemTtlSeconds * 1000
			local result2 = now()
			for _, v6 in result do
				if v5 >= result2 - v6.addedAtMs then
					table.insert(list3, v6)
				end
			end
			if #list3 ~= #result then
				persist() -- inferred equivalent call
			end
		end
	end
	callback(fn5())

	return {
		getState = signal,
		subscribeEvents = function(callback)
			count2 += 1
			local key = count2
			dict[key] = callback
			return function()
				dict[key] = nil
			end
		end,
		enqueue = enqueue,
		remove = remove,
		move = move,
		pause = pause,
		resume = resume,
		resumeInOrder = resumeInOrder,
		takeForEdit = takeForEdit,
		claim = claim,
		release = release,
		refresh = refresh,
		retryNow = retryNow,
		setPollContext = function(pollContext)
			v4 = pollContext
			fn6()

			fn4()
		end,
		getServerNow = function()
			return now() + v2
		end,
		wasEnqueuedHere = function(key: string): boolean
			return idSet[key] == true
		end,
		getClientCopy = function(key: string)
			return clientCopies[key]
		end,
		destroy = function()
			flag = true
			clearRetry() -- inferred equivalent call
			if fn ~= nil then
				fn()
				fn = nil
			end
			if fn3 ~= nil then
				fn3()
				fn3 = nil
			end
			dict = {}
		end,
	}
end

return createServerQueueStore