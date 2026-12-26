local EditProfile = script:FindFirstAncestor("EditProfile")
local parent = EditProfile.Parent

local UserProfileSettingsNetworking = require(parent.UserProfileSettingsNetworking)
local ProfileRoduxNetworking = require(script.Parent.ProfileRoduxNetworking)

local config = UserProfileSettingsNetworking.config({ roduxNetworking = ProfileRoduxNetworking })

return config