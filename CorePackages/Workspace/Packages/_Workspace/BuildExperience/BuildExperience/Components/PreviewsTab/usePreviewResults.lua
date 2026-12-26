local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Players = game:GetService("Players")

local DataHydration = require(parent.DataHydration)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local CreatorGroups = require(parent.DataHydration.CreatorGroups)
local UniverseSearch = require(parent.DataHydration.UniverseSearch)

local FFlagBuildUpdatedSearchUXForGA = require(BuildExperience.Flags.FFlagBuildUpdatedSearchUXForGA)
local GamesFilter = require(BuildExperience.Stores.GetMyCreationsFilterStore.GamesFilter)
local GetMyCreationsFilterStore = require(BuildExperience.Stores.GetMyCreationsFilterStore)
local GetSearchQueryStore = require(BuildExperience.Stores.GetSearchQueryStore)
local createSearchQueryStore = require(BuildExperience.Stores.GetSearchQueryStore.createSearchQueryStore)
local thumbForUniverseId = require(BuildExperience.utils.thumbForUniverseId)
local useActiveTabQuery = require(BuildExperience.utils.useActiveTabQuery)
local useCursorSearchPages = require(BuildExperience.utils.useCursorSearchPages)

local DataStatus = DataHydration.DataStatus
local useSignalState = SignalsReact.useSignalState

local v = { games = GamesFilter.All }
local previewGroups = {}
local v2 = {}

local function toPreviewItem(data)
	return {
		universeId = data.id,
		experienceName = data.name or "",
		creatorName = if typeof(data.creatorName) == "string" and data.creatorName ~= "" then data.creatorName else nil,
		gameIcon = thumbForUniverseId(data.id),
		isGroupGame = data.creatorType == "Group",
	}
end

local function createSource(creators, activeTabQuery: string)
	local texts = table.create(#creators)
	for k, creator in creators do
		texts[k] = `{creator.creatorType}:{creator.creatorTargetId}`
	end
	local text = table.concat(texts, ",")

	return {
		key = if FFlagBuildUpdatedSearchUXForGA then ("%*\0%*"):format(activeTabQuery, text) else text,
		params = {
			creators = creators,
			surface = "BuildPreview",
			isArchived = false,
			sortParam = "LastUpdated",
			sortOrder = "Desc",
			pageSize = 15,
			search = if FFlagBuildUpdatedSearchUXForGA and activeTabQuery ~= "" then activeTabQuery else nil,
		},
	}
end

local function ignorePromiseRejection() end

local function usePreviewSources(creatorGroupsStore, creatorTargetId: number, filter, activeTabQuery: string)
	local fetchGroups = React.useMemo(function()
		return (creatorGroupsStore.getAndFetchGroups("BuildPreview"))
	end, { creatorGroupsStore })

	local signalState = useSignalState(fetchGroups.data)
	local signalState2 = useSignalState(fetchGroups.status)

	local games = filter.games
	local groupId = filter.groupId

	local result = React.useMemo(
		function()
			if signalState == nil and games ~= GamesFilter.SharedGames then
				return {
					sources = nil,
					previewGroups = previewGroups,
					status = if signalState2 == DataStatus.Failed then DataStatus.Failed else DataStatus.NotReady,
				}
			end

			local previewGroups2 = if signalState ~= nil then signalState.groups else previewGroups

			local v = false
			for _, previewGroup in previewGroups2 do
				v = v or previewGroup.id == groupId
			end

			local sources = {}
			if games ~= GamesFilter.SharedGames then
				local list = {}
				for _, previewGroup in previewGroups2 do
					if not v or games ~= GamesFilter.GroupGames or previewGroup.id == groupId then
						table.insert(list, {
							creatorType = "Group",
							creatorTargetId = previewGroup.id,
						})
					end
				end

				if #list > 0 then
					table.insert(
						sources,
						createSource(list, if FFlagBuildUpdatedSearchUXForGA then activeTabQuery else nil)
					)
				end
			end

			if games ~= GamesFilter.GroupGames then
				table.insert(sources, createSource({
					{
						creatorType = "Team",
						creatorTargetId = creatorTargetId,
					},
				}, if FFlagBuildUpdatedSearchUXForGA then activeTabQuery else nil))
			end

			return {
				sources = sources,
				previewGroups = previewGroups2,
				status = DataStatus.Ready,
			}
		end,
		{
			games,
			groupId,
			signalState,
			signalState2,
			creatorTargetId,
			if FFlagBuildUpdatedSearchUXForGA then activeTabQuery else nil,
		}
	)

	return result
end

local function usePreviewResults(data)
	local searchStore = data.searchStore or UniverseSearch.getUniverseSearchStore()
	local creatorGroupsStore = data.creatorGroupsStore or CreatorGroups.getCreatorGroupsStore()
	local userId = data.userId or (if Players.LocalPlayer then Players.LocalPlayer.UserId else 0)
	local isFocused = data.isFocused ~= false

	local activeTabQuery
	if FFlagBuildUpdatedSearchUXForGA then
		activeTabQuery = useActiveTabQuery(
			data.searchQueryStore or GetSearchQueryStore(),
			isFocused and data.isActiveTab ~= false
		)
	end

	local filter = data.filter or v
	local previewSources = usePreviewSources(
		creatorGroupsStore,
		userId,
		filter,
		if FFlagBuildUpdatedSearchUXForGA then activeTabQuery else nil
	)
	local cursorSearchPages = useCursorSearchPages({
		searchStore = searchStore,
		sources = previewSources.sources,
	})

	local refresh = cursorSearchPages.refresh
	local games = filter.games
	local refresh2 = React.useCallback(function()
		if games ~= GamesFilter.SharedGames then
			creatorGroupsStore.fetchGroups("BuildPreview")
		end
		return refresh()
	end, { creatorGroupsStore, games, refresh })

	local ref = React.useRef(false)
	React.useEffect(function()
		local current = ref.current
		ref.current = isFocused
		if isFocused and not current then
			refresh2():catch(ignorePromiseRejection)
		end
	end, { isFocused, refresh2 })

	local items = React.useMemo(function()
		if #cursorSearchPages.items == 0 then
			return v2
		end

		local previewItems = table.create(#cursorSearchPages.items)
		for _, item in cursorSearchPages.items do
			table.insert(previewItems, toPreviewItem(item))
		end
		return previewItems
	end, { cursorSearchPages.items })

	return {
		items = items,
		status = if previewSources.sources == nil then previewSources.status else cursorSearchPages.status,
		query = if FFlagBuildUpdatedSearchUXForGA then activeTabQuery else nil,
		hasPreviews = #items > 0,
		previewGroups = previewSources.previewGroups,
		isLoadingMore = cursorSearchPages.isLoadingMore,
		failedLoadMore = cursorSearchPages.failedLoadMore,
		refresh = refresh2,
		loadMore = cursorSearchPages.loadMore,
	}
end

return usePreviewResults