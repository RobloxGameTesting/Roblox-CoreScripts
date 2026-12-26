local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local Rodux = require(parent.Rodux)
local Cryo = require(parent.Cryo)
local NetworkingCatalog = require(ProfilePlatform.Networking.NetworkingCatalog)
local AssetInfo = require(ProfilePlatform.Common.AssetInfo)
local Enums = require(ProfilePlatform.Common.Enums)

return Rodux.createReducer({}, {
	[NetworkingCatalog.GetItemAndBundleDetails.Succeeded.name] = function(p, p2)
		local assetInfosById = {}
		for _, v in p2.responseBody.data do
			if v.itemType == Enums.ItemTypes.Bundle then
				local assetInfo = AssetInfo.fromAsset(v)
				assetInfosById[assetInfo.id] = assetInfo
			end
		end
		return Cryo.Dictionary.union(p, assetInfosById)
	end,
})