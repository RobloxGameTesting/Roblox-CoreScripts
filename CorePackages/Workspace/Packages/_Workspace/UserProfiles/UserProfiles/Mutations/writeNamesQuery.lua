local UserProfiles = script:FindFirstAncestor("UserProfiles")
local parent = UserProfiles.Parent

local ApolloClient = require(parent.ApolloClient)

return function(data)
	local client = data.client
	local query = data.query
	local userId = data.userId
	local names = data.names

	local combinedName
	if names.alias ~= "" then
		combinedName = names.alias
	elseif names.contactName ~= "" then
		combinedName = names.contactName
	elseif names.displayName ~= "" then
		combinedName = names.displayName
	else
		combinedName = names.username
	end

	client:writeQuery({
		variables = {
			userIds = { userId },
		},
		query = query,
		data = {
			userProfiles = {
				{
					__typename = "UserProfile",
					id = userId,
					names = {
						__typename = "Names",
						combinedName = combinedName,
						alias = names.alias,
						contactName = names.contactName,
						displayName = names.displayName,
						username = names.username,
					},
				},
			},
		},
	})
end