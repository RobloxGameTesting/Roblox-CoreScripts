local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local SharedFlags = require(parent.SharedFlags)
local FFlagMomentsCreationAudioSearchV2SortType = require(script.Parent.FFlagMomentsCreationAudioSearchV2SortType)

return game:DefineFastFlag("MomentsAvatarMomentAutoAddMusic", false)
	and SharedFlags.FFlagMomentsCreateAvatarPosts
	and FFlagMomentsCreationAudioSearchV2SortType