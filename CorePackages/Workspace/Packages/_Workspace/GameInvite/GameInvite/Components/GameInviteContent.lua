local GameInvite = script:FindFirstAncestor("GameInvite")
local Components = GameInvite.Components
local Context = GameInvite.Context
local parent = GameInvite.Parent

local FriendsMenu = require(parent.FriendsMenu)
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)
local NotificationsCommon = require(parent.NotificationsCommon)
local DeviceInfo = NotificationsCommon.DeviceInfo
local RoactUtils = require(parent.RoactUtils)

local FriendsMenuFriendsList = FriendsMenu.FriendsMenuFriendsList
local InviteFriendContext = FriendsMenu.InviteFriendContext
local FriendsMenuContextWrapper = FriendsMenu.FriendsMenuContextWrapper
local FriendsMenuSearch = FriendsMenu.FriendsMenuSearch
local FriendMenuType = FriendsMenu.FriendMenuType

local GameInviteAnalyticsManager = require(GameInvite.analytics.GameInviteAnalyticsManager)
local GameInviteTitle = require(Components.GameInviteTitle)
local GameInviteRewardsBanner = require(Components.GameInviteRewardsBanner)
local GameInviteCustomText = require(Components.GameInviteCustomText)

local GameInviteFriendsListContainer = require(Components.GameInviteFriendsList.GameInviteFriendsListContainer)
local FriendsAllowedToggleContainer = require(Components.FriendsAllowedToggle.FriendsAllowedToggleContainer)
local GameInviteConstants = require(GameInvite.GameInviteConstants)

local GameInviteModalLayoutContext = require(Context.GameInviteModalLayoutContext)
local GameDetailsContext = require(Context.GameDetailsContext)
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector

local GetFFlagEnableCommonFriendsMenu = require(parent.SharedFlags).GetFFlagEnableCommonFriendsMenu
local GetFFlagEnableGameInviteRewardsBanner = require(parent.SharedFlags).GetFFlagEnableGameInviteRewardsBanner
local result = require(parent.Loggers).Logger:new(script.Name)
local GetRewardMetadata = require(GameInvite.Requests.GetRewardMetadata)
local FFlagGameInviteInExpUserListRenderer = require(GameInvite.Flags.FFlagGameInviteInExpUserListRenderer)
local FFlagGameInviteHidePresenceOnLegacyList = require(parent.SharedFlags).FFlagGameInviteHidePresenceOnLegacyList
local isPioneerEnabledLegacyInviteFriendsList = require(GameInvite.utils.isPioneerEnabledLegacyInviteFriendsList)
local FFlagGameInviteLegacyListJoin = require(parent.SharedFlags).FFlagGameInviteLegacyListJoin
local shouldShowJoinCta = require(GameInvite.utils.shouldShowJoinCta)
local getOwnedVipServerId = require(GameInvite.utils.getOwnedVipServerId)

local InGamePrivateServersInvitesExperimentation = require(parent.SocialExperiments).InGamePrivateServersInvitesExperimentation

local GameInviteLegacyJoinButton =
	if FFlagGameInviteLegacyListJoin then require(Components.GameInviteLegacyJoinButton) else nil

local useGameInviteJoinCard = require(Components.GameInviteFriendsList.useGameInviteJoinCard)
local joinFriendFromExperience = require(Components.GameInviteFriendsList.joinFriendFromExperience)

local GameInvitePresenceHiddenFriendsList =
	if FFlagGameInviteHidePresenceOnLegacyList then require(Components.GameInvitePresenceHiddenFriendsList) else nil

local SidePadding = GameInviteConstants.Layout.SidePadding
local TitleHeight = GameInviteConstants.Layout.TitleHeight

local function GameInviteLegacyJoinCardPortal(props)
	local overlay = Foundation.Hooks.useOverlay()
	local joinCard = props.joinCard
	local cardComponent = joinCard.cardComponent
	if overlay == nil or cardComponent == nil then
		return nil
	end
	return ReactRoblox.createPortal({
		GameInviteLegacyJoinCard = React.createElement(cardComponent, {
			userId = joinCard.userId,
			onJoin = props.onJoin,
			onClose = joinCard.close,
		}),
	}, overlay)
