local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Signals = require(parent.Signals)
local FFlagMomentsStatsDeepLink = require(parent.SharedFlags).FFlagMomentsStatsDeepLink

local createSignal = Signals.createSignal

local function createDeepLinkStore()
	local signal, fn = createSignal(nil)

	local signal2, fn2 = createSignal(nil)

	local signal3, fn3 = createSignal(nil)

	local function getPendingStatsFeedItemId(_)
		return nil
	end
	local function setPendingStatsFeedItemId(_) end
	if FFlagMomentsStatsDeepLink then
		local signal4, fn4 = createSignal(nil)
		getPendingStatsFeedItemId = signal4
		setPendingStatsFeedItemId = function(p: string?)
			fn4(p)
		end
	end

	local function takeStatsTarget(p: string): boolean
		if getPendingStatsFeedItemId(false) ~= p then
			return false
		end
		setPendingStatsFeedItemId(nil)
		return true
	end

	local function setDeepLinkedMoment(deepLinkId: string?, p: string?, value) -- 1 equivalent call inferred from this helper
		fn(deepLinkId)
		fn2(if deepLinkId ~= nil then p else nil)

		if deepLinkId ~= nil then
			fn3(
				if value ~= nil then { deepLinkId = deepLinkId, feedItemId = nil, commentId = value.commentId } else nil
			)
		end
	end

	local function setDeepLinkedMomentId(deepLinkId: string?)
		setDeepLinkedMoment(deepLinkId) -- inferred equivalent call
	end

	local function resolvePendingCommentsTarget(deepLinkId: string, feedItemId: string?)
		local result = signal3(false)
		if result == nil or result.deepLinkId ~= deepLinkId then
			return
		end
		fn3(
			if feedItemId ~= nil and feedItemId ~= "" then {
				deepLinkId = deepLinkId,
				feedItemId = feedItemId,
				commentId = result.commentId,
			} else nil
		)
	end

	local function takeCommentsTarget(feedItemId: string)
		local result = signal3(false)
		if result == nil or result.feedItemId == nil or result.feedItemId ~= feedItemId then
			return nil
		end
		fn3(nil)
		return { commentId = result.commentId }
	end

	return {
		getDeepLinkedMomentId = signal,
		getDeepLinkedMomentTargetIdType = signal2,
		getPendingCommentsTarget = signal3,
		setDeepLinkedMomentId = setDeepLinkedMomentId,
		setDeepLinkedMoment = setDeepLinkedMoment,
		resolvePendingCommentsTarget = resolvePendingCommentsTarget,
		takeCommentsTarget = takeCommentsTarget,
		getPendingStatsFeedItemId = getPendingStatsFeedItemId,
		setPendingStatsFeedItemId = setPendingStatsFeedItemId,
		takeStatsTarget = takeStatsTarget,
	}
end

return createDeepLinkStore