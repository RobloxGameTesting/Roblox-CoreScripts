local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)

local Constants = require(ProfilePlatform.Common.Constants)
local RoactUtils = require(parent.RoactUtils)

local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local Enums = require(ProfilePlatform.Common.Enums)
local EventNames = require(ProfilePlatform.Analytics.EventNames)
local useProfileJsonComponent = require(ProfilePlatform.Hooks.useProfileJsonComponent)
local useProfileWrapperContext = require(ProfilePlatform.Contexts.useProfileWrapperContext)
local useProfileAnalyticsContext = require(ProfilePlatform.Contexts.useProfileAnalyticsContext)
local useMarketplaceAnalyticsContext = require(ProfilePlatform.Hooks.useMarketplaceAnalyticsContext)
local TextKeys = require(ProfilePlatform.Common.TextKeys)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local AssetInfo = require(ProfilePlatform.Common.AssetInfo)
local NetworkingCatalog = require(ProfilePlatform.Networking.NetworkingCatalog)
local FFlagProfilePlatformEnableInventory = require(parent.SharedFlags).FFlagProfilePlatformEnableInventory
local FFlagProfilePlatformEnableStore = require(parent.SharedFlags).FFlagProfilePlatformEnableStore

local FFlagProfilePlatformUseCatalogItemOpenedNewFields = require(ProfilePlatform.Flags.FFlagProfilePlatformUseCatalogItemOpenedNewFields)
local FFlagAddIEMProfilePage = require(parent.SharedFlags).FFlagAddIEMProfilePage
local FFlagAXEnableProfileTab = require(parent.SharedFlags).FFlagAXEnableProfileTab
local FFlagProfileInspectAvatarCWEntry = require(ProfilePlatform.Flags.FFlagProfileInspectAvatarCWEntry)
local GetInspectAvatarTooltipStore = require(ProfilePlatform.Stores.GetInspectAvatarTooltipStore)

local FFlagSocialEnableProfileInspectAndBuyAnalyticsV2 = require(ProfilePlatform.Flags.FFlagSocialEnableProfileInspectAndBuyAnalyticsV2)
local useNavigation = require(parent.Navigation).useNavigation
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId

local IXPService = game:GetService("IXPService")
local defineFastString = game:DefineFastString(
	"SocialProfileCurrentlyWearingClickThroughLayer",
	"Social.ProfileCurrentlyWearingClickThrough"
)

local AssetsCarousel = require(ProfilePlatform.Components.AssetsCarousel)

local function CurrentlyWearingCarousel(props)
	local dispatch = useDispatch()
	local profileWrapperContext = useProfileWrapperContext()
	local profileAnalyticsContext = useProfileAnalyticsContext()

	local localization
	if FFlagProfilePlatformEnableInventory then
		localization = useLocalization({ currentlyWearing = TextKeys.CurrentlyWearing })
	end

	local marketplaceAnalyticsContext = useMarketplaceAnalyticsContext()

	local source = if FFlagAddIEMProfilePage then profileWrapperContext.sourceInfo.source else nil

	local localUserId = if FFlagProfileInspectAvatarCWEntry then useLocalUserId() else nil

	local v
	if FFlagProfileInspectAvatarCWEntry then
		v = tostring(profileWrapperContext.profileId) == tostring(localUserId)
	end

	local v2 = FFlagProfileInspectAvatarCWEntry and not v and source ~= Enums.Sources.InExperienceProfile

	local navigation = if FFlagProfileInspectAvatarCWEntry then useNavigation() else nil

	local v3 = if FFlagProfileInspectAvatarCWEntry
		then React.useCallback(
			function()
				GetInspectAvatarTooltipStore(false).permanentlyDismiss()
				if FFlagSocialEnableProfileInspectAndBuyAnalyticsV2 then
					profileAnalyticsContext.fireAnalyticsEvent(EventNames.CurrentlyWearingHeaderButton)
				end
				navigation.navigate(Enums.Screens.InspectAvatarSheet)
			end,
			{
				navigation,
				if FFlagSocialEnableProfileInspectAndBuyAnalyticsV2 then profileAnalyticsContext else nil,
			}
		)
		else nil

	local openItemDetails = React.useCallback(
		function(p: string, p2: string, _: string?, _: string?, p3: number?)
			if FFlagAddIEMProfilePage and source == Enums.Sources.InExperienceProfile then
				profileWrapperContext.navigateTo.inspectAvatar()
				return
			end

			profileWrapperContext.navigateTo.itemOrBundleDetails(p, p2)
			IXPService:LogFlagLinkedUserLayerExposure(defineFastString)
			if FFlagProfilePlatformEnableStore then
				profileAnalyticsContext.fireAnalyticsEvent(
					EventNames.CatalogItemOpened,
					if FFlagProfilePlatformUseCatalogItemOpenedNewFields then {
						btnContext = tostring(Enums.Components.CurrentlyWearing),
						btnUnitId = tostring(p),
						btnSortPosition = tostring(p3),
					} else {
						source = tostring(Enums.Components.CurrentlyWearing),
						positionInComponent = tostring(p3),
						component = tostring(Enums.Components.CurrentlyWearing),
						itemId = tostring(p),
					}
				)
				profileWrapperContext.externalAnalytics.catalogAnalytics.clickCatalogItemFromProfile(
					marketplaceAnalyticsContext,
					p,
					p2,
					tostring(Enums.Components.CurrentlyWearing),
					p3
				)
			else
				profileAnalyticsContext.fireAnalyticsEvent(EventNames.CatalogItemOpened)
				profileWrapperContext.externalAnalytics.catalogAnalytics.clickCatalogItemFromProfile(
					marketplaceAnalyticsContext,
					p,
					p2
				)
			end
		end,
		{
			profileWrapperContext.navigateTo.itemOrBundleDetails,
			profileWrapperContext.externalAnalytics.catalogAnalytics,
			profileWrapperContext.navigateTo.tryOnItem,
			profileWrapperContext.navigateTo.inspectAvatar,
			source,
		}
	)

	local assets = useProfileJsonComponent(Enums.Components.CurrentlyWearing).assets or {}

	local callback = React.useCallback(function(dict)
		local bundleDetails = dict[Constants.RODUX_KEY].BundleDetails or {}
		local assetDetails = dict[Constants.RODUX_KEY].AssetDetails or {}
		local details = {}
		local i = 1

		for _, asset in assets do
			local detail
			if asset.itemType == Enums.ItemTypes.Bundle then
				detail = bundleDetails[tostring(asset.assetId)]
			else
				detail = assetDetails[tostring(asset.assetId)]
			end

			if detail then
				detail.itemType = asset.itemType
				details[i] = detail
				i += 1
			end
		end
		return details
	end, { assets })

	local assets2 = useSelector(callback)

	React.useEffect(function()
		if #assets > 0 then
			dispatch(NetworkingCatalog.GetItemAndBundleDetails.API(assets))
		end
	end, { assets, dispatch })

	if #assets2 > 0 then
		return (React.createElement(AssetsCarousel, {
			title = if FFlagProfilePlatformEnableInventory then localization.currentlyWearing else nil,
			layoutOrder = props.layoutOrder,
			assets = assets2,
			openItemDetails = openItemDetails,
			onActivateHeader = if v2 then v3 else nil,

			tileVariant = if FFlagAXEnableProfileTab then profileWrapperContext.currentlyWearingVariant else nil,
		}))
	end
	return nil
end

return CurrentlyWearingCarousel