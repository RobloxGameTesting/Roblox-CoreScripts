local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")

local Enums = require(ProfilePlatform.Common.Enums)
local Types = require(script.Parent.Types)

return {
	[Enums.Components.FavoriteExperiences] = require(script.Parent.Sections.Favorites),
	[Enums.Components.PlayerBadges] = require(script.Parent.Sections.Badges),
}