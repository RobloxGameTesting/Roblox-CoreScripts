local ContentProvider = game:GetService("ContentProvider")

local baseUrl = ContentProvider.BaseUrl:lower()
baseUrl = string.gsub(baseUrl, "/m.", "/www.")
baseUrl = string.gsub(baseUrl, "/www.", "/thumbnails.")
baseUrl = string.gsub(baseUrl, "http:", "https:")

return {
	Headshot = "rbxthumb://type=AvatarHeadShot&id=%d&w=%d&h=%d",
	Bust = baseUrl .. "v1/users/avatar-bust?userIds=%d&size=%dx%d&format=Png&isCircular=false",
	Thumbnail = "rbxthumb://type=Avatar&id=%d&w=%d&h=%d",
}