local SocialProof = script:FindFirstAncestor("SocialProof")
local parent = SocialProof.Parent
local SocialProofNetworking = require(parent.SocialProofNetworking)
local myRoduxNetworking = require(SocialProof.Networking.myRoduxNetworking)

local config = SocialProofNetworking.config({ roduxNetworking = myRoduxNetworking })

return config