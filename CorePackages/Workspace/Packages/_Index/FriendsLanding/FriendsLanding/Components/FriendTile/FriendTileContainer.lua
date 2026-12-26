local FriendsLanding = script:FindFirstAncestor("FriendsLanding")
local parent = FriendsLanding.Parent

local React = require(parent.React)
local UserProfiles = require(parent.UserProfiles)
local Dash = require(parent.Dash)
local DataHydration = require(parent.DataHydration)
local useSignalState = require(parent.SignalsReact).useSignalState
local Signals = require(parent.Signals)

local FriendTile = require(script.Parent.FriendTile)

local FFlagFriendsPageUserListEnabled = require(parent.SharedFlags).FFlagFriendsPageUserListEnabled
local FFlagEnableBlackbirdCheck = require(parent.SharedFlags).FFlagEnableBlackbirdCheck
local useIsRobloxSubscriber = UserProfiles.Hooks.useIsRobloxSubscriber

local trustedConnectionsStore = DataHydration.TrustedConnections.TrustedConnectionsStore.get()

local function FriendTileContainer(props)
	local userProfilesFetch
	if FFlagFriendsPageUserListEnabled then
		userProfilesFetch = nil
	else
		userProfilesFetch = UserProfiles.Hooks.useUserProfilesFetch({
			userIds = { props.user.id },
			query = UserProfiles.Queries.userProfilesFriendsLandingQueryByUserIds,
		})
	end

	local isRobloxSubscriber
	if FFlagEnableBlackbirdCheck then
		isRobloxSubscriber = useIsRobloxSubscriber(if props.user and props.user.id then props.user.id else nil)
	end

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			if props.user and props.user.id and props.user.id ~= "" then
				return (trustedConnectionsStore.getIsTrustedConnection(props.user.id).data(p))
			end
			return nil
		end)
	end, { if props.user then props.user.id else nil })

	local trustedConnection = useSignalState(computed)

	return React.createElement(
		FriendTile,
		Dash.join(props, {
			userProfile = if FFlagFriendsPageUserListEnabled then nil
				elseif userProfilesFetch.data then userProfilesFetch.data.userProfiles[1]
				else nil,
			trustedConnection = trustedConnection,
			isRobloxSubscriber = if FFlagEnableBlackbirdCheck then isRobloxSubscriber else nil,
		})
	)
end

return FriendTileContainer