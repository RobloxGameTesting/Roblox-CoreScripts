local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local React = require(parent.React)
local NavigationRodux = require(parent.NavigationRodux)
local RoactUtils = require(parent.RoactUtils)

local AppPage = require(parent.RobloxAppEnums).AppPage
local Url = require(parent.Http).Url
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder

local NavigateDown = NavigationRodux.Thunks.NavigateDown
local TextKeys = require(ProfilePlatform.Common.TextKeys)
local EventNames = require(ProfilePlatform.Analytics.EventNames)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useProfileFormFactor = require(ProfilePlatform.Hooks.useProfileFormFactor)
local Navigation = require(parent.Navigation)
local useNavigation = Navigation.useNavigation

local FFlagEnableSocialTabsPage = require(parent.SharedFlags).FFlagEnableSocialTabsPage
local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local FFlagSocialTabsPageIxpEnabled = require(ProfilePlatform.Flags.FFlagSocialTabsPageIxpEnabled)
local FStringSocialTabsPageIxpLayer = require(ProfilePlatform.Flags.FStringSocialTabsPageIxpLayer)

local ixpServiceWrapper =
	if FFlagSocialTabsPageIxpEnabled then require(parent.IXPServiceWrapper).IXPServiceWrapper else nil

local function useSocialCountsActions(p: string, flag: boolean, p2, mutualFriendIds, title: string?, flag2: boolean?)
	local dispatch = useDispatch()
	local navigation = useNavigation()

	local dockToProfilePanel = if FFlagEnableSocialTabsPage then not useProfileFormFactor().isFullView else nil

	return React.useMemo(
		function()
			local function buildTabConfig()
				local tabConfig = {}
				if mutualFriendIds and #mutualFriendIds > 0 then
					table.insert(tabConfig, { id = AppPage.SocialTabsMutuals, tabLabelKey = "Feature.Friends.Mutuals" })
				end
				table.insert(tabConfig, {
					id = AppPage.SocialTabsFriends,
					tabLabelKey = "CommonUI.Features.Label.Friends",
				})

				return tabConfig
			end

			return {
				mutualFriendsCount = function()
					p2.fireAnalyticsEvent(EventNames.MutualFriendsButton)

					if FFlagSocialTabsPageIxpEnabled then
						ixpServiceWrapper:LogFlagLinkedUserLayerExposure(FStringSocialTabsPageIxpLayer)
					end

					if FFlagEnableSocialTabsPage and not flag then
						local v = {
							name = AppPage.SocialTabsPage,
							extraProps = {
								profileId = p,
								title = title,
								initialTabId = AppPage.SocialTabsMutuals,
								tabConfig = buildTabConfig(),
								source = "ProfilePage",
								dockToProfilePanel = dockToProfilePanel,
							},
						}
						if FFlagSignalsNavP3Dispatch then
							navigationCommands.down(navigationCommands.fromLegacyPage(v))
						else
							dispatch(NavigateDown(v))
						end
					else
						local v = {
							name = AppPage.MutualConnectionList,
							extraProps = { mutualFriendIds = mutualFriendIds },
						}
						if FFlagSignalsNavP3Dispatch then
							navigationCommands.down(navigationCommands.fromLegacyPage(v))
						else
							dispatch(NavigateDown(v))
						end
					end
				end,

				followersCount = function()
					p2.fireAnalyticsEvent(EventNames.FollowersButton)
					local v = {
						name = AppPage.GenericWebPage,
						detail = `{Url.BASE_URL}users/{p}/friends#!/followers`,
						extraProps = { titleKey = TextKeys.Followers },
					}
					if FFlagSignalsNavP3Dispatch then
						navigationCommands.down(navigationCommands.fromLegacyPage(v))
					else
						dispatch(NavigateDown(v))
					end
				end,

				followingsCount = function()
					p2.fireAnalyticsEvent(EventNames.FollowingsButton)
					local v = {
						name = AppPage.GenericWebPage,
						detail = `{Url.BASE_URL}users/{p}/friends#!/following`,
						extraProps = { titleKey = TextKeys.Following },
					}
					if FFlagSignalsNavP3Dispatch then
						navigationCommands.down(navigationCommands.fromLegacyPage(v))
					else
						dispatch(NavigateDown(v))
					end
				end,

				friendsCount = function()
					p2.fireAnalyticsEvent(EventNames.FriendsButton)

					if FFlagSocialTabsPageIxpEnabled and not flag and flag2 then
						ixpServiceWrapper:LogFlagLinkedUserLayerExposure(FStringSocialTabsPageIxpLayer)
					end

					if flag then
						navigation.navigate(AppPage.CoHubMyConnections)
					elseif FFlagEnableSocialTabsPage then
						local v = {
							name = AppPage.SocialTabsPage,
							extraProps = {
								profileId = p,
								title = title,
								initialTabId = AppPage.SocialTabsFriends,
								tabConfig = buildTabConfig(),
								source = "ProfilePage",
								dockToProfilePanel = dockToProfilePanel,
							},
						}
						if FFlagSignalsNavP3Dispatch then
							navigationCommands.down(navigationCommands.fromLegacyPage(v))
						else
							dispatch(NavigateDown(v))
						end
					else
						local v = {
							name = AppPage.GenericWebPage,
							detail = UrlBuilder.user.friends({ userId = p }),
							extraProps = { titleKey = TextKeys.Friends },
						}
						if FFlagSignalsNavP3Dispatch then
							navigationCommands.down(navigationCommands.fromLegacyPage(v))
						else
							dispatch(NavigateDown(v))
						end
					end
				end,
			}
		end,
		{
			p,
			flag,
			p2,
			dispatch,
			mutualFriendIds,
			if FFlagEnableSocialTabsPage then title or "" else nil,
			if FFlagEnableSocialTabsPage then dockToProfilePanel else nil,
			if FFlagEnableSocialTabsPage then navigation else nil,
			if FFlagSocialTabsPageIxpEnabled then flag2 else nil,
		}
	)
end

return useSocialCountsActions