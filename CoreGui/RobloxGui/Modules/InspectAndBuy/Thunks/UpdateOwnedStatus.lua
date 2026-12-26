local Package = script.Parent.Parent
local Thunk = require(Package.Thunk)
local Constants = require(Package.Constants)
local BundleInfo = require(Package.Models.BundleInfo)
local AssetInfo = require(Package.Models.AssetInfo)
local SetBundles = require(Package.Actions.SetBundles)
local SetAssets = require(Package.Actions.SetAssets)

local function UpdateOwnedStatus(key, p)
	return Thunk.new(script.Name, {}, function(object, _)
		local state = object:getState()

		if p == Constants.ItemType.Asset then
			local assets = state.assets
			if assets[key] then
				local assetInfo = AssetInfo.fromPurchaseSuccess(key)
				object:dispatch(SetAssets({ assetInfo }))
			end
		elseif p == Constants.ItemType.Bundle and state.bundles[key] then
			local bundleInfo = BundleInfo.fromPurchaseSuccess(key)
			object:dispatch(SetBundles({ bundleInfo }))
		end
	end)
end

return UpdateOwnedStatus