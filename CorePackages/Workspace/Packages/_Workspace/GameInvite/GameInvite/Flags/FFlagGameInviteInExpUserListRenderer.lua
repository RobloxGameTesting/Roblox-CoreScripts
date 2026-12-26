local GameInvite = script:FindFirstAncestor("GameInvite")
local parent = GameInvite.Parent

local SharedFlags = require(parent.SharedFlags)

return game:DefineFastFlag("GameInviteInExpUserListRenderer_v3", false) and SharedFlags.FFlagUserListSurfaceExtensions