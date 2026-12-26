local UserSearch = script:FindFirstAncestor("UserSearch")
local parent = UserSearch.Parent

local React = require(parent.React)

local GameJoinCard = require(parent.GameJoinCard)
local Navigation = require(parent.Navigation)
local Enums = require(parent.FriendsNetworking).Enums
local PlayerContextualMenu = require(parent.PlayerContextualMenu)
local RobloxAppEnums = require(parent.RobloxAppEnums)
local RoactUtils = require(parent.RoactUtils)
local SharedFlags = require(parent.SharedFlags)
local SocialCommon = require(parent.SocialCommon)
local SocialLuaAnalytics = require(parent.SocialLuaAnalytics)

local FFlagSocialPlayIarcRatingLogo = SharedFlags.FFlagSocialPlayIarcRatingLogo

local LocalTypes = require(UserSearch.Common.LocalTypes)
local PresenceHelpers = require(UserSearch.Utils.PresenceHelpers)
local toJoinCardPresence = require(UserSearch.Utils.toJoinCardPresence)

local AppPage = RobloxAppEnums.AppPage
local Contexts = SocialLuaAnalytics.Analytics.Enums.Contexts
local DesktopGameJoinCardContainer = GameJoinCard.DesktopGameJoinCardContainer
local GameJoinCardTTI = GameJoinCard.Telemetry.GameJoinCardTTI
local JoinCardSurface = GameJoinCard.JoinCardSurface
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useJoinCardSurface = GameJoinCard.useJoinCardSurface
local useNavigation = Navigation.useNavigation
local usePlayerNameWithPlatform = GameJoinCard.usePlayerNameWithPlatform

local function SearchTileDesktopJoinCardPopover(props)
	local combinedName = ""
	local platformName = ""
	local platformProfileId
	if FFlagSocialPlayIarcRatingLogo then
		local playerNameWithPlatform = usePlayerNameWithPlatform(props.userId)
		combinedName = playerNameWithPlatform.combinedName or ""
		platformName = playerNameWithPlatform.platformName or ""
		platformProfileId = playerNameWithPlatform.platformProfileId
	end

	return React.createElement(DesktopGameJoinCardContainer, {
		layoutOrder = 1,
		playerName = combinedName,
		platformName = platformName,
		platformProfileId = platformProfileId,
		universeId = props.presence.universeId,
		experienceName = props.presence.lastLocation,
		userId = props.userId,
		presence = props.presence,
		anchorRef = props.anchorRef,
		isOpen = true,
		onClose = props.onClose,
		showGamepadJoinFocus = props.isConsole,
		isConsole = props.isConsole,
		joinSource = props.joinSource,
	})
end

local function useSearchTileJoinCard(props)
	local userId = props.userId
	local subpage = props.subpage
	local navigation = useNavigation()
	local dispatch = useDispatch()
	local joinCardSurface = useJoinCardSurface()
	local ref = React.useRef(nil)
	local state, setState = React.useState(false)

	local userInGame = PresenceHelpers.isUserInGame(props.userPresence)
	local presence = React.useMemo(function()
		return if props.userPresence ~= nil and userInGame then toJoinCardPresence(props.userPresence, userId) else nil
	end, { props.userPresence, userInGame, userId })

	React.useEffect(function()
		if not userInGame then
			setState(false)
		end
	end, { userInGame })

	React.useEffect(function()
		setState(false)
	end, { userId })

	local joinSource = React.useMemo(function()
		return { surface = Contexts.PlayerSearch, subpage = subpage }
	end, { subpage })

	local onClose = React.useCallback(function()
		setState(false)
	end, {})

	local onPlayActivated = React.useCallback(function()
		if presence == nil then
			return
		end
		local surface = joinCardSurface.surface
		if surface == JoinCardSurface.MobileSheet then
			GameJoinCardTTI.trackMobileCardClickStart()
			navigation.navigate(AppPage.GameJoinCard, {
				userId = userId,
				presence = presence,
				joinSource = joinSource,
			})
			return
		end
		if surface == JoinCardSurface.ConsoleMenu then
			dispatch(PlayerContextualMenu.openPlayerContextualMenu({
				subjectUserId = userId,
				subjectPresence = SocialCommon.Utils.toSubjectPresence(presence),
				robloxFriendshipStatus = Enum.FriendStatus.Friend,
				friendshipOriginSourceType = Enums.FriendshipOriginSourceType.PlayerSearch.rawValue(),
			}))
			return
		end
		setState(function(flag: boolean)
			return not flag
		end)
	end, { joinCardSurface.surface, navigation, dispatch, userId, joinSource, presence })

	local popover
	if state and presence ~= nil and joinCardSurface.surface == JoinCardSurface.DesktopPopover then
		popover = React.createElement(SearchTileDesktopJoinCardPopover, {
			userId = userId,
			presence = presence,
			anchorRef = ref,
			onClose = onClose,
			isConsole = joinCardSurface.isConsoleCard,
			joinSource = joinSource,
		})
	end

	return {
		onPlayActivated = onPlayActivated,
		anchorRef = ref,
		popover = popover,
	}
end

return useSearchTileJoinCard