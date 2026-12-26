local parent = script:FindFirstAncestor("ApolloLocalState").Parent
local FFlagUserProfilePlatformProfile = require(parent.SharedFlags).FFlagUserProfilePlatformProfile
local makeDefaultReadPolicy = require(script.Parent.utils.makeDefaultReadPolicy)

return {
	fields = {
		alias = { read = makeDefaultReadPolicy("") },
		contactName = { read = makeDefaultReadPolicy("") },
		platformName = {
			read = if FFlagUserProfilePlatformProfile then nil else makeDefaultReadPolicy(""),
		},
	},
}