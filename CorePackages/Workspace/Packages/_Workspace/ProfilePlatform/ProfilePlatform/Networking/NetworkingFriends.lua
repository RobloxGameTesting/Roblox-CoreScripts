local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local myRoduxNetworking = require(ProfilePlatform.Networking.myRoduxNetworking)

local config = require(parent.FriendsNetworking).config({ roduxNetworking = myRoduxNetworking })

return config