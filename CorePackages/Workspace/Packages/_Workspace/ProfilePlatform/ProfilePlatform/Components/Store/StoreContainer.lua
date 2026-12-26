local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)
local Dash = require(parent.Dash)
local Constants = require(ProfilePlatform.Common.Constants)
local RoactUtils = require(parent.RoactUtils)
local memoize = require(parent.AppCommonLib).memoize

local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local Enums = require(ProfilePlatform.Common.Enums)
local EventNames = require(ProfilePlatform.Analytics.EventNames)
local NetworkingCatalog = require(ProfilePlatform.Networking.NetworkingCatalog)
local useProfileWrapperContext = require(ProfilePlatform.Contexts.useProfileWrapperContext)
local useProfileAnalyticsContext = require(ProfilePlatform.Contexts.useProfileAnalyticsContext)
local useProfileJsonComponent = require(ProfilePlatform.Hooks.useProfileJsonComponent)
local useProfileFormFactor = require(ProfilePlatform.Hooks.useProfileFormFactor)
local useMarketplaceAnalyticsContext = require(ProfilePlatform.Hooks.useMarketplaceAnalyticsContext)
local AssetInfo = require(ProfilePlatform.Common.AssetInfo)

local FFlagProfilePlatformNavigateToMarketplaceWebView = require(ProfilePlatform.Flags.FFlagProfilePlatformNavigateToMarketplaceWebView)
local Url = require(parent.Http).Url
local TextKeys = require(ProfilePlatform.Common.TextKeys)
local NavigationRodux = require(parent.NavigationRodux)
local NavigateDown = NavigationRodux.Thunks.NavigateDown
local AppPage = require(parent.RobloxAppEnums).AppPage

local FFlagProfilePlatformUseCatalogItemOpenedNewFields = require(ProfilePlatform.Flags.FFlagProfilePlatformUseCatalogItemOpenedNewFields)
local FFlagAXEnableProfileTab = require(parent.SharedFlags).FFlagAXEnableProfileTab

local GetFIntProfilePlatformMeTabStoreItemLimit = require(ProfilePlatform.Flags.GetFIntProfilePlatformMeTabStoreItemLimit)
local defineFastInt = game:DefineFastInt("ProfilePlatformStoreItemLimit", 3)

local defineFastFlag = game:DefineFastFlag("ProfilePlatformHideStoreIfNoAssets", false)

local FFlagEnableCommunityProfileLoadingSkeletons = require(ProfilePlatform.Flags.FFlagEnableCommunityProfileLoadingSkeletons)
local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local HttpService = game:GetService("HttpService")

local StoreGrid = require(script.Parent.StoreGrid)
local StoreGridSkeleton = require(script.Parent.StoreGridSkeleton)
local memoize2 = memoize(function(items, dict, dict2)
	local result = {}
	local i = 1

	for _, item in items do
		local v
		if item.itemType == Enums.ItemTypes.Bundle then
			v = dict[tostring(item.assetId)]
		else
			v = dict2[tostring(item.assetId)]
		end

		if v then
			v.itemType = item.itemType
			result[i] = v
			i += 1
		end
	end
	return result
end)

