local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Promise = require(parent.Promise)

local AssetUserAuth = require(parent.DataHydration.AssetUserAuth)
local DataHydrationUtils = require(parent.DataHydration).DataHydrationUtils

local function createImageAttachmentAssetAsync(buf: buffer, p: string)
	local localPlayerUserId = DataHydrationUtils.getLocalPlayerUserId()
	if localPlayerUserId == nil then
		return Promise.reject("No local user")
	end
	return AssetUserAuth.getAssetUserAuthStore().createImageAsset(buffer.tostring(buf), p, {
		displayName = "Build chat attachment",
		description = "Build chat image attachment",
		userId = tostring(localPlayerUserId),
	})
end

return createImageAttachmentAssetAsync