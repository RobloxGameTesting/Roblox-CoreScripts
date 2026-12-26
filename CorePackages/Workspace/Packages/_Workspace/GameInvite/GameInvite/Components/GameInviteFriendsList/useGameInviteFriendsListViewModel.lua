local GameInvite = script:FindFirstAncestor("GameInvite")
local parent = GameInvite.Parent
local React = require(parent.React)
local FriendsMenu = require(parent.FriendsMenu)
local UserList = require(parent.UserList)
local DataHydration = require(parent.DataHydration)
local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy

local GameInviteConstants = require(GameInvite.GameInviteConstants)
local gameInviteModalType = require(GameInvite.gameInviteModalType)
local GameDetailsContext = require(GameInvite.Context.GameDetailsContext)
local GameInviteFriendRow = require(script.Parent.GameInviteFriendRow)
local GameInviteFriendsListView = require(script.Parent.GameInviteFriendsListView)
local canShareGameInviteLink = require(script.Parent.canShareGameInviteLink)
local useGameInviteJoinCard = require(script.Parent.useGameInviteJoinCard)
local isJoinExpected = require(GameInvite.utils.isJoinExpected)
local isInThisServer = require(GameInvite.utils.isInThisServer)
local isJoinVisible = require(GameInvite.utils.isJoinVisible)
local shouldShowJoinCta = require(GameInvite.utils.shouldShowJoinCta)
local FFlagGameInviteHidePresenceInOtherExperience = require(GameInvite.Flags.FFlagGameInviteHidePresenceInOtherExperience)
local FFlagGameInviteInExpJoinCta = require(GameInvite.Flags.FFlagGameInviteInExpJoinCta)
local FFlagGameInviteInExpLivePresence = require(GameInvite.Flags.FFlagGameInviteInExpLivePresence)
local FFlagGameInviteInExpRefetchOnPresenceEvent = require(GameInvite.Flags.FFlagGameInviteInExpRefetchOnPresenceEvent)
local FFlagGameInviteEnableJoinForPioneer = require(parent.SharedFlags).FFlagGameInviteEnableJoinForPioneer
local FFlagInviteFriendsListAddEmptyState = require(parent.SharedFlags).FFlagInviteFriendsListAddEmptyState
local NotificationsCommon = require(parent.NotificationsCommon)

local useRefetchOnlineFriendsOnPresenceEvent = if FFlagGameInviteInExpRefetchOnPresenceEvent or FFlagGameInviteEnableJoinForPioneer
	then require(script.Parent.useRefetchOnlineFriendsOnPresenceEvent)
	else nil

local FFlagUserListHideNotJoinableJoin = require(parent.SharedFlags).FFlagUserListHideNotJoinableJoin

local isPioneerLaunch = if FFlagUserListHideNotJoinableJoin then require(parent.PioneerUtils).isPioneerLaunch else nil

local User = UserList.Enums.EntityType.User

local function ignoreRowSelection() end

local function getEmptyState(
	isFriendsListFetchFailed: boolean?,
	isFetchingFriends: boolean?,
	hasFriends: boolean?,
	len: number
): string? -- 1 equivalent call inferred from this helper
	if isFriendsListFetchFailed then
		return "LoadFailed"
	elseif isFetchingFriends then
		return nil
	elseif not hasFriends then
		return "NoFriends"
	elseif len == 0 then
		return "NoSearchResults"
	end
	return nil
end

local function createJoinCtaConfig(friendsById, onActivated)
	local isGameInviteJoinForPioneerEnabled = NotificationsCommon.isGameInviteJoinForPioneerEnabled
	return {
		supportedActions = { "JoinExperience" },
		primaryCtaMinWidth = GameInviteConstants.Layout.JoinCtaMinWidth,
		primaryCtaMaxWidth = GameInviteConstants.Layout.JoinCtaMaxWidth,
		enableJoinabilityCheck = if FFlagUserListHideNotJoinableJoin and isPioneerLaunch() then true else nil,
		join = {
			onActivated = onActivated,
			isVisible = function(p)
				if FFlagGameInviteHidePresenceInOtherExperience and isGameInviteJoinForPioneerEnabled then
					return isJoinVisible(p, game.JobId)
				end
				return not isInThisServer(p, game.JobId)
			end,

			isJoinExpected = function(key: string, p)
				if FFlagGameInviteHidePresenceInOtherExperience and isGameInviteJoinForPioneerEnabled then
					return (isJoinVisible(p, game.JobId))
				end
				return (isJoinExpected(p, friendsById[key], game.JobId))
			end,
		},
	}