end

local function fn(p)
	local isGameInviteJoinForPioneerEnabled = NotificationsCommon.isGameInviteJoinForPioneerEnabled
	local gameInviteModalLayout = React.useContext(GameInviteModalLayoutContext)
	local gameDetails = React.useContext(GameDetailsContext)
	local rewardMetadata, setRewardMetadata = React.useState(nil)
	if GetFFlagEnableGameInviteRewardsBanner() then
		React.useEffect(function()
			if game.GameId > 0 then
				GetRewardMetadata():andThen(function(p)
					if p.responseBody and p.responseBody.name and p.responseBody.description then
						setRewardMetadata(p.responseBody)
					end
				end):catch(function(err)
					result:error(`Error fetching reward metadata: {err}`)
				end)
			end
		end, {})
	end

	local vipServerId, setVipServerId = React.useState(nil)
	React.useEffect(function()
		if not InGamePrivateServersInvitesExperimentation.isOwnershipCheckEnabled then
			return
		end
		local flag = true

		getOwnedVipServerId():andThen(function(p: number?)
			if flag and p ~= nil then
				setVipServerId(p)
				InGamePrivateServersInvitesExperimentation.logExposure()
			end
		end)
		return function()
			flag = false
		end
	end, {})
	local state, onHeightChanged = React.useState(0)

	local joinCard
	local onJoin
	local callback

	if
		FFlagGameInviteLegacyListJoin
		and not isGameInviteJoinForPioneerEnabled
		and isPioneerEnabledLegacyInviteFriendsList()
	then
		local gameId = tostring(game.GameId)
		local jobId = game.JobId

		local gameInviteJoinCard = useGameInviteJoinCard(gameId, jobId)
		local open = gameInviteJoinCard.open
		local join = gameInviteJoinCard.join
		joinCard = gameInviteJoinCard

		onJoin = React.useCallback(function(p)
			if p.universeId == gameId then
				join(p)
			end
		end, { join, gameId })

		callback = React.useCallback(function(p, layoutOrder: number)
			return React.createElement(GameInviteLegacyJoinButton, {
				userId = p.id,
				universeId = gameId,
				jobId = jobId,
				layoutOrder = layoutOrder,
				onJoin = open,
			})
		end, { open, gameId, jobId })
	end

	local result2 = useSelector(function(p)
		return p.TopBar
	end)

	local console = DeviceInfo.isConsole()
	local isCompact = gameInviteModalLayout.modalMode == "compact"
	local promptMessage = gameDetails.promptMessage
	local v = promptMessage and #promptMessage > 0

	local v2 = TitleHeight + 12

	local flag = not isCompact and not console

	if flag then
		v2 += 48
	end
	if v then
		v2 += 48
	end
	if state > 0 then
		v2 += state + 12
	end

	local yOffset = TitleHeight
	local v3
	if not gameDetails.isCoreScript and result2 and result2.statusBarHeight then
		v3 = true
	else
		v3 = false
	end

	if v3 and result2 then
		v2 += result2.statusBarHeight
		yOffset += result2.statusBarHeight
	end

	local props = {
		layoutOrder = if InGamePrivateServersInvitesExperimentation.isInTreatment() then 4 else 3,
		size = UDim2.new(1, 0, 1, -v2),
		parentComponentName = GameInviteConstants.ParentComponentName,
		menuType = FriendMenuType.SingleSelect,
		gameDetailsData = gameDetails,
		disableSelectionParentManagement = p.disableSelectionParentManagement,
		renderJoinButton = if callback and shouldShowJoinCta(gameDetails) then callback else nil,
	}

	return React.createElement("Frame", {
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, 0),
	}, {
		UIPadding = React.createElement("UIPadding", {
			PaddingBottom = UDim.new(0, 8),
			PaddingTop = UDim.new(0, 8),
		}),
		UIListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			Padding = UDim.new(0, 12),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Top,
		}),
		TitleContainer = React.createElement("Frame", {
			BorderSizePixel = 0,
			BackgroundTransparency = 1,
			LayoutOrder = 0,
			Size = UDim2.new(1, 0, 0, yOffset),
		}, {
			GameInviteTitle = React.createElement(GameInviteTitle, {
				layoutOrder = 0,
				size = UDim2.new(1, 0, 0, TitleHeight),
				hideCloseButton = p.hideCloseButton,
			}),
		}),
		FriendsAllowedToggle = if InGamePrivateServersInvitesExperimentation.isInTreatment() and vipServerId ~= nil
			then React.createElement(FriendsAllowedToggleContainer, {
				vipServerId = vipServerId,
				layoutOrder = 1,
				onHeightChanged = onHeightChanged,
			})
			else nil,

		SearchBox = flag and React.createElement("Frame", {
			BorderSizePixel = 0,
			BackgroundTransparency = 1,
			LayoutOrder = if InGamePrivateServersInvitesExperimentation.isInTreatment() then 2 else 1,
			Size = UDim2.new(1, 0, 0, 36),
		}, {
			UIPadding = React.createElement("UIPadding", {
				PaddingLeft = UDim.new(0, SidePadding),
				PaddingRight = UDim.new(0, SidePadding),
			}),
			UIListLayout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				Padding = UDim.new(0, 12),
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Top,
			}),
			FriendsMenuSearch = React.createElement(FriendsMenuSearch, {
				layoutOrder = 1,
				size = UDim2.new(1, 0, 0, 36),
				focusElement = false,
				onFocus = function()
					GameInviteAnalyticsManager:onSearchFocused()
				end,
			}),
		}) or nil,
		CustomTextContainer = v and React.createElement(GameInviteCustomText, {
			layoutOrder = if InGamePrivateServersInvitesExperimentation.isInTreatment() then 3 else 2,
			size = UDim2.new(1, 0, 0, 36),
			promptMessage = promptMessage,
		}) or nil,
		RewardsBanner = GetFFlagEnableGameInviteRewardsBanner()
			and rewardMetadata ~= nil
			and React.createElement(GameInviteRewardsBanner, {
				layoutOrder = if InGamePrivateServersInvitesExperimentation.isInTreatment() then 3 else 2,
				rewardMetadata = rewardMetadata,
			})
			or nil,
		FriendsList = if (FFlagGameInviteInExpUserListRenderer or isGameInviteJoinForPioneerEnabled) and gameDetails.trigger == GameInviteConstants.Triggers.GameMenu
			then React.createElement(GameInviteFriendsListContainer, {
				layoutOrder = if InGamePrivateServersInvitesExperimentation.isInTreatment() then 4 else 3,
				size = UDim2.new(1, 0, 1, -v2),
			})
			elseif FFlagGameInviteHidePresenceOnLegacyList and isPioneerEnabledLegacyInviteFriendsList()
			then React.createElement(GameInvitePresenceHiddenFriendsList, props)
			else React.createElement(FriendsMenuFriendsList, props),
		LegacyJoinCard = if joinCard and onJoin
			then React.createElement(GameInviteLegacyJoinCardPortal, {
				joinCard = joinCard,
				onJoin = onJoin,
			})
			else nil,
	})
end

local function GameInviteContent(props)
	local inviteFriend = if GetFFlagEnableCommonFriendsMenu()
		then React.useContext(InviteFriendContext)
		else { inviteSingleFriend = function() end, getMaxRecipientRowNum = function() end }
	if GetFFlagEnableCommonFriendsMenu() then
		return (React.createElement(FriendsMenuContextWrapper, {
			inviteSingleFriend = inviteFriend.inviteSingleFriend,
			inviteMultiFriends = function() end,
			isLoadingCustomParams = props.isLoadingCustomParams,
		}, { GameInviteContent = React.createElement(fn, props) }))
	end
	return (React.createElement(fn, props))
end

return GameInviteContent