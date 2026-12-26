local Constants = require(script.Parent.Parent.Constants)
local BodyAssetTypes = Constants.BodyAssetTypes

local function buildBodySlotViewportProps(color: Color3, byAssetType)
	local lookAssetInfos = {}

	local hex = color:ToHex()

	for _, bodyAssetType in BodyAssetTypes do
		local assetType = tostring(bodyAssetType.Value)
		local entry = byAssetType[assetType]

		if entry then
			for id, _ in entry do
				lookAssetInfos[id] = {
					id = id,
					assetType = tonumber(assetType),
					quantityOwned = 1,
				}
			end
		end
	end

	return {
		lookDetails = {
			lookAssetInfos = lookAssetInfos,
			lookBundleInfos = {},
			avatarProperties = {
				bodyColor3s = {
					headColor3 = hex,
					leftArmColor3 = hex,
					leftLegColor3 = hex,
					rightArmColor3 = hex,
					rightLegColor3 = hex,
					torsoColor3 = hex,
				},
				playerAvatarType = "R15",
			},
		},
	}
end

return buildBodySlotViewportProps