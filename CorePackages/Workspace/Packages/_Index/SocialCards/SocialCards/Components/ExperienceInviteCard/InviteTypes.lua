local parent = script:FindFirstAncestor("SocialCards").Parent

local React = require(parent.React)

local inviteCardStatus = table.freeze({
	Loading = "Loading",
	Ready = "Ready",
	Unavailable = "Unavailable",
})

return { InviteCardStatus = inviteCardStatus }