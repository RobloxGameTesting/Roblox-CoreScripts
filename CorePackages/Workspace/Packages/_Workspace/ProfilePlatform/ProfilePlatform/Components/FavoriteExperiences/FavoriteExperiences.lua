local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)
local Cryo = require(parent.Cryo)

local useLocalization = require(parent.Localization).Hooks.useLocalization

local RoactUtils = require(parent.RoactUtils)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector

local AppPage = require(parent.RobloxAppEnums).AppPage
local NavigationRodux = require(parent.NavigationRodux)
local NavigateDown = NavigationRodux.Thunks.NavigateDown
local Url = require(parent.Http).Url

local NetworkingGames = require(ProfilePlatform.Networking.NetworkingGames)

local LuaSocialLibrariesDeps = require(parent.LuaSocialLibrariesDeps)
local getDeepValue = LuaSocialLibrariesDeps.SocialLibraries.config({}).Dictionary.getDeepValue

local SquareCollectionGridView = require(ProfilePlatform.BaseComponents.CollectionGridViews.SquareCollectionGridView)

local useProfileJsonComponent = require(ProfilePlatform.Hooks.useProfileJsonComponent)
local useRenderExperienceTile = require(ProfilePlatform.Hooks.Tiles.useRenderExperienceTile)
local useRenderExperienceTile_DEPRECATED = require(ProfilePlatform.Hooks.Tiles.useRenderExperienceTile_DEPRECATED)
local useProfileWrapperContext = require(ProfilePlatform.Contexts.useProfileWrapperContext)
local useProfileAnalyticsContext = require(ProfilePlatform.Contexts.useProfileAnalyticsContext)
local useSendItemImpressions = require(ProfilePlatform.Hooks.useSendItemImpressions)
local useGenerateImpressionsTag = require(ProfilePlatform.Hooks.useGenerateImpressionsTag)
local formatExperienceDetailsForImpressions = require(ProfilePlatform.Hooks.formatExperienceDetailsForImpressions)

local Enums = require(ProfilePlatform.Common.Enums)
local EventNames = require(ProfilePlatform.Analytics.EventNames)
local TextKeys = require(ProfilePlatform.Common.TextKeys)
local Types = require(ProfilePlatform.Common.Types)
local ContentType = require(parent.UnifiedLogging).ContentType

local RoactAnalyticsCommonGameEvents = require(parent.RoactServiceTags).RoactAnalyticsCommonGameEvents
local useRoactService = require(parent.RobloxAppHooks).useRoactService

local SharedFlags = require(parent.SharedFlags)

local defineFastFlag = game:DefineFastFlag("ProfilePlatformFavoritesNavigateToWeb_V2", false)

local defineFastFlag2 = game:DefineFastFlag("ProfilePlatformFavoritesEnableProfilePlatformClickAnalytics", false)

local FFlagProfilePlatformFavoritesEnableGameDetailAnalytics = SharedFlags.FFlagProfilePlatformFavoritesEnableGameDetailAnalytics
local FFlagProfilePlatformEnableImpressions = require(parent.SharedFlags).FFlagProfilePlatformEnableImpressions

local FFlagProfilePlatformImproveGameDetailsAnalytics = require(parent.SharedFlags).FFlagProfilePlatformImproveGameDetailsAnalytics
local FFlagSignalsNavP3Dispatch = SharedFlags.FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local v = {}

local function getSquareExperienceTileHeight(x: number): number
	return x + 42
end

local function useFavoriteExperiences(_: string)
	local dispatch = useDispatch()

	local experiences = useProfileJsonComponent(Enums.Components.FavoriteExperiences).experiences or v

	local keys = React.useMemo(function()
		return Cryo.List.map(experiences, function(experience, _)
			return tostring(experience.universeId)
		end)
	end, { experiences })

	React.useEffect(function()
		if keys ~= nil and not Cryo.isEmpty(keys) then
			dispatch(NetworkingGames.GetExperiencesDetails.API(keys)):catch(function(_) end)
		end
	end, { keys })

	local result = useSelector(function(p)
		return getDeepValue(p, "ProfilePlatform.Games.byGameId") or v
	end)

	local result2 = React.useMemo(function()
		local result2 = {}
		for _, key in keys do
			if result[key] then
				table.insert(result2, result[key])
			end
		end
		return result2
	end, { keys, result })

	if not experiences or #result2 ~= #keys then
		return v
	end

	return result2
