local parent = script:FindFirstAncestor("ApolloLocalState").Parent
local Cryo = require(parent.Cryo)
local FFlagUserProfilePlatformProfile = require(parent.SharedFlags).FFlagUserProfilePlatformProfile
local FFlagUserProfileMergeCachedNames = require(parent.SharedFlags).FFlagUserProfileMergeCachedNames
local makeDefaultReadPolicy = require(script.Parent.utils.makeDefaultReadPolicy)

local function mergeNames(_, p, p2)
	if p and p.platformName ~= nil and p2 and p2.platformName == nil then
		return Cryo.Dictionary.join(p2, { platformName = p.platformName })
	end
	return p2
end

local function mergeAllNames(_, p, p2)
	if p and p2 then
		return Cryo.Dictionary.join(p, p2)
	end
	return p2
end

local merge = if FFlagUserProfilePlatformProfile then mergeNames else nil

if FFlagUserProfileMergeCachedNames then
	merge = mergeAllNames
end

return {
	fields = {
		platformProfileId = {
			read = if FFlagUserProfilePlatformProfile then nil else makeDefaultReadPolicy(""),
		},
		names = { merge = merge },
	},
}