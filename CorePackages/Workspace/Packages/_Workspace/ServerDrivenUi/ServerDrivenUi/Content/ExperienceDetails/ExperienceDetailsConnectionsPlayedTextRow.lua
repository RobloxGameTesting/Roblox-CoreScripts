local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent
local Players = game:GetService("Players")

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local DataHydration = require(parent.DataHydration)
local SignalsReact = require(parent.SignalsReact)
local RoactUtils = require(parent.RoactUtils)
local DiscoveryAnalytics = require(parent.DiscoveryAnalytics)
local gameConnectionsPlayedChipClicked = DiscoveryAnalytics.Events.gameConnectionsPlayedChipClicked

local SduiSharedContent = require(parent.SduiSharedContent)
local SduiTextAccessoryRow = SduiSharedContent.SduiTextAccessoryRow

local AvatarGroupType = Foundation.Enums.AvatarGroupType
local InputSize = Foundation.Enums.InputSize
local AppPage = require(parent.RobloxAppEnums).AppPage
local Game = DataHydration.Game
local useTokens = Foundation.Hooks.useTokens

local useLocalization = Localization.Hooks.useLocalization
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useDeviceType = require(parent.RobloxAppHooks).useDeviceType
local RobloxAppEnums = require(parent.RobloxAppEnums)
local DeviceType = RobloxAppEnums.DeviceType
local navigateDown = require(parent.NavigationRodux).Thunks.NavigateDown

local SharedFlags = require(parent.SharedFlags)

local FFlagSignalsNavP3Dispatch = SharedFlags.FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local function ExperienceDetailsConnectionsPlayedTextRow(props)
	local layoutOrder = props.layoutOrder
	local universeId = props.universeId
	local name = props.name

	local tokens = useTokens()
	local dispatch = useDispatch()
	local deviceType = useDeviceType()
	local isPhone = deviceType == DeviceType.Phone

	local connectionsPlayedStore = Game.getConnectionsPlayedStore(false)
	local signalState = SignalsReact.useSignalState(connectionsPlayedStore.getConnectionsPlayed(universeId).data)
	local signalState2 = SignalsReact.useSignalState(Game.getGameInfoStore(false).getAndFetchGameInfo(universeId).data)

	local userIds = if signalState then signalState.userIds else {}
	local v = if signalState then signalState.totalCount else #userIds

	local localization = useLocalization({
		connectionsRecentlyPlayed = {
			"Feature.Friends.Label.FriendsRecentlyPlayed",
			numberOfConnections = v,
		},
		connectionRecentlyPlayed = { "Feature.Friends.Label.FriendRecentlyPlayed" },

		playedByUserAndOthersPlural = {
			"Feature.Friends.Label.PlayedByUserAndOthers.FriendsRename",
			name = name or "",
			numOfOthers = v - 1,
		},
		playedByUserAndOneOther = {
			"Feature.Friends.Label.PlayedByUserAndOneOther.FriendsRename",
			name = name or "",
		},
		playedByUser = {
			"Feature.Friends.Label.PlayedByUser",
			name = name or "",
		},
	})

	local text
	if name and name ~= "" then
		text = if v == 1
			then localization.playedByUser
			elseif v == 2
			then localization.playedByUserAndOneOther
			else localization.playedByUserAndOthersPlural
	elseif v == 1 then
		text = localization.connectionRecentlyPlayed
	else
		text = localization.connectionsRecentlyPlayed
	end

	local rootPlaceId = signalState2 and signalState2.rootPlaceId

	local onActivated = React.useCallback(
		function()
			if rootPlaceId then
				gameConnectionsPlayedChipClicked({
					uid = tostring(Players.LocalPlayer and Players.LocalPlayer.UserId),
					universeId = universeId,
					placeId = tostring(rootPlaceId),
					totalConnections = v,
				}, "ExperienceDetailsConnectionsPlayedChip")
			end

			local v2 = {
				name = AppPage.SocialProofVerticalUserListSheet,
				extraProps = {
					userIds = userIds,
					title =
						if v == 1 then localization.connectionRecentlyPlayed else localization.connectionsRecentlyPlayed,
				},
			}
			if FFlagSignalsNavP3Dispatch then
				navigationCommands.down(navigationCommands.fromLegacyPage(v2))
			else
				dispatch(navigateDown(v2))
			end
		end,
		{ dispatch, universeId, rootPlaceId, userIds, v, localization, Players.LocalPlayer }
	)

	local avatars = React.useMemo(function()
		return { table.unpack(userIds, 1, math.min(2, #userIds)) }
	end, { userIds })

	local surface_ = if isPhone then tokens.Color.Surface.Surface_100 else tokens.Color.Surface.Surface_0

	local leading = React.useMemo(function()
		return {
			type = "AvatarGroup",
			avatars = avatars,
			groupType = AvatarGroupType.Stacked,
			max = 2,
			size = InputSize.XSmall,
			backplateStyle = surface_,
		}
	end, { avatars, surface_ })

	local fontStyle = React.useMemo(function()
		return { FontSize = tokens.FontSize.FontSize_300 }
	end, { tokens })

	if v == 0 then
		return nil
	end

	return React.createElement(SduiTextAccessoryRow, {
		text = text,
		leading = leading,
		gap = tokens.Gap.Small,
		fontStyle = fontStyle,
		onActivated = onActivated,
		layoutOrder = layoutOrder,
		testId = "--experience-details-connections-played-text-row",
	})
end

return React.memo(ExperienceDetailsConnectionsPlayedTextRow)