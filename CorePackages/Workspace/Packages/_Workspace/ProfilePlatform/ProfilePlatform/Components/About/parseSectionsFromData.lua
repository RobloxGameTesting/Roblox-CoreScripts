local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)
local Enums = require(ProfilePlatform.Common.Enums)
local FFlagTrustedFriendStarEnabled = require(parent.SharedFlags).FFlagTrustedFriendStarEnabled

local Sections = require(script.Parent.Sections)
local AboutDescription = Sections.AboutDescription
local SocialLinks = Sections.SocialLinks
local NameHistory = Sections.NameHistory
local JoinYear = Sections.JoinYear

local _ = {
	Description = "description",
	SocialLinks = "socialLinks",
	NameHistory = "nameHistory",
	JoinDateTime = "joinDateTime",
}

local dict = {}
dict.description = AboutDescription
dict.socialLinks = SocialLinks
dict.nameHistory = NameHistory
dict.joinDateTime = JoinYear

local list = {
	"description",
	"socialLinks",
	"nameHistory",
	"joinDateTime",
}

local list2 = { "description" }

return function(dict2, p, name: string?)
	local list3 = if p == Enums.ProfileTypes.Contact then list2 else list

	local children = {}

	for layoutOrder, item in ipairs(list3) do
		local entry = dict[item]
		local entry2 = dict2[item]
		if entry then
			table.insert(
				children,
				React.createElement(entry, {
					layoutOrder = layoutOrder,
					[item] = entry2,
					name = name,
					isUserProfile = if FFlagTrustedFriendStarEnabled then p == Enums.ProfileTypes.User else nil,
				})
			)
		end
	end

	return children
end