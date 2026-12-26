local RoduxShareLinks = script:FindFirstAncestor("RoduxShareLinks")
local parent = RoduxShareLinks.Parent
local Rodux = require(parent.Rodux)

return Rodux.makeActionCreator(script.Name, function(shareInviteLink: string)
	return { shareInviteLink = shareInviteLink }
end)