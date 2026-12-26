local ExperienceStoreServerDrivenUi = script:FindFirstAncestor("ExperienceStoreServerDrivenUi")
local parent = ExperienceStoreServerDrivenUi.Parent

local Foundation = require(parent.Foundation)
local Navigation = require(parent.Navigation)
local React = require(parent.React)
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local AppComposition = require(parent.AppComposition)
local CompositionTags = AppComposition.CompositionTags
local FFlagSduiPageEntryUseSharedHooks = require(parent.SharedFlags).FFlagSduiPageEntryUseSharedHooks
local FFlagSduiToggleGamePassVote = require(parent.SharedFlags).FFlagSduiToggleGamePassVote

local SduiLoadTimer = SduiSharedUtilities.SduiLoadTimer
local getSduiPageEntrySnackbarStore = SduiSharedUtilities.getSduiPageEntrySnackbarStore
local SduiPageEntryPoint = SduiSharedUtilities.SduiPageEntryPoint
local SduiFeatureEntryPoint = SduiSharedUtilities.SduiFeatureEntryPoint

local fetchGameItemDetailsPageIfNeeded = require(ExperienceStoreServerDrivenUi.Api.fetchGameItemDetailsPageIfNeeded)
local getGameItemDetailsPageKey = require(ExperienceStoreServerDrivenUi.Utils.getGameItemDetailsPageKey)
local refreshStoreForGameItem = require(ExperienceStoreServerDrivenUi.Utils.refreshStoreForGameItem)
local GameItemType = require(ExperienceStoreServerDrivenUi.Utils.GameItemType)

local function getFromPropsOrNavigationParams(props, key: string) -- 4 equivalent calls inferred from this helper
	return props[key] or props.navigation and props.navigation.getParam(key)
end

local function GameItemDetailsPage(p)
	local itemType = getFromPropsOrNavigationParams(p, "itemType") -- inferred equivalent call
	local itemId = getFromPropsOrNavigationParams(p, "itemId") -- inferred equivalent call
	local universeId = getFromPropsOrNavigationParams(p, "universeId") -- inferred equivalent call
	local gameItemDetailsPageKey = if itemType and itemId then getGameItemDetailsPageKey(itemType, itemId) else ""
	local pageTimer = getFromPropsOrNavigationParams(p, "pageTimer") -- inferred equivalent call
	local pageTimer2 = React.useMemo(function()
		return pageTimer or SduiLoadTimer.createLoadTimer("GameItemDetails")
	end, { gameItemDetailsPageKey, pageTimer })

	if FFlagSduiToggleGamePassVote then
		React.useLayoutEffect(function()
			if gameItemDetailsPageKey ~= "" then
				getSduiPageEntrySnackbarStore().hide(gameItemDetailsPageKey)
			end
		end, { gameItemDetailsPageKey })
	end

	React.useEffect(function()
		if itemType and itemId and universeId then
			fetchGameItemDetailsPageIfNeeded(
				{ itemType = itemType, itemId = itemId, universeId = universeId },
				pageTimer2
			)
		end
	end, { itemType, itemId, universeId, pageTimer2 })

	React.useEffect(function()
		return function()
			if itemType and itemId and universeId then
				refreshStoreForGameItem({ itemType = itemType, itemId = itemId, universeId = universeId })
			end
		end
	end, { itemType, itemId, universeId })

	local refresh = React.useCallback(function()
		if itemType and itemId and universeId then
			local loadTimer = SduiLoadTimer.createLoadTimer("GameItemDetails")
			loadTimer.start("refresh")
			fetchGameItemDetailsPageIfNeeded(
				{ itemType = itemType, itemId = itemId, universeId = universeId },
				loadTimer,
				true
			):finally(function()
				loadTimer.logRefreshComplete()
			end)
		end
	end, { itemType, itemId, universeId })

	if itemType == nil or itemId == nil or universeId == nil then
		return nil
	end

	return React.createElement(
		Foundation.View,
		{
			tag = `col align-x-center size-full bg-surface-0 {CompositionTags.Layout.Detail}`,
		},
		{
			Page = React.createElement(
				Foundation.View,
				{ tag = "fill size-full-0", LayoutOrder = 1 },
				{
					EntryPoint = React.createElement(SduiPageEntryPoint, {
						appPage = "GameItemDetails",
						configKey = gameItemDetailsPageKey,
						identifier = FFlagSduiPageEntryUseSharedHooks and "game_item_details_feed"
							or `{gameItemDetailsPageKey}_game_item_details_feed`,
						pageTimer = pageTimer2,
						includeNavigationHeaderBar = true,
						navButtonType = "close",
						refresh = refresh,
						snackbarPortalLayoutOrder = 2147483647,
						contentTag = CompositionTags.ContentRegion.Body,
						layoutTag = CompositionTags.Layout.Detail,
					}),
				}
			),
			ActionBar = React.createElement(Foundation.View, {
				tag = `size-full-0 auto-y {CompositionTags.ContentRegion.Body}`,
				LayoutOrder = 2,
			}, {
				EntryPoint = React.createElement(SduiFeatureEntryPoint, {
					appPage = "GameItemDetails",
					configKey = gameItemDetailsPageKey,
					identifier = "game_item_details_action_bar",
					shouldDisplayError = false,
					shouldDisplayLoading = false,
				}),
			}),
		}
	)
end

return React.memo(GameItemDetailsPage)