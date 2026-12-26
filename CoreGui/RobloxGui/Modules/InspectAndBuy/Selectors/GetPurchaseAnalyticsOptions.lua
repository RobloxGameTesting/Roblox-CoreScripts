local CorePackages = game:GetService("CorePackages")
local Package = script.Parent.Parent
local Constants = require(Package.Constants)
local Analytics = require(Package.Services.Analytics)
local AvatarExperienceInspectAndBuy = require(CorePackages.Workspace.Packages.AvatarExperienceInspectAndBuy)

return function(p, key: string?, p2: string?, price: number?)
	if not key then
		return { price = price }
	end

	local v, price2

	if p2 == Constants.ItemType.Bundle then
		local bundle = p.bundles and p.bundles[key]
		if not bundle then
			return { price = price }
		end

		v = bundle.bundleType
		price2 = tonumber(bundle.price)
	else
		local asset = p.assets and p.assets[key]
		if not asset then
			return { price = price }
		end

		v = asset.assetTypeId
		price2 = tonumber(asset.price)
	end

	return {
		itemSubType = if v ~= nil and v ~= "" then v else nil,
		price = price or price2,
	}
end