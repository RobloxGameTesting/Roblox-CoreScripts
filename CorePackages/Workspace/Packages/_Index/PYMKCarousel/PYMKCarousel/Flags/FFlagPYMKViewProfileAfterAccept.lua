local parent = script.Parent.Parent
local parent2 = parent.Parent
local SharedFlags = require(parent2.SharedFlags)

return game:DefineFastFlag("PYMKViewProfileAfterAccept", false)
	and (SharedFlags.FFlagUserListCtaIntegrationEnabled or SharedFlags.FFlagFriendsPageViewBtnEnabled)