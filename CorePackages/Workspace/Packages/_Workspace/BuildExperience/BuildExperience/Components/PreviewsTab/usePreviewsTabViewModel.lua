local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local GameDetail = require(parent.GameDetail)
local Localization = require(parent.Localization)
local Navigation = require(parent.Navigation)
local React = require(parent.React)
local useStore = require(parent.RoactUtils).Hooks.RoactRodux.useStore
local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)

local descriptionWithGroupIcon = require(BuildExperience.utils.descriptionWithGroupIcon)
local FFlagBuildExperienceSuggestedContentRating = require(BuildExperience.Flags.FFlagBuildExperienceSuggestedContentRating)
local FFlagBuildExperienceUnreadDotPolish = require(BuildExperience.Flags.FFlagBuildExperienceUnreadDotPolish)
local FFlagBuildExperienceUnreadService = require(BuildExperience.Flags.FFlagBuildExperienceUnreadService)
local FFlagBuildUpdatedSearchUXForGA = require(BuildExperience.Flags.FFlagBuildUpdatedSearchUXForGA)
local getGameDetailsNavigation = require(BuildExperience.utils.getGameDetailsNavigation)
local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local PreviewsTabView = require(script.Parent.PreviewsTabView)
local sendBuildExperienceEvent = require(BuildExperience.Telemetry.sendBuildExperienceEvent)
local usePreviewResults = require(script.Parent.usePreviewResults)

local OpenGameDetails = GameDetail.OpenGameDetails
local getRootNavigation = Navigation.getRootNavigation
local useLocalization = Localization.Hooks.useLocalization
local useNavigation = Navigation.useNavigation

local function acknowledgePlaytestOpen(unreadStore, universeId: number) -- 1 equivalent call inferred from this helper
	unreadStore.acknowledge({
		kind = "playtest",
		event = FFlagBuildExperienceSuggestedContentRating and "launchPlaytest" or nil,
		trigger = "RowTap",
		universeId = tostring(universeId),
	})
end

local function usePreviewsTabViewModel(data)
	local navigation = useNavigation()
	local store = useStore()
	local localization = useLocalization({
		loadError = LocalizationStrings.MY_CREATIONS_LOAD_ERROR,
		noGames = LocalizationStrings.MY_CREATIONS_NO_GAMES,
		noSearchResults = if FFlagBuildUpdatedSearchUXForGA then LocalizationStrings.LIBRARY_SEARCH_EMPTY else nil,
	})

	local results = data.results
	local loadMore = results.loadMore

	local callback = React.useCallback(function(universeId: number)
		sendBuildExperienceEvent("PREVIEW_CLICK", { universeId = universeId }, { context = "BuildPreviews" })

		OpenGameDetails(tostring(universeId), getGameDetailsNavigation(getRootNavigation(navigation)), {
			source = "BuildPreviews",
		})(store)
	end, { navigation, store })

	local list = {
		callback,
		results.items,
		if FFlagBuildExperienceUnreadService then data.unreadEntries or false else nil,
		if FFlagBuildExperienceUnreadDotPolish then data.unreadStore else nil,
	}
	local rows = React.useMemo(function()
		local v
		if FFlagBuildExperienceUnreadService and data.unreadEntries ~= nil then
			local universeIdSet = {}
			for _, unreadEntry in data.unreadEntries do
				universeIdSet[unreadEntry.universeId] = true
			end
			v = universeIdSet
		end
		local result = table.create(#results.items)
		for _, item in results.items do
			local hasUnseenAttention = if v ~= nil then v[tostring(item.universeId)] == true else nil
			table.insert(result, {
				universeId = item.universeId,
				title = item.experienceName,
				description =
					if item.isGroupGame then descriptionWithGroupIcon(nil, true, item.creatorName) else item.creatorName,
				gameIcon = item.gameIcon,
				hasUnseenAttention = hasUnseenAttention,
				onActivated = function()
					if FFlagBuildExperienceUnreadDotPolish and hasUnseenAttention == true then
						acknowledgePlaytestOpen(data.unreadStore, item.universeId) -- inferred equivalent call
					end
					callback(item.universeId)
				end,
			})
		end
		return result
	end, list)

	local loadMoreIfNeeded = React.useCallback(function(scrollingFrame)
		local y = scrollingFrame.AbsoluteCanvasSize.Y
		if scrollingFrame.CanvasPosition.Y <= 0 or y <= 0 or scrollingFrame.AbsoluteWindowSize.Y <= 0 then
			return
		end

		local y2 = math.max(0, y - scrollingFrame.AbsoluteWindowSize.Y - 250)
		if y2 < scrollingFrame.CanvasPosition.Y then
			loadMore()
		end
	end, { loadMore })

	local refresh = results.refresh
	if FFlagBuildExperienceUnreadService then
		local refreshUnread = data.refreshUnread
		refresh = React.useCallback(function()
			if refreshUnread ~= nil then
				refreshUnread()
			end
			return results.refresh()
		end, { results.refresh, refreshUnread or false })
	end

	return {
		rows = rows,
		listStatus = results.status,
		loadError = localization.loadError,
		isLoadingMore = results.isLoadingMore,
		failedLoadMore = results.failedLoadMore,
		refresh = refresh,
		loadMoreIfNeeded = loadMoreIfNeeded,
		retryLoadMore = loadMore,
		emptyText = if FFlagBuildUpdatedSearchUXForGA and results.query ~= ""
			then localization.noSearchResults
			else localization.noGames,
	}
end

return usePreviewsTabViewModel