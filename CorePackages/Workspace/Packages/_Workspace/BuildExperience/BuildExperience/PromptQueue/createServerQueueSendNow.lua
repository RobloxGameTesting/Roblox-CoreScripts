local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)

local PromptQueueSenderTypes = require(script.Parent.PromptQueueSenderTypes)
local serverQueueItems = require(script.Parent.serverQueueItems)

local byReason = {
	not_idle = 2,
	turn_starting = 1.5,
	state_unknown = 3,
	busy = 3,
	claim_submitting = 3,
	cohort_unavailable = 3,
}

local reasonSet = { disabled = true, product = true }

local outcomeSet = {
	busy = true,
	paused = true,
	already_sent = true,
	not_found = true,
	claim_not_found = true,
}

local outcomeSet2 = { busy = true }

local function defaultDelay(duration: number, callback)
	local thread = task.delay(duration, callback)
	return function()
		pcall(task.cancel, thread)
	end
end

local function createServerQueueSendNow(data)
	local store = data.store
	local log = data.log or function(_: string) end
	local delay = data.delay or defaultDelay
	local function emit(p: string, p2) -- 4 equivalent calls inferred from this helper
		if data.emit ~= nil then
			data.emit(p, p2)
		end
	end

	local flag = false

	local isInFlight = false
	local flag2 = false
	local fn
	local claimIdSet = {}
	local fn2

	local function settle() -- 18 equivalent calls inferred from this helper
		isInFlight = false
		flag2 = false
	end

	local function retryLater(p: string, attempts: number, seconds: number)
		if flag then
			settle() -- inferred equivalent call
			return
		end
		if attempts >= 5 then
			log(`[ServerQueue] send_now_gave_up attempts={attempts}`)
			emit("QUEUE_SEND_NOW_GAVE_UP", { attempts = tostring(attempts) }) -- inferred equivalent call
			store.refresh("send_now_gave_up")
			settle() -- inferred equivalent call
		else
			fn = delay(seconds, function()
				fn = nil
				if flag then
					settle() -- inferred equivalent call
				else
					fn2(p, attempts + 1)
				end
			end)
		end
	end

	local function sendClaim(data2, p: string, attempts: number)
		local claim = data2.claim
		local claimId = claim.claimId
		if claimIdSet[claimId] then
			log(`[ServerQueue] claim_already_sent claim={claimId}`)
			settle() -- inferred equivalent call
			return
		end

		if #claim.items ~= 1 then
			log(`[ServerQueue] claim_released claim={claimId} reason=unexpected_items count={#claim.items}`)
			store.release(claimId)
			settle() -- inferred equivalent call
			return
		end
		local queueItem = serverQueueItems.toQueueItem(claim.items[1], claim.items[1].addedAt)
		local done = false
		local done2 = false
		local v = {
			text = queueItem.text,
			images = if queueItem.images ~= nil and #queueItem.images > 0 then queueItem.images else nil,
			resourceAttachments = if queueItem.resourceAttachments ~= nil and #queueItem.resourceAttachments > 0
				then queueItem.resourceAttachments
				else nil,

			queueClaim = { claimId = claimId },
			onReceived = function(value: number?)
				if done or flag then
					return
				end
				done = true
				log(`[ServerQueue] sent claim={claimId} turn={value or "unknown"}`)

				local state = {
					mode = "send_now",
					queuedHere = tostring(store.wasEnqueuedHere(queueItem.id)),
				}
				if queueItem.createdAtMs > 0 then
					state.dwellMs = tostring(math.max(0, store.getServerNow() - queueItem.createdAtMs))
				end
				emit("QUEUE_SENT", state) -- inferred equivalent call
				if flag2 then
					store.resume()
				end

				store.refresh("own_send")
				settle() -- inferred equivalent call
			end,
			onFinished = function(p2, text: string?)
				if done2 then
					return
				end
				done2 = true
				if flag then
					settle() -- inferred equivalent call
				else
					if text == nil and p2 == nil and not done then
						text = "not_started"
					end
					log(`[ServerQueue] finished claim={claimId} reason={text or "none"}`)
					if text == nil then
						store.refresh("own_turn_end")
						settle() -- inferred equivalent call
					elseif string.sub(text, 1, 9) == "conflict_" then
						local reason = string.sub(text, 10)
						emit("QUEUE_CLAIM_CONFLICT", { reason = reason }) -- inferred equivalent call
						store.refresh("conflict")
						if reasonSet[reason] == true then
							if data.onQueueOff ~= nil then
								data.onQueueOff(reason)
							end
							settle() -- inferred equivalent call
						elseif reason == "claim_not_found" or reason == "queue_nonempty" then
							settle() -- inferred equivalent call
						else
							retryLater(p, attempts, byReason[reason] or 3)
						end
					elseif string.sub(text, 1, 4) == "rpc_" then
						store.refresh("rejected")
						settle() -- inferred equivalent call
					elseif text == "ambiguous" then
						store.refresh("ambiguous")
						settle() -- inferred equivalent call
					elseif text == "denied" then
						store.release(claimId)
						store.refresh("denied")
						settle() -- inferred equivalent call
					else
						store.release(claimId)
						store.refresh("not_started")
						settle() -- inferred equivalent call
					end
				end
			end,
		}
		local sender = data.getSender()
		if sender == nil then
			log(`[ServerQueue] claim_released claim={claimId} reason=unmounted`)
			store.release(claimId)
			settle() -- inferred equivalent call
			return
		end
		claimIdSet[claimId] = true
		local success, result, v2 = pcall(sender.send, v)
		if not success or not result then
			local v3 = if success then v2 or "refused" else "send_error"
			log(`[ServerQueue] send_refused claim={claimId} reason={v3}`)

			claimIdSet[claimId] = nil
			store.release(claimId)
			retryLater(p, attempts, 1)
		end
	end

	local function handleClaim(data, p: string, attempts: number)
		if flag then
			if data.ok then
				store.release(data.claimId)
			end
			settle() -- inferred equivalent call
			return
		end
		if data.ok then
			sendClaim(data, p, attempts)
		else
			local outcome = data.outcome or "unknown"
			log(`[ServerQueue] claim_refused outcome={outcome}`)
			if outcomeSet[outcome] then
				emit("QUEUE_CLAIM_CONFLICT", { reason = outcome }) -- inferred equivalent call
				store.refresh("claim_" .. outcome)
			end
			if outcomeSet2[outcome] then
				retryLater(p, attempts, 3)
			else
				settle() -- inferred equivalent call
			end
		end
	end

	fn2 = function(p: string, attempts: number)
		local state = store.getState(false)
		if state.status ~= "active" then
			settle() -- inferred equivalent call
		else
			store.claim({ p }, true, function(data)
				handleClaim(data, p, attempts)
			end)
		end
	end

	local function send(id: string, flag3: boolean?): boolean
		if flag or isInFlight then
			return false
		end
		local state = store.getState(false)
		if state.status ~= "active" then
			return false
		end
		local flag4 = false
		for _, item in state.items do
			if item.id == id and not item.isPending then
				flag4 = true
			end
		end
		if not flag4 then
			return false
		end
		isInFlight = true
		flag2 = flag3 == true
		fn2(id, 1)
		return true
	end

	return {
		send = send,
		isInFlight = function()
			return isInFlight
		end,
		destroy = function()
			flag = true
			if fn ~= nil then
				fn()
				fn = nil
			end
		end,
	}
end

return createServerQueueSendNow