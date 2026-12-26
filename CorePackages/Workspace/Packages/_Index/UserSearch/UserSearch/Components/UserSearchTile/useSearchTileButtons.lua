local UserSearch = script:FindFirstAncestor("UserSearch")
local parent = UserSearch.Parent

local Dash = require(parent.Dash)

local UIBlox = require(parent.UIBlox)
local Images = UIBlox.App.ImageSet.Images
local useStyle = UIBlox.Core.Style.useStyle

local LocalTypes = require(UserSearch.Common.LocalTypes)
local useRelationshipSelector = require(script.Parent.useRelationshipSelector)
local EventNames = require(UserSearch.Analytics.EventNames)
local RoactUtils = require(parent.RoactUtils)
local SocialExperienceJoin = require(parent.SocialExperienceJoin)
local useJoinUserInExperience = SocialExperienceJoin.useJoinUserInExperience
local SocialLuaAnalytics = require(parent.SocialLuaAnalytics)
local Contexts = SocialLuaAnalytics.Analytics.Enums.Contexts
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local setCurrentToastMessage = require(parent.ToastRodux).Actions.SetCurrentToastMessage
local PresenceHelpers = require(UserSearch.Utils.PresenceHelpers)

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum

local FFlagUserSearchAddFocusActionsSupport = require(parent.SharedFlags).FFlagUserSearchAddFocusActionsSupport
local FFlagSocialPlayIarcRatingLogo = require(parent.SharedFlags).FFlagSocialPlayIarcRatingLogo
local FFlagUserSearchJoinPassStorePresence = require(UserSearch.Flags.FFlagUserSearchJoinPassStorePresence)
local useIsUserBlocked = require(script.Parent.useIsUserBlocked)

local friendsStoreChallengeNetwork = require(UserSearch.Networking.friendsStoreChallengeNetwork)
local friendsStore = require(parent.DataHydration).Friends.FriendsStore.get()
local enums = require(parent.DataHydration).Friends.Enums

local function useSearchTileButtons(data, callback)
	local dispatch = useDispatch()
	local relationshipSelector = useRelationshipSelector(data.userId)
	local style = useStyle()
	local isUserBlocked = useIsUserBlocked(data.userId)
	local joinUserInExperience = useJoinUserInExperience(data.userId, {
		analyticProps = { context = Contexts.PlayerSearch, subpage = data.subpage },

		presence = if FFlagUserSearchJoinPassStorePresence then data.userPresence else nil,
	})

	local icon
	if data.shouldUseCompactTiles then
		icon = Images["icons/common/plus_small"]
	else
		icon = Images["icons/actions/friends/friendAdd"]
	end
	local icon2
	if data.shouldUseCompactTiles then
		icon2 = Images["icons/common/plus_small"]
	else
		icon2 = Images["icons/actions/friends/friendpending"]
	end
	local iconscommonplay = Images["icons/common/play"]

	if isUserBlocked then
		return nil
	end

	if
		relationshipSelector.status == Enum.FriendStatus.Friend
		and data.shouldUseCompactTiles
		and PresenceHelpers.isUserInGame(data.userPresence)
	then
		return {
			{
				icon = iconscommonplay,
				isSecondary = false,
				isDisabled = (not FFlagSocialPlayIarcRatingLogo or not data.onPlayActivated)
					and joinUserInExperience.isLoading,
				onActivated = function()
					if FFlagSocialPlayIarcRatingLogo and data.onPlayActivated then
						data.onPlayActivated()
						return
					end
					joinUserInExperience.joinExperience()
				end,
				imageColor = style.Theme.ContextualPrimaryContent.Color,
				backgroundColor = style.Theme.OnlineStatus.Color,
				focusEventName = if FFlagUserSearchAddFocusActionsSupport and data.shouldAddFocusEventName
					then FocusNavigationEventNameEnum.HoldToPlay
					else nil,
			},
		}
	end

	if relationshipSelector.isMyself or relationshipSelector.status == Enum.FriendStatus.Friend then
		return nil
	end

	if relationshipSelector.status == Enum.FriendStatus.FriendRequestReceived then
		return {
			{
				icon = icon,
				isSecondary = false,
				isDisabled = false,
				focusEventName = if FFlagUserSearchAddFocusActionsSupport and data.shouldAddFocusEventName
					then FocusNavigationEventNameEnum.HoldToAcceptFriendRequest
					else nil,

				onActivated = function()
					local acceptFriendRequest = friendsStore.AcceptFriendRequest(data.userId)

					acceptFriendRequest:andThen(function()
						dispatch(setCurrentToastMessage({
							toastMessage = "Feature.Friends.Action.FriendAdded",
						}))
					end)
						:catch(function()
							dispatch(setCurrentToastMessage({
								toastMessage = "Feature.Toast.NetworkingError.SomethingIsWrong",
							}))
						end)
					if callback then
						callback(EventNames.PlayerFriendAccept)
					end
				end,
			},
		}
	elseif relationshipSelector.status == Enum.FriendStatus.FriendRequestSent then
		return {
			{
				icon = icon2,
				isSecondary = false,
				isDisabled = true,
				onActivated = Dash.noop(),
			},
		}
	end
	if not relationshipSelector.status or relationshipSelector.status == Enum.FriendStatus.NotFriend then
		return {
			{
				icon = icon,
				isSecondary = false,
				isDisabled = false,
				focusEventName = if FFlagUserSearchAddFocusActionsSupport and data.shouldAddFocusEventName
					then FocusNavigationEventNameEnum.HoldToAddFriend
					else nil,

				onActivated = function()
					local friendship = friendsStore.RequestFriendship(
						data.userId,
						enums.FriendshipOriginSourceType.PlayerSearch,
						nil,
						friendsStoreChallengeNetwork
					)

					friendship:andThen(function()
						dispatch(setCurrentToastMessage({
							toastMessage = "Feature.Friends.Action.FriendRequestSent",
						}))
					end)
						:catch(function()
							dispatch(setCurrentToastMessage({
								toastMessage = "Feature.Toast.NetworkingError.SomethingIsWrong",
							}))
						end)
					if callback then
						callback(EventNames.PlayerFriendRequest)
					end
				end,
			},
		}
	end

	return nil
end

return useSearchTileButtons