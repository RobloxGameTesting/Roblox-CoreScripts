local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local Promise = require(parent.Promise)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local ContentReactionsStoreTypes = require(SduiSharedContent.Stores.ContentReactionsStoreTypes)
local createContentReactionsStore = require(SduiSharedContent.Stores.createContentReactionsStore)
local getContentReactionsStore = require(SduiSharedContent.Stores.getContentReactionsStore)

local v = {}

local function useOptimisticReactions(value: string?, p, callback)
	local v2 = p or v
	local v3 = value or ""
	local flag = v3 == ""
	local contentReactionsStore = React.useMemo(function()
		return if flag then createContentReactionsStore() else nil
	end, { flag })
	local v4 = contentReactionsStore or getContentReactionsStore(false)

	React.useEffect(function()
		return if contentReactionsStore then contentReactionsStore.dispose else nil
	end, { contentReactionsStore })

	local signalState = SignalsReact.useSignalState(v4.getContentReactions(v3).data)

	local reactions = React.useMemo(function()
		return v4.getReactions(v3, v2)
	end, { v4, v3, signalState, v2 })

	React.useEffect(function()
		v4.reconcileReactions(v3, v2)
	end, { v4, v3, v2 })

	local callback2 = React.useCallback(function(data)
		local emoteId = data.emoteId
		if emoteId == "" or callback == nil then
			return
		end

		if v4.isReactionPending(v3, emoteId) then
			return
		end

		local flag = not data.hasUserAppliedReaction
		local result = callback(nil, nil, {
			emoteId = emoteId,
			shouldAdd = flag,
		})
		if not Promise.is(result) then
			return
		end

		local sign = if flag then 1 else -1
		v4.updateReaction(v3, v2, data, {
			emoteId = emoteId,
			reactionType = data.reactionType,
			hasUserAppliedReaction = flag,
			reactionCount = math.max(0, (data.reactionCount or 0) + sign),
		}, result)
	end, { v4, v3, v2, callback })

	return reactions, callback2
end

return useOptimisticReactions