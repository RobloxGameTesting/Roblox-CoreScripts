local recipientSource = {
	ChatInbox = "chatInbox",
	OneToOneFriends = "oneToOneFriends",
	SchoolInviteCandidates = "schoolInviteCandidates",
}

local set = {}
for _, key in recipientSource do
	set[key] = true
end

local function isValidRecipientSource(key: string): boolean
	return set[key] == true
end

return {
	RecipientSource = recipientSource,
	DefaultRecipientSource = recipientSource.ChatInbox,
	isValidRecipientSource = isValidRecipientSource,
}