local function StoreContainer(props)
	local profileWrapperContext = useProfileWrapperContext()
	local profileAnalyticsContext = useProfileAnalyticsContext()
	local dispatch = useDispatch()
	local state, setState = React.useState(if FFlagEnableCommunityProfileLoadingSkeletons then true else false)

	local marketplaceAnalyticsContext = useMarketplaceAnalyticsContext()

	local openItemDetails = React.useCallback(
		function(p: string, p2: string, p3: number?)
			profileWrapperContext.navigateTo.itemOrBundleDetails(p, p2)
			profileAnalyticsContext.fireAnalyticsEvent(
				EventNames.CatalogItemOpened,
				if FFlagProfilePlatformUseCatalogItemOpenedNewFields then {
					btnContext = tostring(Enums.Components.Store),
					btnUnitId = tostring(p),
					btnSortPosition = tostring(p3),
				} else {
					source = tostring(Enums.Components.Store),
					positionInComponent = tostring(p3),
					component = tostring(Enums.Components.Store),
					itemId = tostring(p),
				}
			)
			profileWrapperContext.externalAnalytics.catalogAnalytics.clickCatalogItemFromProfile(
				marketplaceAnalyticsContext,
				p,
				p2,
				tostring(Enums.Components.Store),
				p3
			)
		end,
		{
			profileAnalyticsContext,
			profileWrapperContext.navigateTo.itemOrBundleDetails,
			profileWrapperContext.externalAnalytics.catalogAnalytics,
		}
	)

	local assets = useProfileJsonComponent(Enums.Components.Store).assets or {}

	local callback = React.useCallback(function(dict)
		local bundleDetails = dict[Constants.RODUX_KEY].BundleDetails or {}
		local assetDetails = dict[Constants.RODUX_KEY].AssetDetails or {}
		return memoize2(assets, bundleDetails, assetDetails)
	end, { assets })

	local result = useSelector(callback)

	local profileFormFactor = if FFlagAXEnableProfileTab then useProfileFormFactor() else nil

	local forceFullView = if FFlagAXEnableProfileTab then profileWrapperContext.forceFullView == true else nil

	local isWide = if FFlagAXEnableProfileTab then profileFormFactor.formFactor == Enums.ProfileFormFactor.Wide else nil

	local v
	if FFlagAXEnableProfileTab and forceFullView and isWide then
		v = GetFIntProfilePlatformMeTabStoreItemLimit()
	else
		v = defineFastInt
	end

	local v2 = if FFlagAXEnableProfileTab and forceFullView and isWide then 6 else 3
	local name = useProfileJsonComponent(Enums.Components.Store).name

	local profileType = profileWrapperContext.profileType
	local profileId = profileWrapperContext.profileId

	local v3 = if profileType == Enums.ProfileTypes.Community then HttpService:UrlEncode(name) else name

	local v4 = if FFlagProfilePlatformNavigateToMarketplaceWebView
		then React.useCallback(function()
			profileAnalyticsContext.fireAnalyticsEvent(EventNames.StoreHeaderButton)

			local detail
			if profileType == Enums.ProfileTypes.Community then
				detail = string.format("%scommunities/%s/CommunityName/#!/store", Url.BASE_URL, profileId)
			else
				detail = string.format("%scatalog?CreatorName=%s", Url.BASE_URL, v3)
			end

			local v = {
				name = AppPage.GenericWebPage,
				detail = detail,
				extraProps = { titleKey = TextKeys.Store },
			}
			if FFlagSignalsNavP3Dispatch then
				navigationCommands.down(navigationCommands.fromLegacyPage(v))
			else
				dispatch(NavigateDown(v))
			end
		end, { profileAnalyticsContext, name, profileType, profileId })
		else nil

	local callback2 = React.useCallback(
		function()
			profileAnalyticsContext.fireAnalyticsEvent(EventNames.StoreHeaderButton)

			profileWrapperContext.navigateTo.catalogSearch(name)
		end,
		{
			profileWrapperContext.navigateTo.catalogSearch,
			name,
			profileAnalyticsContext,
		}
	)

	React.useEffect(function()
		dispatch(NetworkingCatalog.GetItemAndBundleDetails.API(assets)):catch(function(_) end):finally(function()
			if FFlagEnableCommunityProfileLoadingSkeletons then
				setState(false)
			end
		end)
	end, { assets, dispatch })

	if FFlagEnableCommunityProfileLoadingSkeletons and state then
		return React.createElement(StoreGridSkeleton, {
			layoutOrder = props.layoutOrder,
			numSkeletons = #assets,
			numColumns = if FFlagAXEnableProfileTab then v2 else 3,
		})
	end

	if defineFastFlag and #result == 0 then
		return nil
	end

	return React.createElement(StoreGrid, {
		layoutOrder = props.layoutOrder,
		assets = Dash.slice(result, 1, v),
		numColumns = if FFlagAXEnableProfileTab then v2 else 3,
		openItemDetails = openItemDetails,
		navigateToCatalogSearch = if FFlagProfilePlatformNavigateToMarketplaceWebView then v4 else callback2,
	})
end

return StoreContainer