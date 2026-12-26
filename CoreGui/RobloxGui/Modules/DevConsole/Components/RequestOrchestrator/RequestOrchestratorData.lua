local RequestOrchestratorData = {}

local function closeAttempt(p) -- 3 equivalent calls inferred from this helper
	local attempts = p.attempts
	local attempt = attempts and attempts[#attempts]
	if attempt and not attempt.finish then
		attempt.finish = tick()
	end
end

function RequestOrchestratorData.new()
	return {
		now = tick(),
		allTypes = {},
		typeSeen = {},
		batchesByType = {},

		queues = {},

		observedMaxByType = {},
		lastBatchSizeByType = {},

		cacheByType = {},
	}
end

function RequestOrchestratorData.observeType(p, allType)
	if p.typeSeen[allType] then
		return nil
	end
	p.typeSeen[allType] = true
	table.insert(p.allTypes, allType)
	return #p.allTypes
end

function RequestOrchestratorData.observeTypes(p, list)
	local result = {}
	for _, allType in ipairs(list) do
		local result2 = RequestOrchestratorData.observeType(p, allType)
		if result2 then
			table.insert(result, result2)
		end
	end
	return result
end

function RequestOrchestratorData.batchesFor(p, key)
	if not p.batchesByType[key] then
		p.batchesByType[key] = {}
	end
	return p.batchesByType[key]
end

function RequestOrchestratorData.registerBatch(p, p2, p3)
	local batchesFor = RequestOrchestratorData.batchesFor(p, p2)
	batchesFor[tostring(p3.batchId)] = {
		state = "pending",
		sentTime = nil,
		settleTime = nil,
		operationCount = 0,
		attempts = {},
	}
end

function RequestOrchestratorData.openSendAttempt(p, p2, p3)
	local batchesFor = RequestOrchestratorData.batchesFor(p, p2)
	local batchId = tostring(p3.batchId)
	local v = batchesFor[batchId]
	if not v then
		v = { attempts = {} }
		batchesFor[batchId] = v
	end
	v.state = "inflight"
	local now = tick()
	v.attempts = v.attempts or {}
	table.insert(v.attempts, { start = now, finish = nil })
	v.sentTime = v.sentTime or now
	v.operationCount = p3.operationCount or 0
end

function RequestOrchestratorData.settleBatch(p, key, data)
	local batch = p.batchesByType[key]
	if not batch then
		return
	end
	local entry = batch[tostring(data.batchId)]
	if not entry then
		return
	end
	closeAttempt(entry) -- inferred equivalent call
	entry.settleTime = tick()
	entry.state = data.success and "success" or "failure"
	entry.httpStatus = data.httpStatus
end

function RequestOrchestratorData.reclassifyOnRetry(p, key, p2)
	local batch = p.batchesByType[key]
	if not batch then
		return
	end
	local entry = batch[tostring(p2.batchId)]
	if not entry then
		return
	end
	closeAttempt(entry) -- inferred equivalent call

	if entry.state == "pending" and not entry.sentTime then
		local entry2 = batch[tostring(p2.batchId - 1)]
		if entry2 and entry2.state == "failure" then
			entry2.state = "retrying"
		end
	end
	entry.state = "retrying"
	entry.attemptNumber = p2.attemptNumber
end

function RequestOrchestratorData.markExhausted(p, key, p2)
	local batch = p.batchesByType[key]
	if not batch then
		return
	end
	local entry = batch[tostring(p2.batchId)]
	if entry then
		closeAttempt(entry) -- inferred equivalent call
		entry.state = "exhausted"
		entry.settleTime = tick()
	end
end

function RequestOrchestratorData.trackQueueOnCreated(p, key, p2)
	if p2.maxBatchSize then
		p.observedMaxByType[key] = p2.maxBatchSize
	end
	local queue = p.queues[key]
	if queue then
		queue.batchId = p2.batchId
	else
		p.queues[key] = {
			batchId = p2.batchId,
			ops = {},
			createdTime = tick(),
			retryOps = {},
		}
	end
end

function RequestOrchestratorData.drainQueueOnSent(p, key, p2)
	local queue = p.queues[key]
	local operationCount = p2.operationCount or queue and #queue.retryOps + #queue.ops or 0
	p.lastBatchSizeByType[key] = operationCount
	if queue then
		for _ = 1, operationCount do
			if #queue.retryOps > 0 then
				table.remove(queue.retryOps, 1)
			elseif #queue.ops > 0 then
				table.remove(queue.ops, 1)
			else
				break
			end
		end

		if #queue.ops == 0 and #queue.retryOps == 0 then
			p.queues[key] = nil
		end
	end
end

function RequestOrchestratorData.requeueRetryOps(p, key, p2)
	local queue = p.queues[key]
	if not queue then
		queue = {
			batchId = p2.batchId,
			ops = {},
			createdTime = tick(),
			retryOps = {},
		}
		p.queues[key] = queue
	end
	local operationCount = p.lastBatchSizeByType[key] or p2.operationCount or 0
	queue.retryOps = {}
	for i = 1, operationCount do
		table.insert(queue.retryOps, "retry-" .. i)
	end
end

function RequestOrchestratorData.clearQueueOnExhausted(p, key)
	local queue = p.queues[key]
	if queue then
		queue.retryOps = {}
		if #queue.ops == 0 then
			p.queues[key] = nil
		end
	end
end

function RequestOrchestratorData.enqueueOperation(p, key, err)
	local queue = p.queues[key]
	if not queue then
		queue = { batchId = err.batchId, ops = {}, createdTime = tick(), retryOps = {} }
		p.queues[key] = queue
	end
	table.insert(queue.ops, err.message or "?")
end

function RequestOrchestratorData.recordCacheItemAdded(p, key, err)
	local v = p.cacheByType[key]
	if not v then
		v = { items = {} }
		p.cacheByType[key] = v
	end
	local message = err.message or ""
	for _, item in ipairs(v.items) do
		if item.key == message then
			return
		end
	end
	table.insert(v.items, { key = message, lastHitTime = nil })
	if #v.items > 48 then
		table.remove(v.items, 1)
	end
end

function RequestOrchestratorData.recordCacheHit(p, key, err)
	local v = p.cacheByType[key]
	if not v then
		v = { items = {} }
		p.cacheByType[key] = v
	end
	local message = err.message or ""
	for i = #v.items, 1, -1 do
		if v.items[i].key == message then
			v.items[i].lastHitTime = tick()
			return
		end
	end
	table.insert(v.items, { key = message, lastHitTime = tick() })
	if #v.items > 48 then
		table.remove(v.items, 1)
	end
end

function RequestOrchestratorData.advanceTime(self)
	self.now = tick()
	local v = self.now - 30
	for _, batch in pairs(self.batchesByType) do
		for k, v2 in pairs(batch) do
			if v2.settleTime and v > v2.settleTime then
				batch[k] = nil
			end
		end
	end
end

return RequestOrchestratorData