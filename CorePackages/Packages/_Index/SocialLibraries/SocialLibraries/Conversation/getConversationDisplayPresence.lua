local SocialLibraries = script:FindFirstAncestor("SocialLibraries")
local User = SocialLibraries.User
local presenceImageByPresence = require(User.presenceImageByPresence)
local getPresenceTextFromUser = require(User.getPresenceTextFromUser)

local getOtherParticipant = require(script.Parent.getOtherParticipant)

return function(p, p2)
	if p2.conversationType == "OneToOneConversation" then
		local otherParticipant = getOtherParticipant(p, p2.participants)
		if otherParticipant then
			local user = p.Users[otherParticipant]
			if user then
				return {
					image = presenceImageByPresence[user.presence],
					text = getPresenceTextFromUser(user),
				}
			end
		end
	end

	return nil
end