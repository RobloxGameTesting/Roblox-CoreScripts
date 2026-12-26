local VirtualEvents = script:FindFirstAncestor("VirtualEvents")

local GraphQLServer = require(VirtualEvents.Parent.GraphQLServer)
local constants = require(VirtualEvents.constants)

local AppBlox = require(VirtualEvents.Parent.AppBlox)

local FFlagLuaAppLimitEventThumbnailToOne = require(VirtualEvents.Flags.FFlagLuaAppLimitEventThumbnailToOne)

local function getGalleryItems(items)
	local list = {}

	if items then
		for _, item in items do
			if item.assetType == "Image" and item.imageId then
				table.insert(list, {
					imageId = ("rbxassetid://%s"):format(item.imageId),
					isYouTubeVideo = false,
				})
			end
		end
	end

	if #list > 0 then
		return if FFlagLuaAppLimitEventThumbnailToOne then { list[1] } else list
	end
	return {
		{
			imageId = constants.DEFAULT_EVENT_THUMBNAIL,
			isYouTubeVideo = false,
		},
	}
end

return getGalleryItems