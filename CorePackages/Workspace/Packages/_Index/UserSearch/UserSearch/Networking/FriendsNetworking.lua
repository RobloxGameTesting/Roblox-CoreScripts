local UserSearch = script:FindFirstAncestor("UserSearch")
local parent = UserSearch.Parent
local myRoduxNetworking = require(UserSearch.Networking.myRoduxNetworking)

local config = require(parent.FriendsNetworking).config({ roduxNetworking = myRoduxNetworking })

return config