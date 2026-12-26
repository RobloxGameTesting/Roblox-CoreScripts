local SocialLibraries = script:FindFirstAncestor("SocialLibraries")
local dependencies = require(SocialLibraries.dependencies)
local UIBlox = dependencies.UIBlox

return function(key)
	local images = UIBlox.App.ImageSet.Images
	local image = images[key]

	return {
		Image = image.Image,
		ImageRectSize = image.ImageRectSize,
		ImageRectOffset = image.ImageRectOffset,
	}
end