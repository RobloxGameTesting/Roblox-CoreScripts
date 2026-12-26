local SearchResults = script:FindFirstAncestor("SearchResults")
local parent = SearchResults.Parent

local React = require(parent.React)
local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization
local UIBlox = require(parent.UIBlox)
local EmptyState = UIBlox.App.Indicator.EmptyState
local Images = UIBlox.App.ImageSet.Images
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local SduiPageEntryPoint = SduiSharedUtilities.SduiPageEntryPoint
local SduiLoadTimer = SduiSharedUtilities.SduiLoadTimer
local getSduiClientPageScope = SduiSharedUtilities.getSduiClientPageScope
local getSduiApiStore = SduiSharedUtilities.getSduiApiStore
local AppPage = require(parent.RobloxAppEnums).AppPage
local AppComposition = require(parent.AppComposition)
local CompositionTags = AppComposition.CompositionTags
local VideoUtils = require(parent.VideoUtils)
local FFlagSduiSearchGuidedPills = require(parent.SharedFlags).FFlagSduiSearchGuidedPills
local FFlagSduiReleaseSearchResultsPageState = require(parent.SharedFlags).FFlagSduiReleaseSearchResultsPageState
local FFlagLuaAppSduiSearchResultsVideoPreview = require(parent.SharedFlags).FFlagLuaAppSduiSearchResultsVideoPreview

local fetchSearchResultsPageIfNeeded = require(script.Parent.fetchSearchResultsPageIfNeeded)
local getSearchResultsPageConfigKey = require(script.Parent.getSearchResultsPageConfigKey)
local useIsSearchResultsPageEmpty = require(script.Parent.useIsSearchResultsPageEmpty)
local SduiSearchGuidedPillScope = require(script.Parent.GuidedPill.SduiSearchGuidedPillScope)
local searchGuidedPillRequest = require(script.Parent.GuidedPill.searchGuidedPillRequest)

local SearchPage = AppPage.SearchPage
local iconsstatusoof_xlarge = Images["icons/status/oof_xlarge"]

local function SduiSearchResultsPage(props)
	local searchKeyword = props.searchKeyword
	local searchUuid = props.searchUuid
	local globalSessionId = props.globalSessionId
	local pageTopPadding = props.pageTopPadding
	local searchResultsPageConfigKey = getSearchResultsPageConfigKey(searchUuid)

	local loadTimer = React.useMemo(function()
		return SduiLoadTimer.createLoadTimer(SearchPage)
	end, { searchResultsPageConfigKey })

	React.useEffect(function()
		if searchKeyword and searchKeyword ~= "" then
			fetchSearchResultsPageIfNeeded(searchKeyword, searchUuid, globalSessionId, loadTimer)
		end
	end, { searchKeyword, searchUuid, globalSessionId, loadTimer })

	if FFlagSduiSearchGuidedPills then
		React.useMemo(function()
			return getSduiClientPageScope(searchResultsPageConfigKey)
		end, { searchResultsPageConfigKey })
	end
	if FFlagSduiReleaseSearchResultsPageState then
		React.useEffect(function()
			return function()
				if FFlagSduiSearchGuidedPills then
					SduiSearchGuidedPillScope.clear(searchResultsPageConfigKey)
				end
				getSduiApiStore().releaseConfigKey(searchResultsPageConfigKey)
			end
		end, { searchResultsPageConfigKey })
	end

	local refresh = React.useCallback(
		function()
			if searchKeyword and searchKeyword ~= "" then
				local loadTimer = SduiLoadTimer.createLoadTimer(SearchPage)
				loadTimer.start("refresh")
				if FFlagSduiSearchGuidedPills then
					searchGuidedPillRequest.refreshFeed({
						configKey = searchResultsPageConfigKey,
						loadTimer = loadTimer,
					})
				else
					fetchSearchResultsPageIfNeeded(
						searchKeyword,
						searchUuid,
						globalSessionId,
						loadTimer,
						true
					)
				end
			end
		end,
		{
			searchKeyword,
			searchUuid,
			globalSessionId,
			if FFlagSduiSearchGuidedPills then searchResultsPageConfigKey else nil,
		}
	)

	local isSearchResultsPageEmpty = useIsSearchResultsPageEmpty(searchResultsPageConfigKey)

	local localization = useLocalization({ noResultsFound = "CommonUI.Controls.NoResultsFound" })

	if not searchKeyword or searchKeyword == "" then
		return nil
	end

	return React.createElement(SduiPageEntryPoint, {
		appPage = SearchPage,
		configKey = searchResultsPageConfigKey,
		pageTimer = loadTimer,
		includeNavigationHeaderBar = false,
		refresh = refresh,
		contentTag = CompositionTags.ContentRegion.Body,
		pageTopPadding = if isSearchResultsPageEmpty then nil else pageTopPadding,
		resolvedSlot = if isSearchResultsPageEmpty
			then React.createElement(EmptyState, {
				icon = iconsstatusoof_xlarge,
				text = localization.noResultsFound,
			})
			else nil,

		onScrollDirectionChanged = props.onScrollDirectionChanged,
		videoPlaybackContext = if FFlagLuaAppSduiSearchResultsVideoPreview then props.videoPlaybackContext else nil,
	})
end

return React.memo(SduiSearchResultsPage)