local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent
local Players = game:GetService("Players")

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local SignalsReact = require(parent.SignalsReact)

local DataHydration = require(parent.DataHydration)
local Game = DataHydration.Game

local SduiChip = require(parent.SduiFoundation).SduiChip

local NavigationRodux = require(parent.NavigationRodux)
local NavigateDown = NavigationRodux.Thunks.NavigateDown
local AppPage = require(parent.RobloxAppEnums).AppPage

local DiscoveryAnalytics = require(parent.DiscoveryAnalytics)
local gameConnectionsPlayedChipClicked = DiscoveryAnalytics.Events.gameConnectionsPlayedChipClicked

local AvatarGroupType = Foundation.Enums.AvatarGroupType

local useLocalization = Localization.Hooks.useLocalization
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch

local SharedFlags = require(parent.SharedFlags)
local FFlagSignalsNavP3Dispatch = SharedFlags.FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local function ExperienceDetailsConnectionsPlayedChip(props)
	local layoutOrder = props.layoutOrder
	local universeId = props.universeId

	local dispatch = useDispatch()

	local signalState = SignalsReact.useSignalState(Game.getConnectionsPlayedStore(false).getConnectionsPlayed(universeId).data)

	local signalState2 = SignalsReact.useSignalState(Game.getGameInfoStore(false).getAndFetchGameInfo(universeId).data)

	local userIds = if signalState then signalState.userIds else {}
	local totalCount = if signalState then signalState.totalCount else 0

	local localization = useLocalization({
		connectionsPlayed = {
			"Feature.Friends.Label.FriendsPlayed",
			numberOfConnections = totalCount,
		},
		connectionsRecentlyPlayed = {
			"Feature.Friends.Label.FriendsRecentlyPlayed",
			numberOfConnections = totalCount,
		},
		connectionRecentlyPlayed = { "Feature.Friends.Label.FriendRecentlyPlayed" },
	})

	local onActivated = React.useCallback(function()
		local rootPlaceId = signalState2 and signalState2.rootPlaceId
		if rootPlaceId then
			gameConnectionsPlayedChipClicked({
				uid = tostring(Players.LocalPlayer and Players.LocalPlayer.UserId),
				universeId = universeId,
				placeId = tostring(rootPlaceId),
				totalConnections = totalCount,
			}, "ExperienceDetailsConnectionsPlayedChip")
		end

		local v = {
			name = AppPage.SocialProofVerticalUserListSheet,
			extraProps = {
				userIds = userIds,
				title = if totalCount == 1
					then localization.connectionRecentlyPlayed
					else localization.connectionsRecentlyPlayed,
			},
		}
		if FFlagSignalsNavP3Dispatch then
			navigationCommands.down(navigationCommands.fromLegacyPage(v))
		else
			dispatch(NavigateDown(v))
		end
	end, { dispatch, universeId, signalState2, totalCount, localization, Players.LocalPlayer })

	if totalCount == 0 then
		return nil
	end

	local connectionsPlayed = localization.connectionsPlayed

	local avatars = {}
	for i = 1, math.min(2, #userIds) do
		table.insert(avatars, userIds[i])
	end

	return React.createElement(SduiChip, {
		text = connectionsPlayed,
		leading = {
			type = "AvatarGroup",
			props = {
				avatars = avatars,
				type = AvatarGroupType.Stacked,
				max = 2,
			},
		},
		onActivated = onActivated,
		layoutOrder = layoutOrder,
	})
end

return React.memo(ExperienceDetailsConnectionsPlayedChip)