local GameInvite = script:FindFirstAncestor("GameInvite")
local parent = GameInvite.Parent

local React = require(parent.React)
local DataHydration = require(parent.DataHydration)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local InputHandlers = require(parent.InputHandlers)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local useGetPresenceByUserId = require(parent.FriendsCommon).Hooks.useGetPresenceByUserId

local FFlagGameInviteHidePresenceInOtherExperience = require(GameInvite.Flags.FFlagGameInviteHidePresenceInOtherExperience)
local NotificationsCommon = require(parent.NotificationsCommon)
local isInCurrentExperience = require(GameInvite.utils.isInCurrentExperience)
local isInThisServer = require(GameInvite.utils.isInThisServer)
local joinFriendFromExperience = require(script.Parent.joinFriendFromExperience)

local NavigateBack = FocusNavigationUtils.FocusNavigationEventNameEnum.NavigateBack

local InGame = DataHydration.Presence.PresenceEnums.PresenceType.InGame

local v = { skipFetch = true }

local function getJoinTarget(userId: string, getPresenceByUserId)
	local isGameInviteJoinForPioneerEnabled = NotificationsCommon.isGameInviteJoinForPioneerEnabled

	if
		FFlagGameInviteHidePresenceInOtherExperience
		and isGameInviteJoinForPioneerEnabled
		and (
			getPresenceByUserId == nil
			or getPresenceByUserId.gameId == ""
			or not isInCurrentExperience(getPresenceByUserId)
		)
	then
		return nil
	end
	if
		getPresenceByUserId == nil
		or getPresenceByUserId.userPresenceType ~= InGame
		or getPresenceByUserId.universeId == ""
		or isInThisServer(getPresenceByUserId, game.JobId)
	then
		return nil
	end
	return {
		userId = userId,
		placeId = getPresenceByUserId.placeId,
		rootPlaceId = getPresenceByUserId.rootPlaceId,
		universeId = getPresenceByUserId.universeId,
	}
end

local function useGameInviteLeaveServerConfirmationViewModel(data)
	local userId = data.userId
	local onJoin = data.onJoin
	local onClose = data.onClose

	local getPresenceByUserId = useGetPresenceByUserId(userId, v)
	local joinTarget = React.useMemo(function()
		return getJoinTarget(userId, getPresenceByUserId)
	end, { userId, getPresenceByUserId })

	local ref = React.useRef(false)
	local closeCallback = React.useCallback(function(flag: boolean)
		if flag and joinTarget ~= nil then
			if ref.current then
				return nil
			end
			ref.current = true
			onJoin(joinTarget)
		end
		onClose()
		return nil
	end, { joinTarget, onJoin, onClose })

	local focusEventHandlers = React.useMemo(function()
		return {
			[NavigateBack] = {
				handler = InputHandlers.onRelease(function(object)
					closeCallback(false)
					object:cancel()
				end),
			},
		}
	end, { closeCallback })

	return {
		closeCallback = closeCallback,
		titleKey = "Notifications.ToastNotifications.Title.LeavingServer",
		bodyKey = "Notifications.ToastNotifications.Label.LeaveServerConfirmation",
		focusEventHandlers = focusEventHandlers,
	}
end

return useGameInviteLeaveServerConfirmationViewModel