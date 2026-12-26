local SocialExperienceJoin = script:FindFirstAncestor("SocialExperienceJoin")
local parent = SocialExperienceJoin.Parent
local LuaSocialLibrariesDeps = require(parent.LuaSocialLibrariesDeps)
local myRoduxNetworking = require(SocialExperienceJoin.Networking.myRoduxNetworking)

local config = LuaSocialLibrariesDeps.NetworkingGames.config({ roduxNetworking = myRoduxNetworking })

return config