local UserRelationshipModals = script:FindFirstAncestor("UserRelationshipModals")
local parent = UserRelationshipModals.Parent

local FriendsNetworking = require(parent.FriendsNetworking)

local myRoduxNetworking = require(script.Parent.myRoduxNetworking)

return FriendsNetworking.config({ roduxNetworking = myRoduxNetworking })