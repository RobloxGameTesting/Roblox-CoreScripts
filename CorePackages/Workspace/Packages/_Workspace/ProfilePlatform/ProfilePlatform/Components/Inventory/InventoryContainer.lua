local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)

local Constants = require(ProfilePlatform.Common.Constants)
local RoactUtils = require(parent.RoactUtils)
local AppPage = require(parent.RobloxAppEnums).AppPage
local Url = require(parent.Http).Url
local TextKeys = require(ProfilePlatform.Common.TextKeys)
local NavigationRodux = require(parent.NavigationRodux)
local NavigateDown = NavigationRodux.Thunks.NavigateDown
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local Enums = require(ProfilePlatform.Common.Enums)
local EventNames = require(ProfilePlatform.Analytics.EventNames)
local NetworkingCatalog = require(ProfilePlatform.Networking.NetworkingCatalog)
local useProfileWrapperContext = require(ProfilePlatform.Contexts.useProfileWrapperContext)
local useProfileAnalyticsContext = require(ProfilePlatform.Contexts.useProfileAnalyticsContext)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useProfileJsonComponent = require(ProfilePlatform.Hooks.useProfileJsonComponent)
local useMarketplaceAnalyticsContext = require(ProfilePlatform.Hooks.useMarketplaceAnalyticsContext)
local AssetsCarousel = require(ProfilePlatform.Components.AssetsCarousel)
local AssetInfo = require(ProfilePlatform.Common.AssetInfo)

local FFlagProfilePlatformUseCatalogItemOpenedNewFields = require(ProfilePlatform.Flags.FFlagProfilePlatformUseCatalogItemOpenedNewFields)
local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local function InventoryContainer(props)
	local profileWrapperContext = useProfileWrapperContext()
	local profileAnalyticsContext = useProfileAnalyticsContext()
	local profileId = profileWrapperContext.profileId
	local dispatch = useDispatch()
	local localization = useLocalization({ inventory = TextKeys.Inventory })

	local marketplaceAnalyticsContext = useMarketplaceAnalyticsContext()

	local openItemDetails = React.useCallback(
		function(p: string, p2: string, _: string?, _: string?, p3: number?)
			profileWrapperContext.navigateTo.itemDetails(p)
			profileAnalyticsContext.fireAnalyticsEvent(
				EventNames.CatalogItemOpened,
				if FFlagProfilePlatformUseCatalogItemOpenedNewFields then {
					btnContext = tostring(Enums.Components.Inventory),
					btnUnitId = tostring(p),
					btnSortPosition = tostring(p3),
				} else {
					positionInComponent = tostring(p3),
					component = tostring(Enums.Components.Inventory),
					itemId = tostring(p),
				}
			)
			profileWrapperContext.externalAnalytics.catalogAnalytics.clickCatalogItemFromProfile(
				marketplaceAnalyticsContext,
				p,
				p2,
				Enums.Components.Inventory,
				p3
			)
		end,
		{
			profileAnalyticsContext,
			profileWrapperContext.navigateTo.itemDetails,
			profileWrapperContext.externalAnalytics.catalogAnalytics,
		}
	)

	local assets = useProfileJsonComponent(Enums.Components.Inventory).assets or {}

	local result = useSelector(function(dict)
		return dict[Constants.RODUX_KEY].AssetDetails or {}
	end)

	local assets2 = React.useMemo(function()
		local result2 = {}

		for _, asset in assets do
			local entry = result[tostring(asset.assetId)]
			if entry then
				entry.itemType = asset.itemType
				table.insert(result2, entry)
			end
		end
		return result2
	end, { assets, result })

	local onActivateHeader = React.useCallback(function()
		local v = {
			name = AppPage.GenericWebPage,
			detail = string.format("%susers/%s/inventory", Url.BASE_URL, profileId),
			extraProps = { titleKey = TextKeys.Inventory },
		}
		if FFlagSignalsNavP3Dispatch then
			navigationCommands.down(navigationCommands.fromLegacyPage(v))
		else
			dispatch(NavigateDown(v))
		end
	end)

	React.useEffect(function()
		dispatch(NetworkingCatalog.GetItemAndBundleDetails.API(assets))
	end, { assets, dispatch })

	if #assets2 > 0 then
		return (React.createElement(AssetsCarousel, {
			title = localization.inventory,
			layoutOrder = props.layoutOrder,
			assets = assets2,
			openItemDetails = openItemDetails,
			onActivateHeader = onActivateHeader,
		}))
	end
	return nil
end

return InventoryContainer