local UserRelationship = {
	Unknown = "Unknown",
	Friend = "Friend",
	NonFriend = "NonFriend",
}

local set = {}
for _, key in pairs(UserRelationship) do
	set[key] = true
end

function UserRelationship.fromValue(key: string?): string?
	if key == nil or not set[key] then
		return nil
	end

	return key
end

return UserRelationship