local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local Rodux = require(parent.Rodux)
local Cryo = require(parent.Cryo)
local NetworkingCurrentlyWearing = require(ProfilePlatform.Networking.NetworkingCurrentlyWearing)
local AssetInfo = require(ProfilePlatform.Common.AssetInfo)

return Rodux.createReducer({}, {
	[NetworkingCurrentlyWearing.GetItemDetails.Succeeded.name] = function(p, p2)
		local assetInfosById = {}
		for _, v in p2.responseBody.data do
			local assetInfo = AssetInfo.fromAsset(v)
			assetInfosById[assetInfo.id] = assetInfo
		end
		return Cryo.Dictionary.join(p, assetInfosById)
	end,
})