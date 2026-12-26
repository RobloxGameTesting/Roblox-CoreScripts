local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local myRoduxNetworking = require(ProfilePlatform.Networking.myRoduxNetworking)

local config = require(parent.CatalogNetworking).config({ roduxNetworking = myRoduxNetworking })

return config