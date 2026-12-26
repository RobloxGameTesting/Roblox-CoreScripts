local SocialServerDrivenUi = script:FindFirstAncestor("SocialServerDrivenUi")
local parent = SocialServerDrivenUi.Parent

local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local Foundation = require(parent.Foundation)
local SduiCoreSystem = require(parent.SduiCoreSystem)
local SignalsReact = require(parent.SignalsReact)
local SharedFlags = require(parent.SharedFlags)

local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch

local firePlayerFriendAddTelemetry = require(SocialServerDrivenUi.Analytics.firePlayerFriendAddTelemetry)
local SduiRequestFriendshipAction = require(SocialServerDrivenUi.Actions.SduiRequestFriendshipAction)
local getCurrentUserId = require(SocialServerDrivenUi.Common.getCurrentUserId)
local friendsStore = require(parent.DataHydration).Friends.FriendsStore
local friendsStoreChallengeNetwork = require(SocialServerDrivenUi.Networking.friendsStoreChallengeNetwork)
local setCurrentToastMessage = require(parent.ToastRodux).Actions.SetCurrentToastMessage
local Enums = require(parent.FriendsNetworking).Enums

local SduiActionType = SduiCoreSystem.SduiActionType

local IconButton = Foundation.IconButton
local enums = Foundation.Enums

local FFlagSduiSearchPeoplePlayerTileTelemetry = SharedFlags.FFlagSduiSearchPeoplePlayerTileTelemetry

local FFlagSduiFriendRequestButtonHideForSelf = require(SocialServerDrivenUi.Flags.FFlagSduiFriendRequestButtonHideForSelf)

local Small = enums.InputSize.Small
local rawValue = Enums.FriendshipOriginSourceType.PlayerSearch.rawValue()

local function SduiFriendRequestButton(props)
	local userId = props.userId
	local dispatch = useDispatch()

	local signalState = SignalsReact.useSignalState(friendsStore.get().GetFriendshipStatus(userId or "").data)

	local isFriendRequestSent = signalState == Enum.FriendStatus.FriendRequestSent
		or signalState == Enum.FriendStatus.FriendRequestReceived

	local onActivated = React.useCallback(
		function()
			if isFriendRequestSent or userId == nil then
				return
			end

			if props.sduiContext then
				SduiRequestFriendshipAction({
					actionType = SduiActionType.RequestFriendship,
					actionParams = { targetUserId = userId, source = props.source },
				}, props.analyticsContext, props.sduiContext)
				return
			end

			local v
			if typeof(props.source) == "string" and props.source ~= "" then
				v = props.source
			else
				v = rawValue
			end

			friendsStore.get().RequestFriendship(userId, v, nil, friendsStoreChallengeNetwork)
				:andThen(function()
					dispatch(setCurrentToastMessage({
						toastMessage = "Feature.Friends.Action.FriendRequestSent",
						isLocalized = false,
					}))
				end)
				:catch(function(_)
					dispatch(setCurrentToastMessage({
						toastMessage = "Feature.Toast.NetworkingError.SomethingIsWrong",
						isLocalized = false,
					}))
				end)

			if FFlagSduiSearchPeoplePlayerTileTelemetry then
				firePlayerFriendAddTelemetry(userId, props.analyticsContext, props.sduiContext)
			end
		end,
		{
			isFriendRequestSent,
			userId,
			props.source,
			dispatch,
			props.analyticsContext,
			props.sduiContext,
		}
	)

	if signalState == nil or signalState == Enum.FriendStatus.Friend then
		return nil
	end

	if FFlagSduiFriendRequestButtonHideForSelf and userId ~= nil and userId == getCurrentUserId() then
		return nil
	end

	return React.createElement("TextButton", {
		AutomaticSize = Enum.AutomaticSize.XY,
		BackgroundTransparency = 1,
		Text = "",
		LayoutOrder = props.layoutOrder,
		Visible = props.visible == nil or props.visible,
	}, {
		Button = React.createElement(IconButton, {
			icon = "icons/common/plus_small",
			variant = enums.ButtonVariant.OverMedia,
			isDisabled = isFriendRequestSent,
			isCircular = true,
			size = props.size or Small,

			onActivated = onActivated,
		}),
	})
end

return React.memo(SduiFriendRequestButton)