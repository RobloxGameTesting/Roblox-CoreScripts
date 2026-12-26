local SocialBlockingModal = script:FindFirstAncestor("SocialBlockingModal")
local parent = SocialBlockingModal.Parent

local UserBlockingNetworking = require(parent.UserBlockingNetworking)
local myRoduxNetworking = require(script.Parent.myRoduxNetworking)

local config = UserBlockingNetworking.config({ roduxNetworking = myRoduxNetworking })

return config