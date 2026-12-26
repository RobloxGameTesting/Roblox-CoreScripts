local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local MomentsCommon = require(parent.MomentsCommon)
local Signals = require(parent.Signals)
local SignalsExperimental = require(parent.SignalsExperimental)
local SharedFlags = require(parent.SharedFlags)
local FFlagMomentsOptimisticProfilePending = SharedFlags.FFlagMomentsOptimisticProfilePending
local FFlagMomentsDeferAvatarPostsHydration = SharedFlags.FFlagMomentsDeferAvatarPostsHydration
local FFlagMomentsStatsDeepLink = SharedFlags.FFlagMomentsStatsDeepLink
local createPendingFeedOverlay = require(script.Parent.createPendingFeedOverlay)
local GetDeletedMomentsStore = require(Moments.Stores.GetDeletedMomentsStore)
local FFlagMomentsParentTimeLimit = MomentsCommon.Flags.FFlagMomentsParentTimeLimit

local Analytics = MomentsCommon.Analytics
local RecommendationSource = MomentsCommon.Analytics.RecommendationSource
local MomentsSurfaceLoadManager = MomentsCommon.Performance.MomentsSurfaceLoadManager

local FeedTypes = require(script.Parent.FeedTypes)
local createPagerStore = require(Moments.Components.VerticalPager.createPagerStore)
local FFlagMomentsModeratedMomentPage = require(Moments.Flags.FFlagMomentsModeratedMomentPage)
local FFlagMomentsFixTappedMomentIndex = require(Moments.Flags.FFlagMomentsFixTappedMomentIndex)

local createSignal = Signals.createSignal

local v = { kind = "skeleton" }

local v2 = { kind = "endState" }

local v3 = { kind = "caughtUp" }

local function isTerminalPage(item): boolean -- 2 equivalent calls inferred from this helper
	return item.kind == "endState" or item.kind == "caughtUp"
end

local function isSentinel(item) -- 3 equivalent calls inferred from this helper
	return item.kind == "skeleton" or isTerminalPage(item) -- inferred equivalent call
end

