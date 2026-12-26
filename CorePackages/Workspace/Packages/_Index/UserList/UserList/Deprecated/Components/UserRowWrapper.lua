local UserList = script:FindFirstAncestor("UserList")
local parent = UserList.Parent

local React = require(parent.React)
local UserProfiles = require(parent.UserProfiles)
local useEffect = React.useEffect
local UserProfileStore = UserProfiles.Stores.UserProfileStore
local Foundation = require(parent.Foundation)
local UserPresence = Foundation.Enums.UserPresence
local useGetPresenceByUserId = require(parent.FriendsCommon).Hooks.useGetPresenceByUserId
local presenceType = require(parent.DataHydration).Presence.PresenceEnums.PresenceType

local UserRow = require(script.Parent.UserRow)

local function UserRowWrapper(props)
	local onActivated = React.useCallback(function()
		props.onActivated(props.userId)
	end, { props.onActivated, props.userId })

	local displayName, setDisplayName = React.useState("")
	local username, setUsername = React.useState("")

	useEffect(function()
		UserProfileStore.get().fetchNamesByUserIds({ tostring(props.userId) }, function(p)
			local status, data = p.status, p.data
			if status == "success" and #data > 0 and data[1] and data[1].names then
				local combinedName = data[1].names.getCombinedName(false)
				local username = data[1].names.getUsername(false)
				setDisplayName(combinedName)
				setUsername(username)
			end
		end)
	end, { props.userId })

	local getPresenceByUserId = useGetPresenceByUserId(props.userId)

	local userPresence = React.useMemo(function()
		local userPresenceType = getPresenceByUserId and getPresenceByUserId.userPresenceType
		local flag = userPresenceType == presenceType.Online
			or userPresenceType == presenceType.InStudio
			or userPresenceType == presenceType.InGame
		return if flag then UserPresence.Active else UserPresence.None
	end, { getPresenceByUserId })

	return React.createElement(UserRow, {
		userId = props.userId,
		userPresence = userPresence,
		displayName = displayName,
		username = username,
		onActivated = onActivated,
	})
end

return UserRowWrapper