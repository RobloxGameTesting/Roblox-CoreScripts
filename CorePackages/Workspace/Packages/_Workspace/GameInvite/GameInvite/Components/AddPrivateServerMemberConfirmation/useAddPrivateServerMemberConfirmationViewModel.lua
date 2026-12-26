local GameInvite = script:FindFirstAncestor("GameInvite")
local parent = GameInvite.Parent

local React = require(parent.React)
local UserProfiles = require(parent.UserProfiles)
local result = require(parent.Loggers).Logger:new(script.Name)

local createVipServerFriendsAllowedStore = require(GameInvite.Stores.createVipServerFriendsAllowedStore)
local getVipServerFriendsAllowedStore = require(GameInvite.Stores.getVipServerFriendsAllowedStore)

local function useAddPrivateServerMemberConfirmationViewModel(data)
	local vipServerFriendsAllowedStore = getVipServerFriendsAllowedStore(false)
	local vipServerId = data.vipServerId
	local userId = data.userId
	local onAdded = data.onAdded
	local onClose = data.onClose

	local userProfilesFetch = UserProfiles.Hooks.useUserProfilesFetch({
		userIds = { userId },
		query = UserProfiles.Queries.userProfilesCombinedNameAndUsernameByUserIds,
	})

	local isAdding, setIsAdding = React.useState(false)
	local hasAddFailed, setHasAddFailed = React.useState(false)

	local ref = React.useRef(false)
	local ref2 = React.useRef(true)
	React.useEffect(function()
		return function()
			ref2.current = false
		end
	end, {})

	local onConfirm = React.useCallback(function()
		if ref.current then
			return
		end
		ref.current = true
		setIsAdding(true)
		setHasAddFailed(false)
		vipServerFriendsAllowedStore.addMember(vipServerId, tonumber(userId)):andThen(onAdded, function(err)
			result:warning(`Failed to add VIP server member: {err.errorMessage or err}`)
			ref.current = false
			if ref2.current then
				setHasAddFailed(true)
				setIsAdding(false)
			end
		end)
	end, { vipServerFriendsAllowedStore, vipServerId, userId, onAdded })

	local onCancel = React.useCallback(function()
		if not ref.current then
			onClose()
		end
	end, { onClose })

	if userProfilesFetch.loading then
		return nil
	end

	return {
		displayName = if userProfilesFetch.data
			then UserProfiles.Selectors.getCombinedNameFromId(userProfilesFetch.data, userId)
			else nil,

		isAdding = isAdding,
		hasAddFailed = hasAddFailed,
		onConfirm = onConfirm,
		onCancel = onCancel,
	}
end

return useAddPrivateServerMemberConfirmationViewModel