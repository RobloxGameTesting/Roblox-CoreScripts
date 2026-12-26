local EditProfile = script:FindFirstAncestor("EditProfile")
local parent = EditProfile.Parent
local ProfileRoduxNetworking = require(script.Parent.ProfileRoduxNetworking)
local SocialLinksNetworking = require(parent.SocialLinksNetworking)

local config = SocialLinksNetworking.config({ roduxNetworking = ProfileRoduxNetworking })

return config