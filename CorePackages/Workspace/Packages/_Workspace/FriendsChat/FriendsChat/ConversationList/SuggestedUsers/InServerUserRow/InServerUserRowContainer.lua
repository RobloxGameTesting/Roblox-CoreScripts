local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local React = require(parent.React)
local UserList = require(parent.UserList)

local useInServerUserRowViewModel = require(script.Parent.useInServerUserRowViewModel)

local function InServerUserRowContainer(player)
	local inServerUserRowViewModel = useInServerUserRowViewModel(player)
	if inServerUserRowViewModel == nil then
		return nil
	end
	return React.createElement(UserList.UserRow, inServerUserRowViewModel)
end

return InServerUserRowContainer