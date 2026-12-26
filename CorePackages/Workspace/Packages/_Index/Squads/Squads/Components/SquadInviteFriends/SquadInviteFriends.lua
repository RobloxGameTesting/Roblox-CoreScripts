local Squads = script:FindFirstAncestor("Squads")
local parent = Squads.Parent

local FriendsMenu = require(parent.FriendsMenu)
local NotificationModalsManager = require(parent.NotificationModalsManager)
local Promise = require(parent.Promise)
local UIBlox = require(parent.UIBlox)
local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local CoreGui = ReactFocusNavigation.EngineInterface.CoreGui
local FocusNavigationContext = ReactFocusNavigation.FocusNavigationContext
local FocusNavigationService = ReactFocusNavigation.FocusNavigationService
local FocusBehaviors = require(parent.FocusBehaviors)

local dependencies = require(Squads.dependencies)
local Constants = require(Squads.Common.Constants)
local InviteToParentChannel = require(Squads.Thunks.InviteToParentChannel)
local SquadInviteSourceEnum = require(Squads.Enums.SquadInviteSourceEnum)

local Cryo = dependencies.Cryo
local React = dependencies.React
local SharedFlags = dependencies.SharedFlags
local SquadsCoreConstants = require(parent.SquadsCore.Constants)

local SquadExternalContractContext = require(parent.SquadsCore.SquadExternalContractProvider).SquadExternalContractContext
local EventNames = require(parent.SquadsCore.EventNames)
local SquadPromptType = require(parent.SquadsCore.Enums).SquadPromptType
local useDispatch = dependencies.Hooks.useDispatch
local useCurrentSquadSelector = dependencies.Hooks.useCurrentSquadSelector
local useLocalization = dependencies.Hooks.useLocalization
local useStore = dependencies.Hooks.useStore
local useNavigation = dependencies.useNavigation
local useIsInviteButtonDisabled = require(Squads.Hooks.useIsInviteButtonDisabled)

local FriendsMenuFriendsList = FriendsMenu.FriendsMenuFriendsList
local FriendsMenuContextWrapper = FriendsMenu.FriendsMenuContextWrapper
local FriendsMenuSearch = FriendsMenu.FriendsMenuSearch
local FriendMenuType = FriendsMenu.FriendMenuType
local SelectedUsersScroller = FriendsMenu.SelectedUsersScroller
local SelectedUsersContext = FriendsMenu.SelectedUsersContext
local FFlagEnablePartyQuickStartButton = SharedFlags.FFlagEnablePartyQuickStartButton

local Images = UIBlox.App.ImageSet.Images
local useStyle = UIBlox.Core.Style.useStyle

local SquadInviteFriendsButton = require(script.Parent.SquadInviteFriendsButton)

local inviteToSquad = require(Squads.Thunks.inviteToSquad)

local function inviteSingleFriend() end

local v = {
	buttonText = "Add",
	onMultiInvite = function(_) end,
	participants = {},
	analyticsInfo = {},
	onRemoveCallback = function() end,
	preselectedUsers = nil,
	preselectedUsersUnremovable = false,
	onSelectedFriendsChanged = function() end,
	shouldHideFooterButton = nil,
}

local function SelectedFriendsListener(data)
	local selectedUsers = React.useContext(SelectedUsersContext)
	local selectedFriendsSize = selectedUsers.selectedFriendsSize
	local selectedFriends = selectedUsers.selectedFriends

	local callback = React.useCallback(function()
		if FFlagEnablePartyQuickStartButton and data.onMultiInvite then
			data.onMultiInvite(selectedFriends)
		else
			data.fallbackOnMultiInvite(selectedFriends)
		end
	end, { data.onMultiInvite, data.fallbackOnMultiInvite, selectedFriends })

	local isInviteButtonDisabled = useIsInviteButtonDisabled(
		selectedFriendsSize,
		selectedUsers.selectedFriends or {},
		selectedUsers.preselectedUsers or {}
	)

	React.useEffect(function()
		data.onSelectedFriendsChanged(not isInviteButtonDisabled, callback)
	end, { isInviteButtonDisabled, callback, data.onSelectedFriendsChanged })

	return nil
end

