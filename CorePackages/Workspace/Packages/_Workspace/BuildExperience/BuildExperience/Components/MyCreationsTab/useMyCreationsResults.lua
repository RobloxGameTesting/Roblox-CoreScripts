local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local AppLifecycleObserverService = game:GetService("AppLifecycleObserverService")
local Players = game:GetService("Players")

local FIntMyCreationsSessionListPollingIntervalSeconds = require(BuildExperience.Flags.FIntMyCreationsSessionListPollingIntervalSeconds)

local FFlagBuildExperienceMyCreationsFindSessionsByUniverse = require(BuildExperience.Flags.FFlagBuildExperienceMyCreationsFindSessionsByUniverse)
local FFlagBuildWithGroups = require(BuildExperience.Flags.FFlagBuildWithGroups)
local FFlagBuildExperienceCursorSearchPages = require(BuildExperience.Flags.FFlagBuildExperienceCursorSearchPages)
local FFlagBuildExperienceSuggestedContentRating = require(BuildExperience.Flags.FFlagBuildExperienceSuggestedContentRating)
local FFlagBuildExperienceUnreadDotPolish = require(BuildExperience.Flags.FFlagBuildExperienceUnreadDotPolish)
local FFlagBuildExperienceUnreadService = require(BuildExperience.Flags.FFlagBuildExperienceUnreadService)
local FFlagBuildExperienceUnreadMetrics = require(BuildExperience.Flags.FFlagBuildExperienceUnreadMetrics)
local FFlagBuildUpdatedSearchUXForGA = require(BuildExperience.Flags.FFlagBuildUpdatedSearchUXForGA)

local unreadDotTelemetry =
	if FFlagBuildExperienceUnreadMetrics then require(BuildExperience.Telemetry.unreadDotTelemetry) else nil

local FFlagBuildExperienceStepList = require(BuildExperience.Flags.FFlagBuildExperienceStepList)

local Localization = require(parent.Localization)
local Promise = require(parent.Promise)
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local useLocalization = Localization.Hooks.useLocalization
local LocalizationRoactContext = Localization.LocalizationRoactContext
local LocalizationStrings = require(BuildExperience.LocalizationStrings)

local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local CreatorGroups = require(parent.DataHydration.CreatorGroups)
local UniverseConfiguration = require(parent.DataHydration.UniverseConfiguration)
local UniverseSearch = require(parent.DataHydration.UniverseSearch)

local v = CreatorAgentChat.FFlagBuildExperienceGameListLiveHeader and FFlagBuildExperienceStepList
local useLiveHeaderLabels = if v then require(script.Parent.useLiveHeaderLabels) else nil

local fFlagBuildExperienceGameListSaveTitle = v and CreatorAgentChat.FFlagBuildExperienceGameListSaveTitle

local PrivacyType = UniverseConfiguration.PrivacyType

local escapeRichText = require(BuildExperience.utils.escapeRichText)
local thumbForUniverseId = require(BuildExperience.utils.thumbForUniverseId)
local useActiveTabQuery = require(BuildExperience.utils.useActiveTabQuery)
local useCursorSearchPages = require(BuildExperience.utils.useCursorSearchPages)

local GetBuildExperienceRefreshStore = require(BuildExperience.Stores.GetBuildExperienceRefreshStore)
local GetCreatorAgentResumeStore = require(BuildExperience.Stores.GetCreatorAgentResumeStore)
local GetMyCreationsFilterStore = require(BuildExperience.Stores.GetMyCreationsFilterStore)
local GetSearchQueryStore = require(BuildExperience.Stores.GetSearchQueryStore)
local createSearchQueryStore = require(BuildExperience.Stores.GetSearchQueryStore.createSearchQueryStore)

local useSignalState = SignalsReact.useSignalState
local pageSize = if FFlagBuildExperienceMyCreationsFindSessionsByUniverse then 15 else 50
local v2 = {}
local v3 = { games = "All" }

local function privacyLabelForSearchItem(item, p) -- 1 equivalent call inferred from this helper
	local privacyType = UniverseConfiguration.getPrivacyTypeForAudiences(item.audiences)
	return if privacyType == PrivacyType.Public then p.live else nil
end

local function universeSearchParamsForPage(creatorTargetId: number, kind: string, pageIndex: number) -- 2 equivalent calls inferred from this helper
	return {
		creatorType = "User",
		creatorTargetId = creatorTargetId,
		surface = "CreatorHubCreations",
		isArchived = false,
		isTeamCreateEnabled = true,
		sortParam = "LastUpdated",
		sortOrder = "Desc",
		pageIndex = pageIndex,
		pageSize = pageSize,
		search = if kind ~= "" then kind else nil,
		needsAssetOptions = true,
	}
end

