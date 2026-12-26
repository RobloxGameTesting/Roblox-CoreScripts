local InsertService = game:GetService("InsertService")

local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent

local Promise = require(parent.Promise)

local types = require(script.Parent.types)

local function createAssetSource(InsertService) -- 1 equivalent call inferred from this helper
	return function(p: number)
		return Promise.new(function(resolve, reject)
			task.spawn(function()
				local success, result = pcall(function()
					return InsertService:LoadAsset(p)
				end)
				if not success or not result then
					return reject(`loadAsset failed for asset {p}: {tostring(result)}`)
				end

				local avatarBackground = result:FindFirstChild("AvatarBackground")
				local imageId = avatarBackground and avatarBackground:FindFirstChild("ImageId")
				local color = avatarBackground and avatarBackground:FindFirstChild("Color")
				if not avatarBackground or not imageId or not color then
					result:Destroy()
					return reject(`asset {p} missing AvatarBackground/ImageId/Color`)
				end

				local imageId2 = imageId.Value
				local backgroundColor = color.Value
				result:Destroy()

				return resolve({
					imageId = imageId2,
					backgroundColor = backgroundColor,
				})
			end)
		end)
	end
end

return {
	create = createAssetSource,
	default = createAssetSource(InsertService), -- inferred equivalent call
}