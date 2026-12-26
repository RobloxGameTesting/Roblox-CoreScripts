local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent

local SelectedUsersContext = require(parent.SelectedUsersContext)

local React = require(parent3.React)
local Cryo = require(parent3.Cryo)
local UserProfiles = require(parent3.UserProfiles)

local function SelectedUsersContextProvider(props)
	local userProfilesFetch = UserProfiles.Hooks.useUserProfilesFetch({
		userIds = props.preselectedUsers or {},
		query = UserProfiles.Queries.userProfilesCombinedNameByUserIds,
	})

	local callback = React.useCallback(function(items)
		local result = {}
		local combinedName = ""
		for _, item in pairs(items) do
			if userProfilesFetch.data then
				combinedName = UserProfiles.Selectors.getCombinedNameFromId(userProfilesFetch.data, item)
			end
			result[item] = {
				displayName = combinedName,
				layoutOrder = #result + 1,
				unremovable = props.preselectedUsersUnremovable,
			}
		end
		return result
	end, nil)

	local ref = React.useRef(if props.preselectedUsers then #props.preselectedUsers else 0)

	local selectedFriends, setSelectedFriends = React.useState(if props.preselectedUsers then callback(props.preselectedUsers) else {})

	local selectedFriendsSize, setSelectedFriendsSize = React.useState(if props.preselectedUsers then #props.preselectedUsers else 0)

	local addFriend = React.useCallback(function(key, displayName)
		if props.selectionLimit == nil or selectedFriendsSize < props.selectionLimit then
			setSelectedFriends(Cryo.Dictionary.join(selectedFriends, {
				[key] = {
					displayName = displayName,
					layoutOrder = ref.current,
				},
			}))
			ref.current += 1
			setSelectedFriendsSize(selectedFriendsSize + 1)
		end
	end, { selectedFriends })

	local removeFriend = React.useCallback(function(key, p)
		setSelectedFriends(Cryo.Dictionary.join(selectedFriends, { [key] = Cryo.None }))
		setSelectedFriendsSize(selectedFriendsSize - 1)
		if props.onRemoveCallback then
			props.onRemoveCallback(key, p)
		end
	end, { selectedFriends })

	local isFriendSelected = React.useCallback(function(key)
		return selectedFriends[key] ~= nil
	end, { selectedFriends })

	return React.createElement(SelectedUsersContext.Provider, {
		value = React.useMemo(function()
			return {
				selectedFriendsSize = selectedFriendsSize,
				selectedFriends = selectedFriends,
				addFriend = addFriend,
				removeFriend = removeFriend,
				isFriendSelected = isFriendSelected,
				preselectedUsers = props.preselectedUsers,
			}
		end, { selectedFriends, addFriend, removeFriend, isFriendSelected }),
	}, props.children)
end

return SelectedUsersContextProvider