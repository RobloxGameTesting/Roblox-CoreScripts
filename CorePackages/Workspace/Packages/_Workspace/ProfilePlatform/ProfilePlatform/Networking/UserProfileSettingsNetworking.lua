local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local UserProfileSettingsNetworking = require(parent.UserProfileSettingsNetworking)
local myRoduxNetworking = require(ProfilePlatform.Networking.myRoduxNetworking)

local config = UserProfileSettingsNetworking.config({ roduxNetworking = myRoduxNetworking })

return config