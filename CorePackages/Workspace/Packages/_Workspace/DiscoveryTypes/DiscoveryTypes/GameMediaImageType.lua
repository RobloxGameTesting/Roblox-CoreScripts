local DiscoveryTypes = script:FindFirstAncestor("DiscoveryTypes")
local parent = DiscoveryTypes.Parent

local FFlagLuaAppEdpMediaGalleryVideoPreview = require(parent.SharedFlags).FFlagLuaAppEdpMediaGalleryVideoPreview

return {
	Image = 1,
	YouTubeVideo = 33,
	Video = if FFlagLuaAppEdpMediaGalleryVideoPreview then 62 else nil,
	GamePreviewVideo = 86,
}