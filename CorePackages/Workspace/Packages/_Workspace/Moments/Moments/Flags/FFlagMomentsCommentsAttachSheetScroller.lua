local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local SharedFlags = require(parent.SharedFlags)

return game:DefineFastFlag("MomentsCommentsAttachSheetScroller", false) and SharedFlags.FFlagMomentsComments