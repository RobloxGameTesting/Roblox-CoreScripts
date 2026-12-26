local EditProfile = script:FindFirstAncestor("EditProfile")
local parent = EditProfile.Parent
local ProfileRoduxNetworking = require(script.Parent.ProfileRoduxNetworking)
local NetworkingUsers = require(parent.NetworkingUsers)

local config = NetworkingUsers.config({ roduxNetworking = ProfileRoduxNetworking })

return config