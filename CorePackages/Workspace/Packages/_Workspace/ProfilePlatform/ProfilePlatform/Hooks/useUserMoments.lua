local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local AppLifecycleObserverService
pcall(function()
	AppLifecycleObserverService = game:GetService("AppLifecycleObserverService")
end)

local React = require(parent.React)
local Cryo = require(parent.Cryo)
local SignalsReact = require(parent.SignalsReact)
local SharedFlags = require(parent.SharedFlags)
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId

local MomentsGetMomentsUserStore = require(parent.DataHydration.MomentsGetMomentsUserStore)
local MomentsStoreTypes = require(parent.DataHydration.MomentsStoreTypes)

local GetDeletedMomentsStore = require(parent.Moments.GetDeletedMomentsStore)

local FFlagMomentsRemoveDeletedFromProfile = SharedFlags.FFlagMomentsRemoveDeletedFromProfile
local FFlagMomentsRefreshOwnMomentsAfterPublish = SharedFlags.FFlagMomentsRefreshOwnMomentsAfterPublish
local FFlagMomentsOptimisticProfilePending = SharedFlags.FFlagMomentsOptimisticProfilePending
local FFlagMomentsRefreshProfileOnPostStatus = SharedFlags.FFlagMomentsRefreshProfileOnPostStatus

local function useUserMoments(current: string?, userId)
	local state, setState = React.useState({})
	local state2, setState2 = React.useState(nil)
	local hasMore, setHasMore = React.useState(false)
	local hasFailed, setHasFailed = React.useState(false)
	local isLoadingMore, setIsLoadingMore = React.useState(false)
	local ref = React.useRef(nil)

	local localUserId
	if FFlagMomentsRefreshProfileOnPostStatus or FFlagMomentsOptimisticProfilePending then
		localUserId = useLocalUserId()
	end

	local flag = localUserId ~= nil and tostring(localUserId) == current

	local signalState
	if
		FFlagMomentsRefreshOwnMomentsAfterPublish
		or FFlagMomentsRefreshProfileOnPostStatus
		or FFlagMomentsOptimisticProfilePending
	then
		signalState = SignalsReact.useSignalState(MomentsGetMomentsUserStore(false).getUserMomentsVersion)
	else
		signalState = 0
	end

	local signalState2 = if FFlagMomentsOptimisticProfilePending
		then SignalsReact.useSignalState(MomentsGetMomentsUserStore(false).getPendingUserMoments)
		else {}

	React.useEffect(function()
		local v = if current ~= nil then tonumber(current) else nil
		if v == nil then
			return
		end
		local momentsGetMomentsUserStore = MomentsGetMomentsUserStore(false)

		if
			(FFlagMomentsRefreshProfileOnPostStatus or FFlagMomentsOptimisticProfilePending)
			and ref.current ~= current
		then
			ref.current = current

			if flag then
				momentsGetMomentsUserStore.evictUserMoments(v)
			end
		end
		local flag2 = false

		momentsGetMomentsUserStore.getUserMoments(v)
			:andThen(function(p)
				if not flag2 then
					setHasFailed(false)
					setState(p.moments)
					setState2(p.nextCursor)
					setHasMore(p.nextCursor ~= nil)
				end
			end)
			:catch(function()
				if not flag2 then
					setHasFailed(true)
				end
			end)
		return function()
			flag2 = true
		end
	end, { current, signalState, flag })

	if FFlagMomentsRefreshProfileOnPostStatus or FFlagMomentsOptimisticProfilePending then
		React.useEffect(function()
			if not flag then
				return
			end

			local v = userId or AppLifecycleObserverService
			if v == nil then
				return
			end
			local onUnhideConnection = v.OnUnhide:Connect(function()
				local v = if current ~= nil then tonumber(current) else nil
				if v ~= nil then
					MomentsGetMomentsUserStore(false).invalidateUser(v)
				end
			end)
			return function()
				onUnhideConnection:Disconnect()
			end
		end, { current, userId, flag })
	end

	local loadMore = React.useCallback(function()
		local v = if current ~= nil then tonumber(current) else nil
		if v == nil or state2 == nil or not hasMore or isLoadingMore then
			return
		end
		setIsLoadingMore(true)
		MomentsGetMomentsUserStore(false).getUserMoments(v, state2)
			:andThen(function(p)
				setState(function(p2)
					return Cryo.List.join(p2, p.moments)
				end)

				setHasMore(p.nextCursor ~= nil and p.nextCursor ~= state2)
				setState2(p.nextCursor)
			end)
			:catch(function() end)
			:finally(function()
				setIsLoadingMore(false)
			end)
	end, { current, state2, hasMore, isLoadingMore })

	local moments = state
	local signalState3
	if FFlagMomentsRemoveDeletedFromProfile or FFlagMomentsOptimisticProfilePending then
		signalState3 = SignalsReact.useSignalState(GetDeletedMomentsStore(false).getDeletedIds)
		local signalState4 = signalState3
		moments = React.useMemo(function()
			if #signalState4 == 0 then
				return state
			end
			local states = {}
			for _, state3 in state do
				if not table.find(signalState4, state3.momentId) then
					table.insert(states, state3)
				end
			end
			return states
		end, { state, signalState4 })
	end
	if FFlagMomentsOptimisticProfilePending then
		local v = if current ~= nil then tonumber(current) else nil
		local state3, setState3 = React.useState({})
		local momentIdSet = React.useMemo(function()
			local v2 = if v ~= nil then signalState2[v] or {} else {}
			local momentIdSet = {}

			local idSet = {}
			for _, state4 in state do
				idSet[state4.momentId] = true
				local feedItemId = state4.recommendationMetadata.feedItemId
				if feedItemId ~= nil and feedItemId ~= "" then
					idSet[feedItemId] = true
				end
			end
			for _, v3 in v2 do
				local publishedMoment = v3.publishedMoment
				if publishedMoment ~= nil then
					local feedItemId = publishedMoment.recommendationMetadata.feedItemId

					if
						idSet[publishedMoment.momentId]
						or feedItemId ~= nil and idSet[feedItemId]
						or signalState3 ~= nil and table.find(signalState3, publishedMoment.momentId) ~= nil
					then
						momentIdSet[v3.moment.momentId] = true
					end
				end
			end
			return momentIdSet
		end, { v, state, signalState2, signalState3 })
		React.useEffect(function()
			setState3(function(p)
				local clone = table.clone(p)
				local flag = false
				for k in momentIdSet do
					if not clone[k] then
						clone[k] = true
						flag = true
					end
				end
				return if flag then clone else p
			end)
		end, { momentIdSet })
		local v2 = if v ~= nil then signalState2[v] else nil
		if v2 ~= nil and #v2 > 0 then
			local moments2 = {}
			for _, v3 in v2 do
				local moment = v3.moment

				if not momentIdSet[moment.momentId] and not state3[moment.momentId] then
					table.insert(moments2, moment)
				end
			end
			if #moments2 > 0 then
				moments = Cryo.List.join(moments2, moments)
			end
		end
	end

	return {
		moments = moments,
		hasMore = hasMore,
		hasFailed = hasFailed,
		isLoadingMore = isLoadingMore,
		loadMore = loadMore,
	}
end

return useUserMoments