local function SquadInviteFriends(p)
	local joined = Cryo.Dictionary.join(v, p)

	local focusNavigation = React.useContext(FocusNavigationContext)
	local squadExternalContract = React.useContext(SquadExternalContractContext)

	local dispatch = useDispatch()
	local navigation = useNavigation()
	local store = useStore()

	local style = useStyle()
	local theme = style.Theme
	local state, setState = React.useState(0)
	local callback = React.useCallback(function(p)
		return p.getCanUsePlatformChat()
	end, {})
	local appPolicy = useAppPolicy(callback)

	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)

	local localUserId = useLocalUserId()

	local callback2 = React.useCallback(function(guiObject)
		setState(guiObject.AbsoluteSize.Y)
	end, { setState })

	local currentSquadSelector = useCurrentSquadSelector()
	local parentChannelId = if currentSquadSelector and currentSquadSelector.parentChannelId
		then currentSquadSelector.parentChannelId
		else ""

	local parentChannel = squadExternalContract.useGetConversationFromId(parentChannelId)

	local localization = useLocalization({
		user = "Feature.Squads.Description.User",
		youAddedMoreThanTwoToChat = "Feature.Squads.Description.YouAddedMoreThanTwoToChat",
		youAddedToChat = "Feature.Squads.Description.YouAddedToChat",
		youAddedTwoToChat = "Feature.Squads.Description.YouAddedTwoToChat",
	})

	local callback3 = React.useCallback(function(p)
		local union = Cryo.Dictionary.union({
			parentChannelId = parentChannelId,
			source = SquadInviteSourceEnum.SourceSquadInvitePage,
		}, p)

		squadExternalContract.fireSquadAnalytics(EventNames.SquadInvite, union)
	end, { parentChannelId, squadExternalContract.fireSquadAnalytics })

	local callback4 = React.useCallback(function(dict)
		local keys = Cryo.Dictionary.keys(dict)

		local displayName = dict[keys[1]].displayName

		local toastTitle

		if #keys > 2 then
			toastTitle = localization.youAddedMoreThanTwoToChat:gsub("{(.-)}", {
				username = displayName,
				userCountMinusOne = tostring(#keys - 1),
			})
		elseif #keys == 2 then
			local displayName2 = dict[keys[2]].displayName
			toastTitle = localization.youAddedTwoToChat:gsub("{(.-)}", {
				username1 = displayName,
				username2 = displayName2,
			})
		else
			toastTitle = localization.youAddedToChat:gsub("{(.-)}", { username = displayName })
		end

		NotificationModalsManager.SetUIBloxToast({
			iconImage = Images["icons/actions/friends/friendAdd"],
			toastTitle = toastTitle,
		})
	end, { localization.youAddedMoreThanTwoToChat, localization.youAddedToChat, localization.youAddedTwoToChat })

	local fallbackOnMultiInvite = React.useCallback(function(p)
		if not currentSquadSelector or not parentChannel then
			return
		end

		local keys = Cryo.Dictionary.keys(p)

		local set = Cryo.List.toSet(parentChannel.participants)

		local filtered = Cryo.List.filter(keys, function(key)
			return set[key] == nil
		end)

		local function fn()
			local filtered2 = Cryo.List.filter(parentChannel.participants, function(participant)
				return Cryo.List.find(keys, tostring(participant)) == nil and participant ~= localUserId
			end)

			local list = {}
			for _, v in ipairs(filtered2) do
				table.insert(
					list,
					squadExternalContract.removeUserFromParentChannel(dispatch, parentChannel.id, v)
				)
			end

			Promise.all(list):andThen(function()
				if #filtered > 0 then
					dispatch(InviteToParentChannel({
						dispatch = dispatch,
						onErrorCallback = function()
							if #filtered2 > 0 then
								navigation.pop()
							end
						end,
						onSuccessCallback = function(id: string)
							local flag = id ~= parentChannel.id
							dispatch(
								inviteToSquad(
									currentSquadSelector.squadId,
									id,
									localUserId,
									filtered,
									callback3,
									flag
								)
							)
							callback4(p)
							navigation.pop()
						end,
						parentChannel = parentChannel,
						squadExternalContext = squadExternalContract,
						userIds = filtered,
					}))
				else
					navigation.pop()
				end
			end)
		end

		if
			parentChannel.type == SquadsCoreConstants.CONVERSATION_CHANNEL_GROUP_TYPE
			and appPolicy
			and #filtered > 0
		then
			squadExternalContract.setSquadPrompt(store, {
				hideCancelButton = false,
				promptType = SquadPromptType.ConfirmInviteToSquad,
				onConfirm = function()
					fn()
				end,
			})
		else
			fn()
		end
	end, {
		currentSquadSelector,
		dispatch,
		navigation,
		parentChannel,
		callback3,
		callback4,
		squadExternalContract.setSquadPrompt,
		squadExternalContract.inviteToParentChannel,
		squadExternalContract.removeUserFromParentChannel,
		store,
		localUserId,
	})

	React.useEffect(function()
		if focusNavigation and ref.current ~= nil and ref2.current ~= nil then
			if focusNavigation then
				local default = FocusBehaviors.default(ref2.current)
				local current = ref.current
				focusNavigation:registerFocusBehavior(current, default)
				return function()
					focusNavigation:deregisterFocusBehavior(current, default)
				end
			end
		elseif ref.current ~= nil and ref2.current ~= nil then
			local focusNavigationService = FocusNavigationService.new(CoreGui)
			focusNavigationService:registerFocusBehavior(
				ref.current,
				FocusBehaviors.default(ref2.current)
			)
		end

		return function() end
	end, { focusNavigation })

	return React.createElement(
		FriendsMenuContextWrapper,
		{
			inviteSingleFriend = inviteSingleFriend,
			inviteMultiFriends =
				if FFlagEnablePartyQuickStartButton then joined.onMultiInvite else fallbackOnMultiInvite,
			isLoadingCustomParams = false,
			selectionLimit = Constants.SQUAD_PARTICIPANT_LIMIT - 1,
			preselectedUsers = if FFlagEnablePartyQuickStartButton
				then joined.preselectedUsers
				else parentChannel and parentChannel.participants and Cryo.List.filter(
					parentChannel.participants,
					function(participant)
						return participant ~= localUserId
					end
				),
			preselectedUsersUnremovable = if FFlagEnablePartyQuickStartButton then joined.preselectedUsersUnremovable
				elseif parentChannel
				then parentChannel.type == SquadsCoreConstants.CONVERSATION_CHANNEL_ONE_TO_ONE_TYPE or parentChannel.initiator ~= tostring(localUserId)
				else nil,

			onRemoveCallback = if FFlagEnablePartyQuickStartButton then joined.onRemoveCallback
				elseif parentChannel then function(p, displayName)
					if Cryo.List.find(parentChannel.participants, p) then
						squadExternalContract.setSquadPrompt(store, {
							bodyTextLocalizationProps = {
								displayName = displayName or localization.user,
							},
							hideCancelButton = true,
							promptType = SquadPromptType.RemoveFromParty,
						})
					end
				end
				else nil,
		},
		{
			SelectedFriendsListener = React.createElement(SelectedFriendsListener, {
				onMultiInvite = joined.onMultiInvite,
				fallbackOnMultiInvite = fallbackOnMultiInvite,
				onSelectedFriendsChanged = joined.onSelectedFriendsChanged,
			}),
			ContainerFrame = React.createElement("Frame", {
				Size = if joined.shouldHideFooterButton then UDim2.fromScale(1, 1) else UDim2.new(1, 0, 1, -52),
				BackgroundTransparency = 1,
				BackgroundColor3 = theme.BackgroundDefault.Color,
				BorderSizePixel = 0,
				ref = ref,
			}, {
				VerticalLayout = React.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					Padding = UDim.new(0, 16),
					SortOrder = Enum.SortOrder.LayoutOrder,
				}),
				SearchSelectFrame = React.createElement("Frame", {
					Size = UDim2.fromScale(1, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1,
					LayoutOrder = 0,
					[React.Change.AbsoluteSize] = callback2,
				}, {
					Padding = React.createElement("UIPadding", {
						PaddingLeft = UDim.new(0, 24),
						PaddingRight = UDim.new(0, 24),
						PaddingTop = UDim.new(0, 12),
					}),
					VerticalLayout = React.createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Vertical,
						Padding = UDim.new(0, 16),
						SortOrder = Enum.SortOrder.LayoutOrder,
					}),
					FriendsMenuSearch = React.createElement(FriendsMenuSearch, {
						layoutOrder = 0,
						size = UDim2.new(1, 0, 0, 36),
						focusElement = false,
						ref = ref2,
					}),
					SelectedUsersScroller = React.createElement(SelectedUsersScroller, {
						layoutOrder = 1,
						selectionLimit = Constants.SQUAD_PARTICIPANT_LIMIT - 1,
					}),
				}),
				FriendsList = React.createElement(FriendsMenuFriendsList, {
					size = UDim2.new(1, 0, 1, -state - 16),
					layoutOrder = 1,
					parentComponentName = Constants.SQUAD_INVITE_PARENT_COMPONENT,
					menuType = FriendMenuType.MultiSelect,
					isFullRowActivatable = true,
					backgroundTransparency = 1,
					disableSelectionParentManagement = true,
					disableListFocus = true,
				}),
			}),
			FriendsListButtonFrame = if joined.shouldHideFooterButton
				then nil
				else React.createElement("Frame", {
					AnchorPoint = Vector2.new(0, 1),
					Position = UDim2.fromScale(0, 1),
					Size = UDim2.new(1, 0, 0, 52),
					BackgroundTransparency = 1,
					BackgroundColor3 = theme.BackgroundContrast.Color,
					BorderSizePixel = 0,
				}, {
					Padding = React.createElement("UIPadding", {
						PaddingRight = UDim.new(0, 12),
						PaddingLeft = UDim.new(0, 12),
						PaddingBottom = UDim.new(0, 8),
						PaddingTop = UDim.new(0, 8),
					}),
					Button = React.createElement(SquadInviteFriendsButton, {
						buttonText = joined.buttonText,
						analyticsInfo = joined.analyticsInfo,
						partyStartedRef = joined.partyStartedRef,
					}),
				}),
		}
	)
end

return SquadInviteFriends