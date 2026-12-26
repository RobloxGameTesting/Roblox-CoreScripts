local DataHydration = script:FindFirstAncestor("DataHydration")

local DataHydrationTypes = require(DataHydration.DataHydrationTypes)

return {
	PrivacyType = { Private = "Private", Public = "Public", FriendsOnly = "FriendsOnly" },
}