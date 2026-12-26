local Players = game:GetService("Players")

local UserRelationshipModals = script:FindFirstAncestor("UserRelationshipModals")
local parent = UserRelationshipModals.Parent

local React = require(parent.React)
local useEffect = React.useEffect
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch

local RobloxAppHooks = require(parent.RobloxAppHooks)
local useLocalUserId = RobloxAppHooks.useLocalUserId

local UserProfiles = require(parent.UserProfiles)

local friendsStore = require(parent.DataHydration).Friends.FriendsStore.get()
local enums = require(parent.DataHydration).Friends.Enums

local Analytics = require(UserRelationshipModals.Analytics)
local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization

local NotificationModalsManager = require(parent.NotificationModalsManager)

local PromptFriendRequestModal = require(script.Parent.PromptFriendRequestModal)

function triggerToast(toastTitle: string)
	NotificationModalsManager.SetUIBloxToast({
		toastTitle = toastTitle,
		sequenceNumber = DateTime.now().UnixTimestamp,
	})
end

local userProfileStore = UserProfiles.Stores.UserProfileStore.get()

local function PromptFriendRequestModalContainer(props)
	local dispatch = useDispatch()
	local localUserId = useLocalUserId()

	local fireAnalyticsEvent = Analytics.useUserRelationshipModalAnalytics(
		Analytics.RelationshipTypes.Friends,
		tonumber(localUserId) or 0,
		props.userId
	).fireAnalyticsEvent

	useEffect(function()
		fireAnalyticsEvent(Analytics.EventNames.ModalSeen)
	end, { fireAnalyticsEvent })

	local localization = useLocalization({
		friendRequestSent = "Feature.Friends.Action.FriendRequestSent",
		somethingWentWrong = "CommonUI.Messages.Response.SomethingWentWrong",
	})

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			local result = userProfileStore.fetchNamesByUserIds({ tostring(props.userId) })(p)
			local v = result and result.data and result.data[1]
			local names = v and v.names
			return {
				combinedName = if names then names.getCombinedName(p) else "",
				username = if names then names.getUsername() else "",
			}
		end)
	end, { props.userId })

	local signalState = SignalsReact.useSignalState(computed)

	local onSendClicked = React.useCallback(
		function()
			fireAnalyticsEvent(Analytics.EventNames.CreateActionPressed)

			local player = Players:GetPlayerByUserId(props.userId)
			if Players.LocalPlayer ~= nil and player ~= nil then
				local success = pcall(function()
					Players.LocalPlayer:RequestFriendship(player)
				end)
				triggerToast(if success then localization.friendRequestSent else localization.somethingWentWrong)
			else
				local friendship = friendsStore.RequestFriendship(
					tostring(props.userId),
					enums.FriendshipOriginSourceType.InGame
				)

				friendship:andThen(function()
					triggerToast(localization.friendRequestSent)
				end)
					:catch(function(_)
						triggerToast(localization.somethingWentWrong)
					end)
			end
			props.onClose()
		end,
		{
			localUserId,
			props.userId,
			dispatch,
			props.onClose,
			localization.friendRequestSent,
			localization.somethingWentWrong,
			fireAnalyticsEvent,
		}
	)

	return React.createElement(PromptFriendRequestModal, {
		userId = props.userId,
		displayName = signalState.combinedName,
		username = signalState.username,
		onClose = function()
			fireAnalyticsEvent(Analytics.EventNames.ModalClosed)
			props.onClose()
		end,
		onSendClicked = onSendClicked,
		inputDelay = props.inputDelay,
	})
end

return PromptFriendRequestModalContainer