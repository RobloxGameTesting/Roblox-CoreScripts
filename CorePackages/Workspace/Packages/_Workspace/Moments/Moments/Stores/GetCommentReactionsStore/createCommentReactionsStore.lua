local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Signals = require(parent.Signals)
local MomentsTypes = require(parent.MomentsTypes)

local function selectedEmoteId(p) -- 5 equivalent calls inferred from this helper
	return if p ~= nil and p.userReaction ~= nil then p.userReaction.emoteId else nil
end

local function selectionsAgree(p, desiredEmoteId: string?): boolean -- 1 equivalent call inferred from this helper
	return selectedEmoteId(p) == desiredEmoteId -- inferred equivalent call
end

local function restrictionFromState(data, feedItemId: string, key: string) -- 2 equivalent calls inferred from this helper
	local commentRestriction = data.commentRestrictionsByCommentId[key]
	local globalRestriction = data.globalRestriction or data.feedRestrictionsByFeedItemId[feedItemId]
	if not globalRestriction then
		if commentRestriction ~= nil and commentRestriction.feedItemId == feedItemId then
			globalRestriction = commentRestriction.errorCode
		else
			globalRestriction = nil
		end
	end

	return globalRestriction
end

local function transitionDeltas(key: string?, desiredEmoteId: string?) -- 4 equivalent calls inferred from this helper
	local counts = {}
	if key ~= nil and key ~= desiredEmoteId then
		counts[key] = -1
	end
	if desiredEmoteId ~= nil and desiredEmoteId ~= key then
		counts[desiredEmoteId] = (counts[desiredEmoteId] or 0) + 1
	end
	return counts
end

local function combineDeltas(countDeltas, items)
	local clone = table.clone(countDeltas)
	for k, item in items do
		local sum = (clone[k] or 0) + item
		if sum == 0 then
			clone[k] = nil
		else
			clone[k] = sum
		end
	end
	return clone
end