local function createFeedStore(data, callback, flag: boolean?, p: number?, p2)
	local endsWithCaughtUp = data.endsWithCaughtUp == true
	local pagerStore = createPagerStore()
	local pendingFeedOverlay =
		if FFlagMomentsOptimisticProfilePending and data.getPendingItems ~= nil then createPendingFeedOverlay() else nil

	local effect
	local flag2 = false

	local initialMomentId

	local signal, fn = createSignal(nil)

	local signal2, fn2 = createSignal("Loading")
	local currentStatus = "Loading"

	local signal3, fn3 = createSignal(nil)
	local signal4, fn4 = createSignal(true)
	local signal5, fn5 = createSignal(false)
	local recommendationSource = data.recommendationSource or "Unknown"

	local nextCursor
	local debounce = false
	local flag3 = false
	local lastIsLimitReached = false
	local effect2

	local currentSessionGeneration

	local v4 = 0

	local count = 0

	local set = {}

	local v5 = p
	local signal6, fn6 = createSignal(false)

	local signal7, v6 = createSignal(false)

	local list = {}

	local function stripTrailingSkeleton() -- 4 equivalent calls inferred from this helper
		local items = pagerStore.getItems(false)
		local item = items[#items]
		if item ~= nil and item.kind == "skeleton" then
			pagerStore.removeItem(#items)
		end
	end

	local function dedupeAndTrack(items)
		if callback == nil then
			return items
		end
		local result = {}
		for _, item in items do
			local success, result2 = pcall(callback, item)
			if success then
				if result2 == nil or result2 == "" then
					table.insert(result, item)
				elseif set[result2] then
					Analytics.reportMomentsFeedItemFiltered("duplicate", recommendationSource)
				else
					set[result2] = true
					table.insert(result, item)
				end
			else
				Analytics.reportMomentsFeedItemFiltered("malformed", recommendationSource)
			end
		end
		return result
	end

	local function countRealItems(items) -- 5 equivalent calls inferred from this helper
		local count = 0
		for _, item in items do
			if not isSentinel(item) then -- inferred equivalent call
				count += 1
			end
		end
		return count
	end

	local function publishStatus() -- 3 equivalent calls inferred from this helper
		local currentStatus2 = currentStatus
		if FFlagMomentsParentTimeLimit and lastIsLimitReached then
			currentStatus2 = "LimitReached"
		elseif pendingFeedOverlay ~= nil then
			if countRealItems(pagerStore.getItems(false)) > 0 then -- inferred equivalent call
				currentStatus2 = currentStatus == "LoadingMore" and "LoadingMore" or "Loaded"
			elseif currentStatus == "Loaded" then
				currentStatus2 = "Empty"
			end
		end
		fn2(currentStatus2)
	end

	local function setStatus(status) -- 12 equivalent calls inferred from this helper
		currentStatus = status
		publishStatus() -- inferred equivalent call
	end

	local function getRetainedItems() -- 2 equivalent calls inferred from this helper
		local clone = table.clone(pagerStore.getItems(false))
		for _, item in list do
			table.insert(clone, item)
		end
		return clone
	end

	local function maybeAppendEndState()
		if v5 == nil or signal6(false) then
			return
		end
		local items = pagerStore.getItems(false)
		if countRealItems(items) < v5 then -- inferred equivalent call
			return
		end
		if countRealItems(items) > v5 then -- inferred equivalent call
			local items2 = {}
			local count = 0
			for _, item in items do
				if isSentinel(item) then -- inferred equivalent call
					continue
				end

				if count < v5 then
					count += 1
					table.insert(items2, item)
				else
					table.insert(list, item)
				end
			end
			pagerStore.setItems(items2)
		end
		assert(v6, "end-state fixes require the eligibility signal")(signal4(false) or #list > 0)
		fn6(true)
		pagerStore.addItems({ v2 })
	end

	local function appendTerminalPage()
		local items = pagerStore.getItems(false)
		local v = endsWithCaughtUp and not signal4(false) and #list == 0
		if v and (v5 == nil or countRealItems(items) <= v5) then -- inferred equivalent call
			local item = items[#items]
			if item ~= nil and not isSentinel(item) then -- inferred equivalent call
				pagerStore.addItems({ v3 })
			end
			return
		end
		maybeAppendEndState()
	end

	local function commitItems(items)
		if pendingFeedOverlay == nil then
			pagerStore.setItems(items)
			return
		end
		local currentItem = pagerStore.getCurrentItem(false)
		local identity = if currentItem ~= nil then pendingFeedOverlay.identity(currentItem) else nil
		pendingFeedOverlay.retireMissing(getRetainedItems()) -- inferred equivalent call
		local merged = pendingFeedOverlay.merge(items)
		SignalsExperimental.batch(function()
			pagerStore.setItems(merged)
			for k, v in merged do
				local identity2 = pendingFeedOverlay.identity(v)
				if identity ~= nil and identity2 == identity then
					pagerStore.goToItem(k)
				end
			end
		end)

		if callback ~= nil then
			for _, v in merged do
				if v.kind == "moment" then
					local result = callback(v)
					if result ~= nil then
						set[result] = true
					end
				end
			end
		end
	end

	local function findMomentIndex(initialMomentId: string?)
		if initialMomentId == nil then
			return nil
		end
		local result = assert(pendingFeedOverlay, "initial identity resolution requires the pending overlay")
		for k, item in pagerStore.getItems(false) do
			if
				item.kind == "moment"
				and (result.identity(item) == initialMomentId or item.moment.momentId == initialMomentId)
			then
				return k
			end
			if item.kind == "unavailableMoment" and item.targetId == initialMomentId then
				return k
			end
		end
		return nil
	end

	local function isInitialMoment(p): boolean
		if
			FFlagMomentsStatsDeepLink
			and initialMomentId ~= nil
			and (p.kind == "moment" or p.kind == "avatarMoment")
			and p.moment.momentId == initialMomentId
		then
			return true
		end
		local initialMomentId2 = data.initialMomentId
		if initialMomentId2 == nil or p.kind ~= "moment" and p.kind ~= "avatarMoment" then
			return false
		end
		if p.moment.momentId == initialMomentId2 then
			return true
		end
		return pendingFeedOverlay ~= nil and pendingFeedOverlay.identity(p) == initialMomentId2
	end

	local function resolveInitialIndex(flag: boolean) -- 8 equivalent calls inferred from this helper
		local momentIndex = findMomentIndex(data.initialMomentId)
		if momentIndex ~= nil or flag then
			fn(momentIndex)

			if FFlagMomentsFixTappedMomentIndex and momentIndex ~= nil and not flag2 then
				flag2 = true
				pagerStore.goToItem(momentIndex)
			end
		end
	end

	local function runFetch(flag4: boolean, flag5: boolean?) -- 1 equivalent call inferred from this helper
		if flag3 then
			return
		end

		if not flag4 and not signal4(false) then
			return
		end
		if FFlagMomentsParentTimeLimit and lastIsLimitReached then
			return
		end

		count += 1
		local thisCount = count
		debounce = true
		fn5(false)

		local sessionGeneration

		if flag4 then
			Analytics.reportMomentsFeedLoadAttempt(recommendationSource)

			fn3(nil)
			commitItems({ v })
			if pendingFeedOverlay ~= nil then
				resolveInitialIndex(false) -- inferred equivalent call
			end
			setStatus("Loading") -- inferred equivalent call

			v5 = p
			fn6(false)
			assert(v6, "end-state fixes require the eligibility signal")(false)
			table.clear(list)
			if flag then
				MomentsSurfaceLoadManager.start()
				MomentsSurfaceLoadManager.primaryDataStarted()
				MomentsSurfaceLoadManager.primaryDataNetworkFetch()
				sessionGeneration = MomentsSurfaceLoadManager.getSessionGeneration()
				if FFlagMomentsParentTimeLimit then
					currentSessionGeneration = sessionGeneration
				end
			end
		else
			Analytics.reportMomentsFeedLoadMore("attempted", recommendationSource)

			if not flag5 then
				pagerStore.addItems({ v })
			end
			setStatus("LoadingMore") -- inferred equivalent call
		end

		local nextCursor2 = if flag4 then nil else nextCursor
		task.spawn(function()
			local success, result = pcall(data.fetchAsync, nextCursor2)

			if flag3 or thisCount ~= count then
				return
			end
			debounce = false

			local v = flag
				and flag4
				and sessionGeneration ~= nil
				and MomentsSurfaceLoadManager.getSessionGeneration() == sessionGeneration
			if v then
				MomentsSurfaceLoadManager.primaryDataResponseReceived()
			end

			local momentsParseMomentsLimitError
			if FFlagMomentsParentTimeLimit and not success and p2 ~= nil then
				momentsParseMomentsLimitError = require(parent.DataHydration.MomentsParseMomentsLimitError)(result)
			end

			if momentsParseMomentsLimitError ~= nil then
				if flag4 and pendingFeedOverlay ~= nil then
					commitItems({})
					resolveInitialIndex(true) -- inferred equivalent call
				else
					stripTrailingSkeleton() -- inferred equivalent call
				end

				lastIsLimitReached = true

				p2.markLimitReached(momentsParseMomentsLimitError.limitSeconds)
				setStatus(pagerStore.getCount(false) == 0 and "Empty" or "Loaded") -- inferred equivalent call
				if flag4 then
					Analytics.reportMomentsFeedState("failed", recommendationSource, "parentalTimeLimitReached")
				else
					Analytics.reportMomentsFeedLoadMore("failed", recommendationSource, "parentalTimeLimitReached")
				end
				if v then
					MomentsSurfaceLoadManager.abort("parentalTimeLimitReached")
				end
				return
			end

			local result2 =
				if success and type(result) == "table" and type(result.items) == "table" then result else nil

			if result2 ~= nil then
				local result3

				if flag4 then
					set = {}
					result3 = dedupeAndTrack(result2.items)
					local function commitFirstPage()
						commitItems(result3)
						if pendingFeedOverlay ~= nil then
							resolveInitialIndex(true) -- inferred equivalent call

							if FFlagMomentsFixTappedMomentIndex then
								flag2 = true
							end

							local momentIndex = findMomentIndex(result2.initialMomentId)
							if momentIndex ~= nil then
								pagerStore.goToItem(momentIndex)
							end
						end

						if
							FFlagMomentsStatsDeepLink
							and result2.initialMomentId ~= nil
							and data.recommendationSource == RecommendationSource.Profile
						then
							for k, item in pagerStore.getItems(false) do
								if
									(item.kind == "moment" or item.kind == "avatarMoment")
									and item.moment.momentId == result2.initialMomentId
								then
									initialMomentId = result2.initialMomentId
									pagerStore.goToItem(k)
									return
								end
							end
						end
					end
					if FFlagMomentsFixTappedMomentIndex then
						SignalsExperimental.batch(commitFirstPage)
					else
						commitFirstPage()
					end
				else
					result3 = dedupeAndTrack(result2.items)
					local clone = table.clone(pagerStore.getItems(false))
					local entry = clone[#clone]
					if entry ~= nil and entry.kind == "skeleton" then
						table.remove(clone)
					end
					for _, v7 in result3 do
						table.insert(clone, v7)
					end
					commitItems(clone)
				end
				nextCursor = result2.nextCursor

				v4 = if not flag4 and #result3 == 0 then v4 + 1 else 0
				fn4(result2.nextCursor ~= nil and v4 < 3)
				local status = pagerStore.getCount(false) == 0 and "Empty" or "Loaded"
				setStatus(status) -- inferred equivalent call
				if flag4 then
					Analytics.reportMomentsFeedState(
						status == "Loaded" and "loaded" or "empty",
						recommendationSource,
						nil
					)
				end
				if v then
					local currentItem = pagerStore.getCurrentItem(false)

					if
						FFlagMomentsModeratedMomentPage
						and currentItem ~= nil
						and currentItem.kind == "unavailableMoment"
					then
						MomentsSurfaceLoadManager.abort("unavailable")
					elseif status == "Loaded" then
						MomentsSurfaceLoadManager.primaryDataReady()
					else
						MomentsSurfaceLoadManager.abort("empty")
					end
				end
				if result2.onAccepted ~= nil then
					result2.onAccepted()
				end
				if p ~= nil or endsWithCaughtUp then
					appendTerminalPage()
				end
			elseif flag4 then
				if pendingFeedOverlay ~= nil then
					commitItems({})
					resolveInitialIndex(true) -- inferred equivalent call
				else
					pagerStore.reset()
				end
				fn3(success and "Malformed feed batch" or tostring(result))
				setStatus("Failed") -- inferred equivalent call
				Analytics.reportMomentsFeedState(
					"failed",
					recommendationSource,
					success and "malformedResponse" or "requestFailed"
				)
				if v then
					MomentsSurfaceLoadManager.abort("failed")
				end
			else
				stripTrailingSkeleton() -- inferred equivalent call

				fn5(true)
				setStatus(pagerStore.getCount(false) == 0 and "Empty" or "Loaded") -- inferred equivalent call
				Analytics.reportMomentsFeedLoadMore(
					"failed",
					recommendationSource,
					success and "malformedResponse" or "requestFailed"
				)
			end
		end)
	end

	local function loadInitial()
		runFetch(true)
	end

	local function loadMore()
		if pendingFeedOverlay ~= nil and (count == 0 or signal3(false) ~= nil) then
			return
		end
		if p ~= nil and signal6(false) then
			return
		end

		if debounce or signal5(false) then
			return
		elseif flag3 then
			return
		elseif not signal4(false) then
			return
		elseif FFlagMomentsParentTimeLimit and lastIsLimitReached then
			return
		end

		count += 1
		local thisCount = count
		debounce = true
		fn5(false)

		local v7

		Analytics.reportMomentsFeedLoadMore("attempted", recommendationSource)

		pagerStore.addItems({ v })
		currentStatus = "LoadingMore"
		local currentStatus2 = currentStatus
		if FFlagMomentsParentTimeLimit and lastIsLimitReached then
			currentStatus2 = "LimitReached"
		elseif pendingFeedOverlay ~= nil then
			local items = pagerStore.getItems(false)
			local count2 = 0
			for _, item in items do
				if item.kind ~= "skeleton" and not isTerminalPage(item) then
					count2 += 1
				end
			end

			if count2 > 0 then
				currentStatus2 = currentStatus == "LoadingMore" and "LoadingMore" or "Loaded"
			elseif currentStatus == "Loaded" then
				currentStatus2 = "Empty"
			end
		end
		fn2(currentStatus2)

		local currentNextCursor = nextCursor

		local flag4 = false
		task.spawn(function()
			local success, result = pcall(data.fetchAsync, currentNextCursor)

			if flag3 or thisCount ~= count then
				return
			end
			debounce = false

			local v = flag and flag4 and v7 ~= nil and MomentsSurfaceLoadManager.getSessionGeneration() == v7
			if v then
				MomentsSurfaceLoadManager.primaryDataResponseReceived()
			end

			local momentsParseMomentsLimitError
			if FFlagMomentsParentTimeLimit and not success and p2 ~= nil then
				momentsParseMomentsLimitError = require(parent.DataHydration.MomentsParseMomentsLimitError)(result)
			end

			if momentsParseMomentsLimitError ~= nil then
				if flag4 and pendingFeedOverlay ~= nil then
					commitItems({})
					resolveInitialIndex(true) -- inferred equivalent call
				else
					stripTrailingSkeleton() -- inferred equivalent call
				end

				lastIsLimitReached = true

				p2.markLimitReached(momentsParseMomentsLimitError.limitSeconds)
				setStatus(pagerStore.getCount(false) == 0 and "Empty" or "Loaded") -- inferred equivalent call
				if flag4 then
					Analytics.reportMomentsFeedState("failed", recommendationSource, "parentalTimeLimitReached")
				else
					Analytics.reportMomentsFeedLoadMore("failed", recommendationSource, "parentalTimeLimitReached")
				end
				if v then
					MomentsSurfaceLoadManager.abort("parentalTimeLimitReached")
				end
				return
			end

			local result2 =
				if success and type(result) == "table" and type(result.items) == "table" then result else nil

			if result2 ~= nil then
				local result3

				if flag4 then
					set = {}
					result3 = dedupeAndTrack(result2.items)
					local function commitFirstPage()
						commitItems(result3)
						if pendingFeedOverlay ~= nil then
							resolveInitialIndex(true) -- inferred equivalent call

							if FFlagMomentsFixTappedMomentIndex then
								flag2 = true
							end

							local momentIndex = findMomentIndex(result2.initialMomentId)
							if momentIndex ~= nil then
								pagerStore.goToItem(momentIndex)
							end
						end

						if
							FFlagMomentsStatsDeepLink
							and result2.initialMomentId ~= nil
							and data.recommendationSource == RecommendationSource.Profile
						then
							for k, item in pagerStore.getItems(false) do
								if
									(item.kind == "moment" or item.kind == "avatarMoment")
									and item.moment.momentId == result2.initialMomentId
								then
									initialMomentId = result2.initialMomentId
									pagerStore.goToItem(k)
									return
								end
							end
						end
					end
					if FFlagMomentsFixTappedMomentIndex then
						SignalsExperimental.batch(commitFirstPage)
					else
						commitFirstPage()
					end
				else
					result3 = dedupeAndTrack(result2.items)
					local clone = table.clone(pagerStore.getItems(false))
					local entry = clone[#clone]
					if entry ~= nil and entry.kind == "skeleton" then
						table.remove(clone)
					end
					for _, v8 in result3 do
						table.insert(clone, v8)
					end
					commitItems(clone)
				end
				nextCursor = result2.nextCursor

				v4 = if not flag4 and #result3 == 0 then v4 + 1 else 0
				fn4(result2.nextCursor ~= nil and v4 < 3)
				local status = pagerStore.getCount(false) == 0 and "Empty" or "Loaded"
				setStatus(status) -- inferred equivalent call
				if flag4 then
					Analytics.reportMomentsFeedState(
						status == "Loaded" and "loaded" or "empty",
						recommendationSource,
						nil
					)
				end
				if v then
					local currentItem = pagerStore.getCurrentItem(false)

					if
						FFlagMomentsModeratedMomentPage
						and currentItem ~= nil
						and currentItem.kind == "unavailableMoment"
					then
						MomentsSurfaceLoadManager.abort("unavailable")
					elseif status == "Loaded" then
						MomentsSurfaceLoadManager.primaryDataReady()
					else
						MomentsSurfaceLoadManager.abort("empty")
					end
				end
				if result2.onAccepted ~= nil then
					result2.onAccepted()
				end
				if p ~= nil or endsWithCaughtUp then
					appendTerminalPage()
				end
			elseif flag4 then
				if pendingFeedOverlay ~= nil then
					commitItems({})
					resolveInitialIndex(true) -- inferred equivalent call
				else
					pagerStore.reset()
				end
				fn3(success and "Malformed feed batch" or tostring(result))
				setStatus("Failed") -- inferred equivalent call
				Analytics.reportMomentsFeedState(
					"failed",
					recommendationSource,
					success and "malformedResponse" or "requestFailed"
				)
				if v then
					MomentsSurfaceLoadManager.abort("failed")
				end
			else
				stripTrailingSkeleton() -- inferred equivalent call

				fn5(true)
				setStatus(pagerStore.getCount(false) == 0 and "Empty" or "Loaded") -- inferred equivalent call
				Analytics.reportMomentsFeedLoadMore(
					"failed",
					recommendationSource,
					success and "malformedResponse" or "requestFailed"
				)
			end
		end)
	end

	local function loadBeyondLimit()
		if flag3 or p == nil or not signal6(false) then
			return
		end
		if not signal4(false) and #list == 0 then
			return
		end
		local items = pagerStore.getItems(false)
		local clone = table.clone(items)
		local entry = clone[#clone]
		local isEndState = entry ~= nil and entry.kind == "endState"
		if isEndState then
			table.remove(clone)
		end
		if isEndState then
			pagerStore.goToItem(#items)
		end

		v5 = countRealItems(clone) + p -- inferred equivalent call
		fn6(false)
		local flag = false
		if #list > 0 then
			for _, item in list do
				table.insert(clone, item)
			end
			table.clear(list)
			pagerStore.setItems(clone)

			appendTerminalPage()
			if signal6(false) then
				return
			end
		else
			table.insert(clone, v)
			pagerStore.setItems(clone)
			flag = true
		end
		runFetch(false, flag) -- inferred equivalent call
	end

	local function prependItem(p)
		local result = dedupeAndTrack({ p })
		if #result == 0 then
			return
		end

		pagerStore.addItemAt(1, result[1])
		if signal2(false) == "Empty" then
			setStatus("Loaded") -- inferred equivalent call
		end
	end

	local function reconcileStatusAfterRemoval()
		if pagerStore.getCount(false) == 0 and (currentStatus == "Loaded" or currentStatus == "LoadingMore") then
			setStatus("Empty") -- inferred equivalent call
		end
	end

	local function retry()
		if pendingFeedOverlay ~= nil and signal3(false) ~= nil then
			runFetch(true)
			return
		end
		runFetch(pagerStore.getCount(false) == 0)
	end

	local function dispose()
		flag3 = true
		if effect ~= nil then
			effect()
		end
		if FFlagMomentsParentTimeLimit and effect2 ~= nil then
			effect2()
		end
		if data.dispose then
			data.dispose()
		end
		pagerStore.dispose()
	end

	if FFlagMomentsParentTimeLimit and p2 ~= nil then
		local getIsLimitReached = p2.getIsLimitReached
		effect2 = Signals.createEffect(function(p)
			local isLimitReached = getIsLimitReached(p)
			if isLimitReached == lastIsLimitReached then
				return
			end
			lastIsLimitReached = isLimitReached
			if isLimitReached then
				publishStatus() -- inferred equivalent call

				if flag and currentSessionGeneration == MomentsSurfaceLoadManager.getSessionGeneration() then
					MomentsSurfaceLoadManager.abort("parentalTimeLimitReached")
				end
			else
				runFetch(true)
			end
		end)
	end

	if pendingFeedOverlay ~= nil and data.getPendingItems ~= nil then
		if data.initialMomentId ~= nil then
			fn(math.huge)
		end

		local getPendingItems = data.getPendingItems
		effect = Signals.createEffect(function(p)
			local result = pendingFeedOverlay.update(getPendingItems(p), GetDeletedMomentsStore(false).getDeletedIds(p))
			local retainedItems = getRetainedItems() -- inferred equivalent call

			for i = #retainedItems, 1, -1 do
				if isTerminalPage(retainedItems[i]) then -- inferred equivalent call
					table.remove(retainedItems, i)
				end
			end
			SignalsExperimental.batch(function()
				commitItems(retainedItems)
				table.clear(list)
				resolveInitialIndex(false) -- inferred equivalent call
				fn6(false)
				appendTerminalPage()
				publishStatus() -- inferred equivalent call
				if result and data.recommendationSource == "Trending" then
					pagerStore.goToItem(1)
				end
			end)
		end)
	end

	return {
		getInitialIndex = signal,
		isInitialMoment = isInitialMoment,
		observabilityFeedType = recommendationSource,
		pager = pagerStore,
		getStatus = signal2,
		getError = signal3,
		getHasMore = signal4,
		getLoadMoreFailed = signal5,
		getAtScrollLimit = signal6,
		getCanLoadMoreBeyondLimit = signal7,
		loadInitial = loadInitial,
		loadMore = loadMore,
		loadBeyondLimit = loadBeyondLimit,
		prependItem = prependItem,
		reconcileStatusAfterRemoval = if FFlagMomentsDeferAvatarPostsHydration then reconcileStatusAfterRemoval else nil,

		refresh = loadInitial,
		retry = retry,
		dispose = dispose,
	}
end

return createFeedStore