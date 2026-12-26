local VirtualEvents = script:FindFirstAncestor("VirtualEvents")

local GraphQLServer = require(VirtualEvents.Parent.GraphQLServer)

local function findFirstImageInMedia(items): string?
	for _, item in items do
		if item.assetType == "Image" and item.imageId then
			return ("rbxassetid://%s"):format(item.imageId)
		end
	end
	return nil
end

return findFirstImageInMedia