local function projectReactions(p, intent)
	local counts = table.create(#p.counts)
	local emoteIdSet = {}
	for _, count in p.counts do
		local countDelta = intent.countDeltas[count.emoteId] or 0
		table.insert(counts, {
			emoteId = count.emoteId,
			count = math.max(0, count.count + countDelta),
		})
		emoteIdSet[count.emoteId] = true
	end
	for emoteId, count in intent.countDeltas do
		if not emoteIdSet[emoteId] and count > 0 then
			table.insert(counts, {
				emoteId = emoteId,
				count = count,
			})
		end
	end

	return {
		counts = counts,
		userReaction = if intent.desiredEmoteId ~= nil then { emoteId = intent.desiredEmoteId } else nil,
	}
end

local function createCommentReactionsStore()
	local signal, fn = Signals.createSignal({
		intentsByCommentId = {},
		globalRestriction = nil,
		feedRestrictionsByFeedItemId = {},
		commentRestrictionsByCommentId = {},
		cooldownUntilMs = 0,
	})
	local signal2, fn2 = Signals.createSignal(0)
	local flag = false

	local function updateState(callback)
		if not flag then
			fn(callback(signal(false)))
		end
	end

	local function getIntent(key: string, p) -- 4 equivalent calls inferred from this helper
		return signal(p or false).intentsByCommentId[key]
	end

	local function getCooldownUntilMs(p)
		return signal(p or false).cooldownUntilMs
	end

	local function getRestriction(feedItemId: string, p: string, p2)
		return restrictionFromState(signal(p2 or false), feedItemId, p) -- inferred equivalent call
	end

	local function getProjection(feedItemId: string, key: string, p, p2)
		local data = signal(p2 or false)
		local intent = data.intentsByCommentId[key]
		return {
			reactions = if p ~= nil and intent ~= nil then projectReactions(p, intent) else p,

			status = if intent ~= nil then intent.status else nil,
			restriction = restrictionFromState(data, feedItemId, key), -- inferred equivalent call
			generation = if intent ~= nil then intent.generation else nil,
		}
	end

	local function beginIntent(feedItemId: string, key: string, p, desiredEmoteId: string?)
		if flag then
			return signal2(false)
		end
		local generation = signal2(false) + 1
		fn2(generation)
		local function fn3(data)
			local clone = table.clone(data.intentsByCommentId)
			local entry = clone[key]
			local v = selectedEmoteId(p) -- inferred equivalent call
			local countDeltas = {}
			local rollbackState
			if entry ~= nil then
				v = entry.desiredEmoteId
				countDeltas = entry.countDeltas
				if entry.rollbackState ~= nil then
					rollbackState = {
						desiredEmoteId = entry.rollbackState.desiredEmoteId,
						countDeltas = table.clone(entry.rollbackState.countDeltas),
					}
				elseif entry.status == "LocallyConfirmed" then
					rollbackState = {
						desiredEmoteId = entry.desiredEmoteId,
						countDeltas = table.clone(entry.countDeltas),
					}
				end
			end
			clone[key] = {
				feedItemId = feedItemId,
				desiredEmoteId = desiredEmoteId,
				countDeltas = combineDeltas(countDeltas, transitionDeltas(v, desiredEmoteId)), -- inferred equivalent call
				generation = generation,
				rollbackState = rollbackState,
				status = "Pending",
			}
			return {
				intentsByCommentId = clone,
				globalRestriction = data.globalRestriction,
				feedRestrictionsByFeedItemId = data.feedRestrictionsByFeedItemId,
				commentRestrictionsByCommentId = data.commentRestrictionsByCommentId,
				cooldownUntilMs = data.cooldownUntilMs,
			}
		end

		if not flag then
			fn(fn3(signal(false)))
		end

		return generation
	end

	local function updateIntentStatus(key: string, generation: number, status: string): boolean -- 3 equivalent calls inferred from this helper
		local intent = getIntent(key) -- inferred equivalent call
		if flag or intent == nil or intent.generation ~= generation then
			return false
		end
		local function fn3(data)
			local clone = table.clone(data.intentsByCommentId)
			local clone2 = table.clone(intent)
			clone2.status = status
			if status == "LocallyConfirmed" then
				clone2.rollbackState = nil
			end
			clone[key] = clone2
			return {
				intentsByCommentId = clone,
				globalRestriction = data.globalRestriction,
				feedRestrictionsByFeedItemId = data.feedRestrictionsByFeedItemId,
				commentRestrictionsByCommentId = data.commentRestrictionsByCommentId,
				cooldownUntilMs = data.cooldownUntilMs,
			}
		end

		if not flag then
			fn(fn3(signal(false)))
		end

		return true
	end

	local function confirmAndRebase(key: string, generation: number, p): boolean
		local intent = getIntent(key) -- inferred equivalent call
		if flag or intent == nil or intent.generation ~= generation then
			return false
		end
		local function fn3(data)
			local clone = table.clone(data.intentsByCommentId)
			local clone2 = table.clone(intent)
			clone2.countDeltas = transitionDeltas(selectedEmoteId(p), intent.desiredEmoteId) -- inferred equivalent call
			clone2.rollbackState = nil
			clone2.status = "LocallyConfirmed"
			clone[key] = clone2
			return {
				intentsByCommentId = clone,
				globalRestriction = data.globalRestriction,
				feedRestrictionsByFeedItemId = data.feedRestrictionsByFeedItemId,
				commentRestrictionsByCommentId = data.commentRestrictionsByCommentId,
				cooldownUntilMs = data.cooldownUntilMs,
			}
		end

		if not flag then
			fn(fn3(signal(false)))
		end

		return true
	end

	local function removeIntent(key: string, generation: number, errorCode: string?): boolean
		local intent = getIntent(key) -- inferred equivalent call
		if flag or intent == nil or intent.generation ~= generation then
			return false
		end
		local function fn3(data)
			local clone = table.clone(data.intentsByCommentId)
			if intent.rollbackState ~= nil then
				clone[key] = {
					feedItemId = intent.feedItemId,
					desiredEmoteId = intent.rollbackState.desiredEmoteId,
					countDeltas = table.clone(intent.rollbackState.countDeltas),
					generation = intent.generation,
					rollbackState = nil,
					status = "LocallyConfirmed",
				}
			else
				clone[key] = nil
			end
			local clone2 = table.clone(data.commentRestrictionsByCommentId)
			if errorCode ~= nil then
				clone2[key] = {
					feedItemId = intent.feedItemId,
					errorCode = errorCode,
					generation = intent.generation,
				}
			else
				clone2[key] = nil
			end
			return {
				intentsByCommentId = clone,
				globalRestriction = data.globalRestriction,
				feedRestrictionsByFeedItemId = data.feedRestrictionsByFeedItemId,
				commentRestrictionsByCommentId = clone2,
				cooldownUntilMs = data.cooldownUntilMs,
			}
		end

		if not flag then
			fn(fn3(signal(false)))
		end

		return true
	end

	local function expireIntent(key: string, generation: number): boolean
		local intent = getIntent(key) -- inferred equivalent call
		if flag or intent == nil or intent.generation ~= generation then
			return false
		end
		local function fn3(data) -- 1 equivalent call inferred from this helper
			local clone = table.clone(data.intentsByCommentId)
			clone[key] = nil
			return {
				intentsByCommentId = clone,
				globalRestriction = data.globalRestriction,
				feedRestrictionsByFeedItemId = data.feedRestrictionsByFeedItemId,
				commentRestrictionsByCommentId = data.commentRestrictionsByCommentId,
				cooldownUntilMs = data.cooldownUntilMs,
			}
		end

		if not flag then
			fn(fn3(signal(false))) -- inferred equivalent call
		end

		return true
	end

	local function reconcile(feedItemId: string, key: string, p, p2: number)
		if p == nil then
			return false
		end
		local flag2 = false
		local function fn3(data)
			local clone = table.clone(data.commentRestrictionsByCommentId)
			local entry = clone[key]
			if entry ~= nil and entry.feedItemId == feedItemId and p2 >= entry.generation then
				clone[key] = nil
			end
			local intent = data.intentsByCommentId[key]
			local clone2 = table.clone(data.intentsByCommentId)
			if intent ~= nil then
				if selectionsAgree(p, intent.desiredEmoteId) then -- inferred equivalent call
					clone2[key] = nil
					flag2 = true
				elseif p2 >= intent.generation then
					local clone3 = table.clone(intent)
					clone3.countDeltas = transitionDeltas(selectedEmoteId(p), intent.desiredEmoteId) -- inferred equivalent call
					if intent.rollbackState ~= nil then
						clone3.rollbackState = {
							desiredEmoteId = intent.rollbackState.desiredEmoteId,
							countDeltas = transitionDeltas(selectedEmoteId(p), intent.rollbackState.desiredEmoteId), -- inferred equivalent call
						}
					end

					clone2[key] = clone3
				end
			end
			return {
				intentsByCommentId = clone2,
				globalRestriction = data.globalRestriction,
				feedRestrictionsByFeedItemId = data.feedRestrictionsByFeedItemId,
				commentRestrictionsByCommentId = clone,
				cooldownUntilMs = data.cooldownUntilMs,
			}
		end

		if not flag then
			fn(fn3(signal(false)))
		end

		return flag2
	end

	local function setGlobalRestriction(globalRestriction: string?)
		local function fn3(data) -- 1 equivalent call inferred from this helper
			return {
				intentsByCommentId = data.intentsByCommentId,
				globalRestriction = globalRestriction,
				feedRestrictionsByFeedItemId = data.feedRestrictionsByFeedItemId,
				commentRestrictionsByCommentId = data.commentRestrictionsByCommentId,
				cooldownUntilMs = data.cooldownUntilMs,
			}
		end

		if not flag then
			fn(fn3(signal(false))) -- inferred equivalent call
		end
	end

	local function setFeedRestriction(key: string, feedRestriction: string?)
		local function fn3(data)
			local clone = table.clone(data.feedRestrictionsByFeedItemId)
			if feedRestriction ~= nil then
				clone[key] = feedRestriction
			else
				clone[key] = nil
			end
			return {
				intentsByCommentId = data.intentsByCommentId,
				globalRestriction = data.globalRestriction,
				feedRestrictionsByFeedItemId = clone,
				commentRestrictionsByCommentId = data.commentRestrictionsByCommentId,
				cooldownUntilMs = data.cooldownUntilMs,
			}
		end

		if not flag then
			fn(fn3(signal(false)))
		end
	end

	local function setCommentRestriction(feedItemId: string, key: string, errorCode: string?, generation: number)
		local function fn3(data)
			local clone = table.clone(data.commentRestrictionsByCommentId)
			if errorCode ~= nil then
				clone[key] = {
					feedItemId = feedItemId,
					errorCode = errorCode,
					generation = generation,
				}
			else
				clone[key] = nil
			end
			return {
				intentsByCommentId = data.intentsByCommentId,
				globalRestriction = data.globalRestriction,
				feedRestrictionsByFeedItemId = data.feedRestrictionsByFeedItemId,
				commentRestrictionsByCommentId = clone,
				cooldownUntilMs = data.cooldownUntilMs,
			}
		end

		if not flag then
			fn(fn3(signal(false)))
		end
	end

	local function setCooldownUntilMs(cooldownUntilMs: number)
		local function fn3(data) -- 1 equivalent call inferred from this helper
			return {
				intentsByCommentId = data.intentsByCommentId,
				globalRestriction = data.globalRestriction,
				feedRestrictionsByFeedItemId = data.feedRestrictionsByFeedItemId,
				commentRestrictionsByCommentId = data.commentRestrictionsByCommentId,
				cooldownUntilMs = math.max(0, cooldownUntilMs),
			}
		end

		if not flag then
			fn(fn3(signal(false))) -- inferred equivalent call
		end
	end

	local function clearComment(key: string)
		local function fn3(data)
			local clone = table.clone(data.intentsByCommentId)
			clone[key] = nil
			local clone2 = table.clone(data.commentRestrictionsByCommentId)
			clone2[key] = nil
			return {
				intentsByCommentId = clone,
				globalRestriction = data.globalRestriction,
				feedRestrictionsByFeedItemId = data.feedRestrictionsByFeedItemId,
				commentRestrictionsByCommentId = clone2,
				cooldownUntilMs = data.cooldownUntilMs,
			}
		end

		if not flag then
			fn(fn3(signal(false)))
		end
	end

	local function clearFeed(feedItemId: string)
		local function fn3(data)
			local clone = table.clone(data.intentsByCommentId)
			for k, v in clone do
				if v.feedItemId == feedItemId then
					clone[k] = nil
				end
			end
			local clone2 = table.clone(data.feedRestrictionsByFeedItemId)
			clone2[feedItemId] = nil
			local clone3 = table.clone(data.commentRestrictionsByCommentId)
			for k, v in clone3 do
				if v.feedItemId == feedItemId then
					clone3[k] = nil
				end
			end
			return {
				intentsByCommentId = clone,
				globalRestriction = data.globalRestriction,
				feedRestrictionsByFeedItemId = clone2,
				commentRestrictionsByCommentId = clone3,
				cooldownUntilMs = data.cooldownUntilMs,
			}
		end

		if not flag then
			fn(fn3(signal(false)))
		end
	end

	local function clear()
		if flag then
			return
		end
		fn2(signal2(false) + 1)
		fn({
			intentsByCommentId = {},
			globalRestriction = nil,
			feedRestrictionsByFeedItemId = {},
			commentRestrictionsByCommentId = {},
			cooldownUntilMs = 0,
		})
	end

	local function dispose()
		if flag then
			return
		end
		clear()
		flag = true
	end

	return {
		getGeneration = signal2,
		getCooldownUntilMs = getCooldownUntilMs,
		getIntent = getIntent,
		getRestriction = getRestriction,
		getProjection = getProjection,
		beginIntent = beginIntent,
		markPending = function(p: string, generation: number)
			return updateIntentStatus(p, generation, "Pending") -- inferred equivalent call
		end,

		markUncertain = function(p: string, generation: number)
			return updateIntentStatus(p, generation, "Uncertain") -- inferred equivalent call
		end,

		markLocallyConfirmed = function(p: string, generation: number)
			return updateIntentStatus(p, generation, "LocallyConfirmed") -- inferred equivalent call
		end,

		confirmAndRebase = confirmAndRebase,
		rollback = removeIntent,
		expireIntent = expireIntent,
		reconcile = reconcile,
		setGlobalRestriction = setGlobalRestriction,
		setFeedRestriction = setFeedRestriction,
		setCommentRestriction = setCommentRestriction,
		setCooldownUntilMs = setCooldownUntilMs,
		clearComment = clearComment,
		clearFeed = clearFeed,
		clear = clear,
		dispose = dispose,
	}
end

return createCommentReactionsStore