end

local function FavoriteExperiences(props)
	local dispatch = useDispatch()
	local profileWrapperContext = useProfileWrapperContext()

	local profileAnalyticsContext = if defineFastFlag2 then useProfileAnalyticsContext() else nil

	local generateImpressionsTag
	if FFlagProfilePlatformEnableImpressions then
		generateImpressionsTag = useGenerateImpressionsTag(Enums.Components.FavoriteExperiences)
	end

	local profileId = profileWrapperContext.profileId

	local localization = useLocalization({ title = TextKeys.Favorites })

	local onActivateHeader = React.useCallback(
		function()
			if defineFastFlag2 and profileAnalyticsContext then
				profileAnalyticsContext.fireAnalyticsEvent(EventNames.FavoriteExperienceSeeAll)
			end

			if defineFastFlag then
				local v = {
					name = AppPage.GenericWebPage,
					detail = string.format("%susers/%s/favorites#!/places", Url.BASE_URL, profileId),
					extraProps = { titleKey = TextKeys.Favorites },
				}
				if FFlagSignalsNavP3Dispatch then
					navigationCommands.down(navigationCommands.fromLegacyPage(v))
				else
					dispatch(NavigateDown(v, nil))
				end
			end
		end,
		if defineFastFlag2 then { profileId, profileAnalyticsContext } else nil
	)

	local hideHeaderButton = not defineFastFlag
	local getItemHeight = getSquareExperienceTileHeight
	local items = useFavoriteExperiences(profileId)

	local roactService = if FFlagProfilePlatformFavoritesEnableGameDetailAnalytics
		then useRoactService(RoactAnalyticsCommonGameEvents)
		else nil

	local callback = React.useCallback(
		function(p, positionInComponent: number, value: number?)
			if defineFastFlag2 then
				profileAnalyticsContext.fireAnalyticsEvent(EventNames.FavoriteExperienceOpened, {
					experienceId = p.experienceId,
					positionInComponent = positionInComponent,
				})
			end
			if FFlagProfilePlatformFavoritesEnableGameDetailAnalytics then
				local len = 0
				if items then
					len = #items
				end
				roactService.reportOpenGameDetailFromProfile(
					p.rootPlaceId,
					positionInComponent,
					len,
					p.experienceId,
					AppPage.ProfilePlatform,
					props.layoutOrder,
					value or 1,
					if FFlagProfilePlatformImproveGameDetailsAnalytics then profileId else nil
				)
			end
		end,
		if FFlagProfilePlatformFavoritesEnableGameDetailAnalytics then {
			profileAnalyticsContext,
			items,
			roactService,
			props.layoutOrder,
		} else { profileAnalyticsContext }
	)

	local renderItem
	if FFlagProfilePlatformEnableImpressions then
		renderItem = useRenderExperienceTile(generateImpressionsTag, "ProfileFavoriteExperienceTile", callback)
	else
		renderItem = useRenderExperienceTile_DEPRECATED("ProfileFavoriteExperienceTile", callback)
	end

	local v = if FFlagProfilePlatformEnableImpressions
		then React.useMemo(function()
			return formatExperienceDetailsForImpressions(items)
		end, { items })
		else nil

	local sendItemImpressions
	if FFlagProfilePlatformEnableImpressions then
		sendItemImpressions = useSendItemImpressions(
			v,
			3,
			ContentType.Game,
			props.layoutOrder,
			Enums.Components.FavoriteExperiences
		)
	end

	if not Cryo.isEmpty(items) then
		return (React.createElement(SquareCollectionGridView, {
			getItemHeight = getItemHeight,
			hideHeaderButton = hideHeaderButton,
			items = items,
			layoutOrder = props.layoutOrder,
			onActivateHeader = onActivateHeader,
			renderItem = renderItem,
			title = localization.title,
			impressionsTag = if FFlagProfilePlatformEnableImpressions then generateImpressionsTag else nil,
			sendImpressions = if FFlagProfilePlatformEnableImpressions then sendItemImpressions else nil,
			overrides = { numColumns = 3 },
		}))
	end

	return nil
end

return FavoriteExperiences