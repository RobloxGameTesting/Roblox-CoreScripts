local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)
local RoactAnalyticsCommonGameEvents = require(parent.RoactServiceTags).RoactAnalyticsCommonGameEvents
local useRoactService = require(parent.RobloxAppHooks).useRoactService

local AppPage = require(parent.RobloxAppEnums).AppPage
local RoactUtils = require(parent.RoactUtils)
local useEffectOnMount = RoactUtils.Hooks.useEffectOnMount
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useNavigation = require(parent.Navigation).useNavigation

local OpenGameDetails = require(parent.GameDetail).OpenGameDetails
local UIBlox = require(parent.UIBlox)
local useStyle = UIBlox.Core.Style.useStyle
local Images = UIBlox.App.ImageSet.Images
local IconSize = UIBlox.App.ImageSet.Enum.IconSize
local getIconSize = UIBlox.App.ImageSet.getIconSize
local PlayerContext = UIBlox.App.Indicator.PlayerContext

local Presence = require(ProfilePlatform.Rodux.Presence)
local PresenceType = Presence.Enums.PresenceType

local useLocalization = require(parent.Localization).Hooks.useLocalization
local TextKeys = require(ProfilePlatform.Common.TextKeys)
local Enums = require(ProfilePlatform.Common.Enums)
local useProfileAnalyticsContext = require(ProfilePlatform.Contexts.useProfileAnalyticsContext)
local EventNames = require(ProfilePlatform.Analytics.EventNames)
local useProfileWrapperContext = require(ProfilePlatform.Contexts.useProfileWrapperContext)
local convertPresenceEnum = require(ProfilePlatform.Utils.convertPresenceEnum)

local FFlagProfilePlatformImproveGameDetailsAnalytics = require(parent.SharedFlags).FFlagProfilePlatformImproveGameDetailsAnalytics
local useGetPresenceByUserId = require(parent.FriendsCommon).Hooks.useGetPresenceByUserId
local presenceStore = require(parent.DataHydration).Presence.PresenceStore.get()

local v = {
	userPresenceType = PresenceType.Offline,
	lastLocation = "",
	universeId = "",
	placeId = "",
}

local v2 = { skipFetch = true }

local dict = {
	[Enums.PresenceTypes.Offline] = Images["component_assets/circle_26_stroke_3"],
	[Enums.PresenceTypes.Online] = Images["component_assets/circle_16"],
	[Enums.PresenceTypes.InGame] = Images["icons/menu/games_small"],
	[Enums.PresenceTypes.InStudio] = Images["icons/logo/studiologo_small"],
}

local function contextualPresence(p)
	local dispatch = useDispatch()
	local navigation = useNavigation()
	local style = useStyle()
	local profileAnalyticsContext = useProfileAnalyticsContext()

	local roactService =
		if FFlagProfilePlatformImproveGameDetailsAnalytics then useRoactService(RoactAnalyticsCommonGameEvents) else nil

	local ref = React.useRef(false)

	local profileWrapperContext = useProfileWrapperContext()
	local profileId = profileWrapperContext.profileId

	useEffectOnMount(function()
		presenceStore.RefreshPresenceByUserId(tostring(profileId))
	end)
	local getPresenceByUserId, kind = useGetPresenceByUserId(profileId, v2)

	local v3 = getPresenceByUserId or p.presenceInfoOverride or v

	React.useEffect(function()
		if ref.current then
			return
		end
		if kind ~= "Ready" and kind ~= "Failed" then
			return
		end
		ref.current = true

		local presenceType = convertPresenceEnum(
			v3.userPresenceType,
			if v3.universeId then tonumber(v3.universeId) else nil
		)

		profileAnalyticsContext.fireAnalyticsEvent(EventNames.ProfilePresenceLoaded, {
			presenceType = presenceType,
			universeId = v3.universeId,
		})
	end, { v3, kind, profileAnalyticsContext })

	local presenceEnum = convertPresenceEnum(
		v3.userPresenceType,
		if v3.universeId then tonumber(v3.universeId) else nil
	)

	local lastLocation = v3.lastLocation
	local universeId = v3.universeId

	local callback = React.useCallback(function()
		profileAnalyticsContext.fireAnalyticsEvent(EventNames.GameDetailsButton)
		if FFlagProfilePlatformImproveGameDetailsAnalytics then
			roactService.reportOpenGameDetailFromProfileContext(
				v3.placeId,
				v3.universeId,
				AppPage.ProfilePlatform,
				profileId,
				"ProfilePlatformContextualPresence"
			)
		end
		dispatch(OpenGameDetails(universeId, navigation, {
			mountAsFullView = true,
			showBackButton = true,
		}))
	end, { universeId, navigation, profileAnalyticsContext })

	local localization = useLocalization({
		[Enums.PresenceTypes.Online] = TextKeys.Online,
		[Enums.PresenceTypes.Offline] = TextKeys.Offline,
		[Enums.PresenceTypes.InStudio] = TextKeys.InStudio,
	})
	local icon, color, transparency, text, textColorStyle, iconSize, onActivated
	if v3 then
		if presenceEnum == Enums.PresenceTypes.Online then
			icon = dict[Enums.PresenceTypes.Online]
			color = style.Theme.OnlineStatus.Color
			transparency = style.Theme.OnlineStatus.Transparency
			text = localization.Online
			textColorStyle = style.Theme.TextMuted
			iconSize = 12
		elseif presenceEnum == Enums.PresenceTypes.InGame then
			icon = dict[Enums.PresenceTypes.InGame]
			color = style.Theme.IconEmphasis.Color
			transparency = style.Theme.IconEmphasis.Transparency
			text = lastLocation
			textColorStyle = style.Theme.TextEmphasis
			iconSize = getIconSize(IconSize.Small)
			onActivated = callback
		elseif presenceEnum == Enums.PresenceTypes.InStudio then
			icon = dict[Enums.PresenceTypes.InStudio]
			color = style.Theme.TextDefault.Color
			transparency = style.Theme.TextDefault.Transparency
			text = localization.InStudio
			textColorStyle = style.Theme.TextMuted
			iconSize = getIconSize(IconSize.Small)
		else
			icon = dict[Enums.PresenceTypes.Offline]
			color = style.Theme.OfflineStatus.Color
			transparency = style.Theme.OfflineStatus.Transparency
			iconSize = 12
			text = localization.Offline
			textColorStyle = style.Theme.TextMuted
		end
	end

	return React.createElement(PlayerContext, {
		fontStyle = style.Font.CaptionBody,
		icon = icon,
		iconColor = color,
		iconSize = UDim2.fromOffset(iconSize, iconSize),
		iconTransparency = transparency,
		layoutOrder = 2,
		text = text,
		textColorStyle = textColorStyle,
		onActivated = onActivated,
	})
end

return contextualPresence