end

local function useJoinCtaConfig(friendsById, gameDetails, open)
	local result = shouldShowJoinCta(gameDetails)
	return React.useMemo(function()
		return if result then createJoinCtaConfig(friendsById, open) else nil
	end, { result, friendsById, open })
end

local function useGameInviteFriendsListViewModel(p)
	local isGameInviteJoinForPioneerEnabled = NotificationsCommon.isGameInviteJoinForPioneerEnabled
	local friendsList = React.useContext(FriendsMenu.FriendsListContext)
	local friends = friendsList.friends
	local gameDetails = React.useContext(GameDetailsContext)
	local appPolicy = useAppPolicy(function(p)
		return p.getExperienceInviteShareLinkEnabled()
	end)
	if FFlagGameInviteInExpLivePresence or isGameInviteJoinForPioneerEnabled then
		React.useEffect(function()
			DataHydration.Friends.FriendsStore.get().RefetchOnlineFriends()
		end, {})
	end

	local result = React.useMemo(function()
		local entities = {}
		local friendsById = {}
		for _, friend in friends do
			if friend.isLoadingPlaceholder or friendsById[friend.id] ~= nil then
				continue
			end
			table.insert(entities, { id = friend.id, type = User })
			friendsById[friend.id] = friend
		end
		return { entities = entities, friendsById = friendsById }
	end, { friends })

	local friendsById = result.friendsById
	if FFlagGameInviteInExpRefetchOnPresenceEvent or isGameInviteJoinForPioneerEnabled then
		useRefetchOnlineFriendsOnPresenceEvent(friendsById)
	end

	local gameInviteJoinCard
	if FFlagGameInviteInExpJoinCta or isGameInviteJoinForPioneerEnabled then
		gameInviteJoinCard = useGameInviteJoinCard(tostring(game.GameId), game.JobId)
	end

	local joinCtaConfig
	if FFlagGameInviteInExpJoinCta or isGameInviteJoinForPioneerEnabled then
		joinCtaConfig = useJoinCtaConfig(friendsById, gameDetails, gameInviteJoinCard.open)
	end

	local renderRow = React.useCallback(
		function(createRow, p, rowNumber: number)
			local friend = friendsById[p.id]
			if friend == nil then
				return nil
			end
			return React.createElement(GameInviteFriendRow, {
				createRow = createRow,
				friend = friend,
				rowNumber = rowNumber,
			})
		end,
		{ friendsById }
	)

	local fetchMoreFriends = friendsList.fetchMoreFriends
	local callback = React.useCallback(function()
		fetchMoreFriends()
	end, { fetchMoreFriends })

	return {
		layoutOrder = p.layoutOrder,
		size = p.size,
		entities = result.entities,
		renderRow = renderRow,
		onRowSelected = ignoreRowSelection,
		onEndReached = if fetchMoreFriends and friendsList.searchFriendsString == "" then callback else nil,
		showShareGameInviteLink = canShareGameInviteLink(game.GameId, gameDetails, appPolicy),
		ctaConfig = if FFlagGameInviteInExpJoinCta or isGameInviteJoinForPioneerEnabled then joinCtaConfig else nil,
		joinCard = if (FFlagGameInviteInExpJoinCta or isGameInviteJoinForPioneerEnabled) and joinCtaConfig ~= nil
			then gameInviteJoinCard
			else nil,

		emptyState = if FFlagInviteFriendsListAddEmptyState
			then getEmptyState( -- inferred equivalent call
				friendsList.isFriendsListFetchFailed,
				friendsList.isFetchingFriends,
				friendsList.hasFriends,
				#friends
			)
			else nil,
	}
end

return useGameInviteFriendsListViewModel