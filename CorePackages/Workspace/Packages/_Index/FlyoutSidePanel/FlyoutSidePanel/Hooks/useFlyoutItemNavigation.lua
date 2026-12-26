local FlyoutSidePanel = script:FindFirstAncestor("FlyoutSidePanel")
local parent = FlyoutSidePanel.Parent
local React = require(parent.React)
local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy
local RoactUtils = require(parent.RoactUtils)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local useNavigation = require(parent.Navigation).useNavigation
local AppPage = require(parent.RobloxAppEnums).AppPage
local navigateDown = require(parent.NavigationRodux).Thunks.NavigateDown
local SharedFlags = require(parent.SharedFlags)
local FFlagSignalsNavP3Dispatch = SharedFlags.FFlagSignalsNavP3Dispatch
local FFlagEnableArgus = SharedFlags.FFlagEnableArgus
local FFlagFlyoutFilterWebViewsAndBrowserLinks = SharedFlags.FFlagFlyoutFilterWebViewsAndBrowserLinks
local FFlagEnableGroupSidebarSdui = SharedFlags.FFlagEnableGroupSidebarSdui
local FFlagFlyoutResolveItemContextOnActivation = require(FlyoutSidePanel.Flags.FFlagFlyoutResolveItemContextOnActivation)

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local LinkingProtocol = require(parent.LinkingProtocol)
local DeepLinkSource = LinkingProtocol.Enums.DeepLinkSource
local default = LinkingProtocol.LinkingProtocol.default
local useRoactService = require(parent.RobloxAppHooks).useRoactService
local AppEventIngestService = require(parent.RoactServiceTags).AppEventIngestService

local FlyoutContentSettings = require(script.Parent.Parent.Config.FlyoutContentSettings)
local FlyoutAnalytics = require(script.Parent.Parent.Analytics.FlyoutAnalytics)

local defineFastString = game:DefineFastString("FlyoutGiftCardSourceParam", "flyout-side-panel")

local function useFlyoutItemNavigation(data, callback, callback2)
	local dispatch = useDispatch()
	local navigation = useNavigation()
	local result = useSelector(function(p)
		return p.LocalUserId
	end)
	local appPolicy = useAppPolicy(function(p)
		return p.getGiftCardSourceRefOverride()
	end)
	local appPolicy2 = useAppPolicy(function(p)
		return p
	end)

	local roactService = useRoactService(AppEventIngestService)
	return React.useCallback(
		function()
			callback()
			local detail
			local context
			if FFlagFlyoutResolveItemContextOnActivation and data.getContext then
				context = data.getContext()
			else
				context = data.context
			end
			if context then
				if context.url then
					detail = context.url
				elseif context.appPage then
					local appPage = context.appPage
					if appPage == AppPage.CoHubMyConnections then
						navigation.navigate(appPage)
					elseif FFlagEnableArgus and appPage == AppPage.Moments then
						local v = {
							name = AppPage.MomentsImmersive,
							source = "flyout_menu",
						}
						if FFlagSignalsNavP3Dispatch then
							navigationCommands.down(navigationCommands.fromLegacyPage(v))
						else
							dispatch(navigateDown(v))
						end
					elseif appPage == AppPage.Moments then
						navigation.navigate(appPage, { source = "flyout_menu" })
					else
						local v = {
							name = appPage,
							extraProps = if FFlagEnableGroupSidebarSdui then context.extraProps else nil,
						}
						if FFlagSignalsNavP3Dispatch then
							navigationCommands.down(navigationCommands.fromLegacyPage(v))
						else
							dispatch(navigateDown(v))
						end
					end
				elseif context.appUri then
					local appUri = context.appUri
					default:isURLRegistered(appUri):andThen(function(flag)
						if flag then
							if default:isInternalDlicEnabled() then
								local internalDlic = default:createInternalDlic(appUri, DeepLinkSource.LuaInternal)
								default:detectDeeplinkIntent(internalDlic)
							else
								default:detectURL(appUri)
							end
						end
					end)
				elseif context.urlGenerator then
					local urlGenerator = context.urlGenerator
					if data.itemType == FlyoutContentSettings.ItemType.Inventory then
						detail = urlGenerator(result)
					elseif data.itemType == FlyoutContentSettings.ItemType.GiftCards then
						if appPolicy and appPolicy ~= "" then
							detail = urlGenerator(appPolicy .. "-" .. defineFastString)
						end
					elseif data.itemType == FlyoutContentSettings.ItemType.CreateGames then
						detail = urlGenerator(callback2)
					elseif
						data.itemType == FlyoutContentSettings.ItemType.Terms
						or data.itemType == FlyoutContentSettings.ItemType.Privacy
					then
						detail = urlGenerator(result, appPolicy2)
					end
				end
			end
			if detail then
				local shouldUseExternalBrowserForMorePageItem = FFlagFlyoutFilterWebViewsAndBrowserLinks
					and context ~= nil
					and context.destinationType == FlyoutContentSettings.DestinationType.WebLink
					and appPolicy2.shouldUseExternalBrowserForMorePageItem()
				if shouldUseExternalBrowserForMorePageItem then
					default:openURL(detail)
				else
					local v = {
						name = AppPage.GenericWebPage,
						detail = detail,
						extraProps = { titleKey = data.textKey },
					}
					if FFlagSignalsNavP3Dispatch then
						navigationCommands.down(navigationCommands.fromLegacyPage(v))
					else
						dispatch(navigateDown(v))
					end
				end
			end
			FlyoutAnalytics.sendMoreLegacyAndFlyoutItemClickEvent(roactService, data.itemType, result, detail)
		end,
		{
			data,
			callback,
			result,
			appPolicy,
			roactService,
			callback2,
			dispatch,
			appPolicy2,
			navigation.navigate,
		}
	)
end

return useFlyoutItemNavigation