local function multiCreatorSearchParamsForPage(creators, kind: string, cursor: string?) -- 3 equivalent calls inferred from this helper
	return {
		creators = creators,
		surface = "Build",
		isArchived = false,
		isTeamCreateEnabled = true,
		sortParam = "LastUpdated",
		sortOrder = "Desc",
		pageSize = pageSize,
		cursor = cursor,
		search = if kind ~= "" then kind else nil,
		needsAssetOptions = true,
	}
end

local function keyForCreators(list): string?
	if list == nil then
		return nil
	end
	local texts = table.create(#list)
	for k, item in list do
		texts[k] = `{item.creatorType}:{item.creatorTargetId}`
	end
	return table.concat(texts, ",")
end

local function isCursorRequested(cursors, nextCursor: string): boolean -- 1 equivalent call inferred from this helper
	if cursors == nil then
		return false
	end
	for _, cursor in cursors do
		if cursor == nextCursor then
			return true
		end
	end
	return false
end

local function descriptionForSessionStatus(p, dict) -- 1 equivalent call inferred from this helper
	local roblox = p._meta and p._meta._roblox
	local sessionStatus = if roblox then roblox.sessionStatus else nil
	if sessionStatus == nil then
		return nil
	end
	return dict[sessionStatus]
end

local function requestHandleToPromise(more) -- 2 equivalent calls inferred from this helper
	return Promise.new(function(resolve, reject)
		task.spawn(function()
			while more.state(false).status == "pending" do
				task.wait()
			end

			local state = more.state(false)
			if state.status == "succeeded" then
				resolve(state.result)
			else
				reject(state.error)
			end
		end)
	end)
end

local function ignorePromiseRejection() end

local function getSessionUniverseId(item) -- 1 equivalent call inferred from this helper
	local roblox = item._meta and item._meta._roblox
	if roblox == nil then
		return nil
	end
	local universeId = roblox.universeId
	if typeof(universeId) ~= "number" or universeId == 0 then
		return nil
	end
	return universeId
end

local function buildLatestSessionByUniverseId(items)
	local latestSessionByUniverseId = {}
	for _, item in items do
		local sessionUniverseId = getSessionUniverseId(item) -- inferred equivalent call
		if sessionUniverseId ~= nil and latestSessionByUniverseId[sessionUniverseId] == nil then
			latestSessionByUniverseId[sessionUniverseId] = item
		end
	end
	return latestSessionByUniverseId
end

local function useUniverseSessions(p, current)
	local current2, setCurrent = React.useState({})

	local ref = React.useRef(current2)
	ref.current = current2
	local ref2 = React.useRef({})

	local ref3 = React.useRef(current)
	ref3.current = current
	local ref4 = React.useRef(true)

	React.useEffect(function()
		ref4.current = true
		return function()
			ref4.current = false
		end
	end, {})

	local callback = React.useCallback(function(flag: boolean)
		local promises = {}
		for _, v in ref3.current do
			if v.isArchived then
				continue
			end

			local id = v.id
			local entry = ref2.current[id]
			if entry ~= nil then
				table.insert(promises, entry.promise)
			elseif flag or ref.current[id] == nil then
				local handle = p.sessionFindByUniverse({
					universeId = id,
					sort = "desc",
					application = "build",
					filterByPinForBuild = true,
				})
				local state = {
					handle = handle,
					promise = nil,
				}
				ref2.current[id] = state
				local promise = requestHandleToPromise(handle):andThen(function() -- inferred equivalent call
					local entry = ref2.current[id]
					if entry == nil or entry.handle ~= handle then
						return
					end
					ref2.current[id] = nil
					if ref4.current then
						local clone = table.clone(ref.current)
						clone[id] = handle
						ref.current = clone
						setCurrent(clone)
					end
				end, function(err)
					local entry = ref2.current[id]
					if entry ~= nil and entry.handle == handle then
						ref2.current[id] = nil
					end
					return Promise.reject(err)
				end)
				state.promise = promise
				table.insert(promises, promise)
			end
		end
		return Promise.all(promises)
	end, { p })

	React.useEffect(function()
		callback(false):catch(ignorePromiseRejection)
	end, { current, callback })

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			local sessions = {}
			for _, v in current do
				local entry = current2[v.id]
				local state = if entry ~= nil then entry.state(p) else nil
				if state ~= nil and state.status == "succeeded" and state.result ~= nil then
					local sessions2 = state.result.sessions
					local session = if typeof(sessions2) == "table" then sessions2[1] else nil
					if session ~= nil then
						table.insert(sessions, session)
					end
				end
			end
			return sessions
		end)
	end, { current, current2 })
	local entries = useSignalState(computed)
	local refresh = React.useCallback(function()
		return callback(true)
	end, { callback })

	return {
		entries = entries,
		refresh = refresh,
	}
end

