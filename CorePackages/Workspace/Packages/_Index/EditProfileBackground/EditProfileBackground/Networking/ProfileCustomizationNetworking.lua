local EditProfileBackground = script:FindFirstAncestor("EditProfileBackground")
local parent = EditProfileBackground.Parent

local ProfileCustomizationNetworking = require(parent.ProfileCustomizationNetworking)
local ProfileRoduxNetworking = require(script.Parent.ProfileRoduxNetworking)

local config = ProfileCustomizationNetworking.config({ roduxNetworking = ProfileRoduxNetworking })

return config