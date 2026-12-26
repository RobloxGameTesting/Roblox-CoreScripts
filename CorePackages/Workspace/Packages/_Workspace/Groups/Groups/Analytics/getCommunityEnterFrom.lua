local Groups = script:FindFirstAncestor("Groups")
local parent = Groups.Parent

local sources = require(parent.SocialLuaAnalytics).Analytics.Enums.Sources

local set = {
	communitySidebar = true,
	ItemDetailsPage = true,
	[sources.ProfilePlatform] = true,
}
table.freeze(set)

local function getCommunityEnterFrom(key: string?): string?
	if key == nil or key == "" then
		return "direct"
	end
	if set[key] then
		return key
	end
	return "unknown"
end

return getCommunityEnterFrom