local function markUnreadRows(list, entries, universeId: number?)
	local entriesByUniverseId = {}
	for _, entry in entries do
		entriesByUniverseId[entry.universeId] = entry
	end
	local clones = table.create(#list)
	for k, item in list do
		local entry = entriesByUniverseId[tostring(item.universeId)]
		local clone = table.clone(item)
		clone.hasUnseenAttention = entry ~= nil and CreatorAgentChat.unreadGameDots.showsDot(
			entry,
			item.universeId == universeId,
			FFlagBuildExperienceSuggestedContentRating
		)
		if FFlagBuildExperienceSuggestedContentRating then
			clone.hasPublishAttention = entry ~= nil and CreatorAgentChat.unreadGameDots.hasRating(entry)
		end
		clones[k] = clone
	end
	return clones
end

local function buildUniverseItems(items, items2, p, p2, callback)
	local latestSessionByUniverseId = buildLatestSessionByUniverseId(items2)
	local universeItems = {}
	for _, item in items do
		if item.isArchived then
			continue
		end

		local id = item.id
		local entry = latestSessionByUniverseId[id]

		local roblox = if v and entry and entry._meta then entry._meta._roblox else nil

		local name = item.name

		local experienceName
		if typeof(name) == "string" and name ~= "" then
			experienceName = name
		else
			experienceName = callback(id)
		end

		table.insert(universeItems, {
			sessionId = if entry then entry.sessionId else nil,
			universeId = id,
			placeId = item.rootPlaceId,
			experienceName = experienceName,
			creatorName =
				if typeof(item.creatorName) == "string" and item.creatorName ~= "" then item.creatorName else nil,

			description = if entry then descriptionForSessionStatus(entry, p) else nil, -- inferred equivalent call
			sessionStatus = if roblox then roblox.sessionStatus else nil,
			sessionStatusUpdatedAt = if roblox then roblox.sessionStatusUpdatedAt else nil,
			lastSaveTitle = if fFlagBuildExperienceGameListSaveTitle and roblox and typeof(roblox.lastSaveTitle) == "string" and roblox.lastSaveTitle ~= ""
				then roblox.lastSaveTitle
				else nil,

			visibilityLabel = privacyLabelForSearchItem(item, p2), -- inferred equivalent call
			gameIcon = thumbForUniverseId(id),
			isGroupGame = if FFlagBuildWithGroups then item.creatorType == "Group" else nil,
		})
	end
	return universeItems
end

local function useUniverseSearchList(
	searchStore,
	userId: number,
	query: string,
	isFocused: boolean,
	signalState,
	p,
	p2,
	callback,
	creatorAgentChatStore,
	buildCreators
)
	local ref = React.useRef({})
	local ref2 = React.useRef(query)
	ref2.current = query
	local creators = if FFlagBuildWithGroups then buildCreators.creators else nil
	local v = if FFlagBuildWithGroups then keyForCreators(creators) else nil
	local ref3 = if FFlagBuildWithGroups then React.useRef(creators) else nil
	if FFlagBuildWithGroups then
		ref3.current = creators
	end
	local state, setState = React.useState({
		query = query,
		pageIndexes = { 0 },
		creators = creators,
		cursors = if FFlagBuildWithGroups then {} else nil,
	})

	local searches = React.useMemo(function()
		local searches = {}
		if FFlagBuildWithGroups then
			local creators = state.creators
			if creators ~= nil then
				local cursors = state.cursors or {}
				for _, pageIndex in state.pageIndexes do
					local result = multiCreatorSearchParamsForPage(creators, state.query, cursors[pageIndex]) -- inferred equivalent call
					local search = searchStore.getSearch(result)
					table.insert(searches, search)
				end
			end
		else
			for _, pageIndex in state.pageIndexes do
				local search = searchStore.getSearch(universeSearchParamsForPage(userId, state.query, pageIndex)) -- inferred equivalent call
				table.insert(searches, search)
			end
		end
		return searches
	end, { state, searchStore, userId })

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			local items = {}
			local idSet = {}
			local foundData
			local totalResults
			local sum = 0
			local count = 0
			local status = "NotReady"
			local status2 = "NotReady"

			for k, search in searches do
				local data = search.data(p)
				status = search.status(p)
				if k == 1 then
					status2 = status
				end
				if data == nil then
					continue
				end

				foundData = data
				totalResults = data.totalResults or data.totalHits or totalResults
				local data2 = data.data or v2
				sum += #data2
				count = 0
				for _, item in data2 do
					if not idSet[item.id] then
						idSet[item.id] = true
						count += 1
						table.insert(items, item)
					end
				end
			end

			local nextPageIndex
			local nextCursor
			local failedPageIndex
			if FFlagBuildWithGroups then
				if status == "Ready" and foundData ~= nil then
					local nextCursor2 = foundData.nextCursor

					if
						nextCursor2 ~= nil
						and nextCursor2 ~= ""
						and count > 0
						and not isCursorRequested(state.cursors, nextCursor2) -- inferred equivalent call
					then
						nextPageIndex = #state.pageIndexes
						nextCursor = nextCursor2
					end
				elseif status == "Failed" and #searches > 1 then
					failedPageIndex = state.pageIndexes[#state.pageIndexes]
				end
			elseif status == "Ready" and foundData ~= nil then
				local nextResultIndex = foundData.nextResultIndex
				if nextResultIndex ~= nil then
					nextPageIndex = nextResultIndex / pageSize
				elseif totalResults ~= nil and totalResults > sum then
					local pageIndex = state.pageIndexes[#state.pageIndexes]
					nextPageIndex = pageIndex + 1
				end
				if nextPageIndex ~= nil and (nextPageIndex < 0 or table.find(state.pageIndexes, nextPageIndex)) then
					nextPageIndex = nil
				end
			elseif status == "Failed" and #searches > 1 then
				failedPageIndex = state.pageIndexes[#state.pageIndexes]
			end

			return {
				items = items,
				status = status2,
				nextPageIndex = nextPageIndex,
				nextCursor = nextCursor,
				failedPageIndex = failedPageIndex,
				isLoadingMore = #searches > 1 and status == "NotReady",
			}
		end)
	end, { state.pageIndexes, state.cursors, searches })
	local signalState2 = useSignalState(computed)

	local universeSessions = if FFlagBuildExperienceMyCreationsFindSessionsByUniverse
		then useUniverseSessions(creatorAgentChatStore, signalState2.items)
		else nil

	local callback2 = React.useCallback(
		function(p: string, pageIndex: number, flag: boolean?, value: string?, p3)
			local text = if FFlagBuildWithGroups
				then ("%*\0%*\0%*\0%*"):format(pageIndex, p, value or "", keyForCreators(p3) or "")
				else ("%*\0%*"):format(pageIndex, p)
			if flag then
				ref.current[text] = nil
			end
			local entry = ref.current[text]
			if entry ~= nil then
				return entry
			end

			local v
			if FFlagBuildWithGroups then
				v = multiCreatorSearchParamsForPage(p3, p, value) -- inferred equivalent call
			else
				v = universeSearchParamsForPage(userId, p, pageIndex) -- inferred equivalent call
			end

			local result
			result = searchStore.refreshSearch(v):finally(function()
				if ref.current[text] == result then
					ref.current[text] = nil
				end
			end)
			ref.current[text] = result
			return result
		end,
		{ searchStore, userId }
	)

	local refresh = React.useCallback(function(p: string?)
		local query = p or ref2.current
		if FFlagBuildWithGroups then
			local current = ref3.current
			setState({
				query = query,
				pageIndexes = { 0 },
				creators = current,
				cursors = {},
			})
			if current == nil then
				return Promise.resolve()
			end
			return callback2(query, 0, nil, nil, current)
		end
		setState({
			query = query,
			pageIndexes = { 0 },
		})
		return callback2(query, 0)
	end, { callback2 })

	React.useEffect(function()
		if not isFocused then
			return
		end
		local v4 = FFlagBuildWithGroups and keyForCreators(state.creators) ~= v
		if state.query ~= query or v4 then
			refresh(query):catch(ignorePromiseRejection)
		end
	end, { v, query, isFocused, refresh, state.creators, state.query })

	local loadMore = React.useCallback(function()
		local failedPageIndex = signalState2.failedPageIndex or signalState2.nextPageIndex
		local query = state.query
		if signalState2.isLoadingMore or failedPageIndex == nil or ref2.current ~= query then
			return
		end
		if FFlagBuildWithGroups then
			local creators = state.creators
			if creators == nil or keyForCreators(creators) ~= keyForCreators(ref3.current) then
				return
			end
			local hasFailedPageIndex = signalState2.failedPageIndex ~= nil
			local cursor =
				if hasFailedPageIndex then (state.cursors or {})[failedPageIndex] else signalState2.nextCursor
			if not hasFailedPageIndex then
				setState(function(data)
					if
						data.query ~= query
						or data.creators ~= creators
						or table.find(data.pageIndexes, failedPageIndex)
					then
						return data
					end
					local clone = table.clone(data.pageIndexes)
					table.insert(clone, failedPageIndex)
					local clone2 = table.clone(data.cursors or {})
					clone2[failedPageIndex] = cursor
					return {
						query = data.query,
						pageIndexes = clone,
						creators = data.creators,
						cursors = clone2,
					}
				end)
			end
			callback2(query, failedPageIndex, hasFailedPageIndex, cursor, creators):catch(ignorePromiseRejection)
		else
			if signalState2.failedPageIndex == nil then
				setState(function(p)
					if p.query ~= query or table.find(p.pageIndexes, failedPageIndex) then
						return p
					end
					local clone = table.clone(p.pageIndexes)
					table.insert(clone, failedPageIndex)
					return {
						query = p.query,
						pageIndexes = clone,
					}
				end)
			end
			callback2(query, failedPageIndex, signalState2.failedPageIndex ~= nil):catch(ignorePromiseRejection)
		end
	end, { signalState2, callback2, state.creators, state.cursors, state.query })

	local universeItems = React.useMemo(
		function()
			return buildUniverseItems(
				signalState2.items,
				if FFlagBuildExperienceMyCreationsFindSessionsByUniverse then universeSessions.entries else signalState,
				p,
				p2,
				callback
			)
		end,
		{
			p,
			signalState2.items,
			if FFlagBuildExperienceMyCreationsFindSessionsByUniverse then universeSessions.entries else signalState,

			p2,
			callback,
		}
	)

	return {
		items = universeItems,
		status =
			if FFlagBuildWithGroups and buildCreators.creators == nil then buildCreators.status else signalState2.status,
		sourceItemCount = #signalState2.items,
		failedLoadMore = signalState2.failedPageIndex ~= nil,
		isLoadingMore = signalState2.isLoadingMore,
		query = state.query,
		refresh = refresh,
		refreshSessions =
			if FFlagBuildExperienceMyCreationsFindSessionsByUniverse then universeSessions.refresh else nil,

		loadMore = loadMore,
	}
end

local function useUniverseListItems(items, signalState, p, p2, callback, creatorAgentChatStore)
	local universeSessions
	if FFlagBuildExperienceMyCreationsFindSessionsByUniverse then
		universeSessions = useUniverseSessions(creatorAgentChatStore, items)
	end

	local items2 =
		if FFlagBuildExperienceMyCreationsFindSessionsByUniverse then universeSessions.entries else signalState

	local universeItems = React.useMemo(function()
		return buildUniverseItems(items, items2, p, p2, callback)
	end, { p, items2, items, p2, callback })

	return {
		items = universeItems,
		refreshSessions =
			if FFlagBuildExperienceMyCreationsFindSessionsByUniverse then universeSessions.refresh else nil,
	}
end

local function useCreatorSearchList(
	searchStore,
	current: string,
	isFocused: boolean,
	signalState,
	p,
	p2,
	callback,
	creatorAgentChatStore,
	buildCreators
)
	local creators = buildCreators.creators
	local keyForCreators2 = keyForCreators(creators)

	local ref = React.useRef(current)
	if isFocused then
		ref.current = current
	end
	local refCurrent = ref.current

	local sources = React.useMemo(function()
		if creators == nil then
			return nil
		end
		return {
			{
				key = ("%*\0%*"):format(refCurrent, keyForCreators2),
				params = multiCreatorSearchParamsForPage(creators, refCurrent), -- inferred equivalent call
			},
		}
	end, { refCurrent, creators, keyForCreators2 })

	local cursorSearchPages = useCursorSearchPages({
		searchStore = searchStore,
		sources = sources,
	})

	local universeListItems = useUniverseListItems(
		cursorSearchPages.items,
		signalState,
		p,
		p2,
		callback,
		creatorAgentChatStore
	)

	return {
		items = universeListItems.items,
		status = if creators == nil then buildCreators.status else cursorSearchPages.status,
		sourceItemCount = #cursorSearchPages.items,
		failedLoadMore = cursorSearchPages.failedLoadMore,
		isLoadingMore = cursorSearchPages.isLoadingMore,
		query = refCurrent,
		refresh = cursorSearchPages.refresh,
		refreshSessions = universeListItems.refreshSessions,
		loadMore = cursorSearchPages.loadMore,
	}
end

local function useBuildCreators(creatorGroupsStore, creatorTargetId: number, filter)
	local fetchGroups = React.useMemo(function()
		return (creatorGroupsStore.getAndFetchGroups("Build"))
	end, { creatorGroupsStore })
	local signalState = useSignalState(fetchGroups.data)
	local signalState2 = useSignalState(fetchGroups.status)
	local games = filter.games
	local groupId = filter.groupId

	return React.useMemo(function()
		local v = { creatorType = "User", creatorTargetId = creatorTargetId }
		if games == "MyGames" then
			return {
				creators = { v },
				status = "Ready",
			}
		elseif games == "SharedGames" then
			local v4 = { creatorType = "Team", creatorTargetId = creatorTargetId }
			return {
				creators = { v4 },
				status = "Ready",
			}
		end
		if signalState == nil then
			return {
				creators = nil,
				status = signalState2 == "Failed" and "Failed" or "NotReady",
			}
		end

		if games == "GroupGames" and groupId ~= nil then
			for _, group in signalState.groups do
				if group.id == groupId then
					local v4 = { creatorType = "Group", creatorTargetId = group.id }
					return {
						creators = { v4 },
						status = "Ready",
					}
				end
			end
		end
		if games == "GroupGames" and #signalState.groups == 0 then
			return {
				creators = nil,
				status = "Ready",
			}
		end
		local creators = if games == "GroupGames" then {} else { v }
		for _, group in signalState.groups do
			table.insert(creators, { creatorType = "Group", creatorTargetId = group.id })
		end
		return {
			creators = creators,
			status = "Ready",
		}
	end, { games, groupId, signalState, signalState2, creatorTargetId })
end

local function useMyCreationsResults(data)
	local localization = useLocalization({
		building = LocalizationStrings.MY_CREATIONS_BUILDING,
		inputNeeded = LocalizationStrings.MY_CREATIONS_INPUT_NEEDED,
		loadError = LocalizationStrings.MY_CREATIONS_LOAD_ERROR,
		live = LocalizationStrings.MY_CREATIONS_LIVE,
		private = LocalizationStrings.MY_CREATIONS_PRIVATE,
		public = LocalizationStrings.MY_CREATIONS_PUBLIC,
		publiclyUnavailable = LocalizationStrings.MY_CREATIONS_PUBLICLY_UNAVAILABLE,
		ready = LocalizationStrings.MY_CREATIONS_READY,
		restricted = LocalizationStrings.MY_CREATIONS_RESTRICTED,
	})
	local localizationRoact = React.useContext(LocalizationRoactContext)
	local entry = localization[Localization.RobloxLocaleIdKey]
	local callback = React.useCallback(function(p: number)
		return localizationRoact:Format(LocalizationStrings.MY_CREATIONS_UNIVERSE_NAME, {
			UNIVERSE_ID = p,
		})
	end, { localizationRoact, entry })
	local loadError = localization.loadError
	local result = React.useMemo(
		function()
			return {
				waiting_on_client = localization.inputNeeded,
				idle = localization.ready,
				working = localization.building,
			}
		end,
		{
			localization.inputNeeded,
			localization.ready,
			localization.building,
		}
	)

	local result2 = React.useMemo(
		function()
			return {
				live = localization.live,
				private = localization.private,
				public = localization.public,
				publiclyUnavailable = localization.publiclyUnavailable,
				restricted = localization.restricted,
			}
		end,
		{
			localization.live,
			localization.private,
			localization.public,
			localization.publiclyUnavailable,
			localization.restricted,
		}
	)

	local creatorAgentChatStore = data.creatorAgentChatStore or CreatorAgentChat.getCreatorAgentChatStore()

	local unreadStore =
		if FFlagBuildExperienceUnreadService then data.unreadStore or CreatorAgentChat.getUnreadStore(false) else nil

	local searchStore = data.searchStore
	if searchStore == nil then
		searchStore = UniverseSearch.getUniverseSearchStore()
	end
	local searchQueryStore = data.searchQueryStore or GetSearchQueryStore()
	local buildExperienceRefreshStore = GetBuildExperienceRefreshStore()
	local appLifecycleObserverService = data.appLifecycleObserverService or AppLifecycleObserverService
	local isFocused = data.isFocused ~= false
	local hasCompletedFocusedRefresh, setHasCompletedFocusedRefresh = React.useState(false)

	local query
	if FFlagBuildUpdatedSearchUXForGA then
		query = useActiveTabQuery(searchQueryStore, data.isActiveTab ~= false)
	else
		query = searchQueryStore.useDebouncedQuery()
	end
	local current = useSignalState(buildExperienceRefreshStore.getRefreshTick)

	local ref = if FFlagBuildExperienceMyCreationsFindSessionsByUniverse then React.useRef(current) else nil

	local ref2 = if FFlagBuildExperienceMyCreationsFindSessionsByUniverse then React.useRef(isFocused) else nil

	local sessionListStore = creatorAgentChatStore.getSessionListStore()
	local signalState = useSignalState(sessionListStore.getSessions)
	local signalState2 = useSignalState(sessionListStore.getNextPageToken)
	local signalState3 = useSignalState(sessionListStore.getStatus)
	local signalState4 = useSignalState(sessionListStore.getLoadMoreStatus)
	local sessionListStatus = signalState3 == "pending" and "NotReady"
		or signalState3 == "succeeded" and "Ready"
		or "Failed"

	local userId = data.userId or (if Players.LocalPlayer then Players.LocalPlayer.UserId else 0)

	local creatorGroupsStore =
		if FFlagBuildWithGroups then data.creatorGroupsStore or CreatorGroups.getCreatorGroupsStore() else nil

	local buildCreators
	if FFlagBuildWithGroups then
		buildCreators = useBuildCreators(creatorGroupsStore, userId, data.filter or v3)
	end

	local searchList = if FFlagBuildExperienceCursorSearchPages
		then useCreatorSearchList(
			searchStore,
			query,
			isFocused,
			signalState,
			result,
			result2,
			callback,
			if FFlagBuildExperienceMyCreationsFindSessionsByUniverse then creatorAgentChatStore else nil,
			buildCreators
		)
		else useUniverseSearchList(
			searchStore,
			userId,
			query,
			isFocused,
			signalState,
			result,
			result2,
			callback,
			if FFlagBuildExperienceMyCreationsFindSessionsByUniverse then creatorAgentChatStore else nil,
			buildCreators
		)

	local refresh = searchList.refresh

	local refreshSessions
	if FFlagBuildExperienceMyCreationsFindSessionsByUniverse then
		refreshSessions = searchList.refreshSessions
	end

	local ref3 = if FFlagBuildExperienceMyCreationsFindSessionsByUniverse then React.useRef(refreshSessions) else nil

	if FFlagBuildExperienceMyCreationsFindSessionsByUniverse then
		ref3.current = refreshSessions
	end

	local refresh2 = React.useCallback(function()
		local handleToPromise = requestHandleToPromise(sessionListStore.refresh()) -- inferred equivalent call
		if FFlagBuildWithGroups then
			creatorGroupsStore.fetchGroups("Build")
		end
		if FFlagBuildExperienceUnreadService then
			unreadStore.refreshCategory("game", "PullToRefresh")
			unreadStore.refreshSummary("PullToRefresh")
		end
		if FFlagBuildExperienceMyCreationsFindSessionsByUniverse then
			return Promise.all({
				refresh(),
				handleToPromise,
				ref3.current():catch(ignorePromiseRejection),
			})
		end
		return Promise.all({
			refresh(),
			handleToPromise,
		})
	end, { creatorGroupsStore, refresh, sessionListStore, unreadStore or false })

	React.useEffect(
		function()
			local onUnhideConnection = appLifecycleObserverService.OnUnhide:Connect(function()
				if isFocused then
					refresh():catch(ignorePromiseRejection)
					if FFlagBuildExperienceMyCreationsFindSessionsByUniverse then
						ref3.current():catch(ignorePromiseRejection)
					end
					sessionListStore.refresh()
					if FFlagBuildExperienceUnreadService then
						unreadStore.refreshCategory("game", "Foreground")
						unreadStore.refreshSummary("Foreground")
					end
				end
			end)

			return function()
				onUnhideConnection:Disconnect()
			end
		end,
		{
			appLifecycleObserverService,
			isFocused,
			refresh,
			sessionListStore,
			unreadStore or false,
		}
	)

	React.useEffect(function()
		local v = false
		if FFlagBuildExperienceMyCreationsFindSessionsByUniverse then
			v = ref.current ~= current or isFocused and not ref2.current
			ref.current = current
			ref2.current = isFocused
		end
		if not isFocused then
			setHasCompletedFocusedRefresh(false)
			return
		end

		setHasCompletedFocusedRefresh(false)
		refresh():catch(ignorePromiseRejection)
		if FFlagBuildExperienceMyCreationsFindSessionsByUniverse and v then
			ref3.current():catch(ignorePromiseRejection)
		end
		local result = sessionListStore.refresh()
		return Signals.createEffect(function(p)
			if result.state(p).status == "succeeded" then
				setHasCompletedFocusedRefresh(true)
			end
		end)
	end, { isFocused, current, refresh, sessionListStore })

	local pollingIntervalSeconds = math.max(
		0,
		data.pollingIntervalSeconds or FIntMyCreationsSessionListPollingIntervalSeconds
	)
	React.useEffect(function()
		if not isFocused or pollingIntervalSeconds == 0 then
			return
		end

		local flag = false
		local function scheduleNextPoll() -- 1 equivalent call inferred from this helper
			task.delay(pollingIntervalSeconds, function()
				if flag then
					return
				end
				if FFlagBuildExperienceMyCreationsFindSessionsByUniverse then
					ref3.current():catch(ignorePromiseRejection)
				end
				sessionListStore.refresh()

				if FFlagBuildExperienceUnreadService and FFlagBuildExperienceSuggestedContentRating then
					local data = unreadStore.getSummary().data(false)
					if CreatorAgentChat.unreadGameDots.hasReasons(data) then
						unreadStore.refreshCategory("game", "Poll")
						unreadStore.refreshSummary("Poll")
					end
				end
				scheduleNextPoll()
			end)
		end
		scheduleNextPoll() -- inferred equivalent call

		return function()
			flag = true
		end
	end, { isFocused, pollingIntervalSeconds, sessionListStore, unreadStore or false })

	local displayedItems = searchList.items
	local items = searchList.items
	local acknowledgeGame
	if FFlagBuildExperienceUnreadService then
		local activeTarget = GetCreatorAgentResumeStore().useActiveTarget()
		local category = unreadStore.getCategory("game")
		local signalState5 = useSignalState(category.data)
		local signalState6 = useSignalState(category.status)
		React.useEffect(function()
			if isFocused then
				unreadStore.refreshCategory("game", "Focus")
				unreadStore.refreshSummary("Focus")
			end
		end, { unreadStore, isFocused })
		local universeId = if activeTarget ~= nil then activeTarget.universeId else nil
		local result3 = React.useMemo(function()
			local entries = if signalState6 == "Ready" and signalState5 ~= nil then signalState5.entries else {}
			return markUnreadRows(searchList.items, entries, universeId)
		end, { searchList.items, signalState5, signalState6, universeId or false })
		displayedItems = result3
		items = result3
		if FFlagBuildExperienceUnreadMetrics then
			local isActiveTab = isFocused and data.isActiveTab ~= false
			React.useEffect(function()
				if not isActiveTab then
					return
				end

				local reasonsByUniverseId = unreadDotTelemetry.reasonsByUniverseId(if signalState5 ~= nil then signalState5.entries else nil)
				for _, v in result3 do
					local universeId = tostring(v.universeId)
					if v.hasUnseenAttention == true then
						unreadDotTelemetry.reportUnreadDotShown(
							"GameRow",
							"Game",
							universeId,
							reasonsByUniverseId[universeId],
							if FFlagBuildExperienceUnreadDotPolish then {
								placeId = v.placeId,
								conversationId = v.sessionId,
							} else nil
						)
					else
						unreadDotTelemetry.forgetDot("GameRow", universeId)
					end
				end
			end, { result3, isActiveTab })
		end
		acknowledgeGame = React.useCallback(function(universeId: number)
			unreadStore.acknowledge({ kind = "game", universeId = tostring(universeId), event = "openGame" })
		end, { unreadStore })
	end
	if v then
		local v4 = items

		local result3 = React.useMemo(function()
			local result = {}
			for _, v in v4 do
				if v.sessionId ~= nil then
					table.insert(result, {
						sessionId = v.sessionId,
						sessionStatus = v.sessionStatus,
						sessionStatusUpdatedAt = v.sessionStatusUpdatedAt,
					})
				end
			end
			return result
		end, { v4 })

		local liveHeaderLabels = useLiveHeaderLabels(
			creatorAgentChatStore,
			result3,
			isFocused and data.isActiveTab ~= false
		)

		local result4 = React.useMemo(function()
			local result = {}
			for k, v in v4 do
				local liveHeaderLabel = if v.sessionId ~= nil then liveHeaderLabels[v.sessionId] else nil
				if liveHeaderLabel ~= nil then
					local clone = table.clone(v)

					clone.description = escapeRichText(liveHeaderLabel)
					result[k] = clone
				else
					result[k] = v
				end
			end
			return result
		end, { v4, liveHeaderLabels })
		displayedItems = result4
		items = result4
		if fFlagBuildExperienceGameListSaveTitle then
			local result5 = React.useMemo(function()
				local result = {}

				for k, v in result4 do
					local lastSaveTitle
					if v.sessionId ~= nil and liveHeaderLabels[v.sessionId] == nil and v.sessionStatus == "idle" then
						lastSaveTitle = v.lastSaveTitle
					end
					if lastSaveTitle ~= nil then
						local clone = table.clone(v)

						clone.description = escapeRichText(lastSaveTitle)
						result[k] = clone
					else
						result[k] = v
					end
				end
				return result
			end, { result4, liveHeaderLabels })
			displayedItems = result5
			items = result5
		end
	end

	local status = searchList.status
	local sourceItemCount = searchList.sourceItemCount
	local isReady = status == "Ready" or sourceItemCount > 0
	local isPending = signalState4 == "pending"
	local failedLoadMore = searchList.failedLoadMore
	local isLoadingMore = searchList.isLoadingMore

	local callback2 = React.useCallback(function()
		local more = sessionListStore.loadMore()
		if more == nil then
			return Promise.resolve()
		end
		return requestHandleToPromise(more)
	end, { isPending, signalState2, sessionListStatus, sessionListStore })

	local loadMore = searchList.loadMore

	local loadMoreIfNeeded = React.useCallback(
		function(scrollingFrame)
			local y = scrollingFrame.AbsoluteCanvasSize.Y
			if scrollingFrame.CanvasPosition.Y <= 0 or y <= 0 or scrollingFrame.AbsoluteWindowSize.Y <= 0 then
				return
			end

			local y2 = math.max(0, y - scrollingFrame.AbsoluteWindowSize.Y - 250)
			if y2 < scrollingFrame.CanvasPosition.Y then
				loadMore()
				if signalState2 ~= nil and not isPending and sessionListStatus == "Ready" then
					callback2()
				end
			end
		end,
		{
			isPending,
			callback2,
			loadMore,
			signalState2,
			sessionListStatus,
		}
	)

	local searchListQuery = searchList.query
	return {
		displayedItems = displayedItems,
		items = items,
		listStatus = status,
		hasDisplayedResult = isReady,
		hasPendingSummary = false,
		isSettledNoResults = searchListQuery == query and isReady and #items == 0,
		query = searchListQuery,
		sourceItemCount = sourceItemCount,
		sessionCount = #signalState,
		sessionListStatus = sessionListStatus,
		hasCompletedFocusedRefresh = hasCompletedFocusedRefresh,
		loadError = loadError,
		refresh = refresh2,
		loadMoreIfNeeded = loadMoreIfNeeded,
		failedLoadMore = failedLoadMore,
		retryLoadMore = loadMore,
		isLoadingMore = isLoadingMore,
		acknowledgeGame = acknowledgeGame,
	}
end

return useMyCreationsResults