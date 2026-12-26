local CorePackages = game:GetService("CorePackages")

local Cryo = require(CorePackages.Packages.Cryo)
local Promise = require(CorePackages.Packages.Promise)

local GetCurrentHumanoidDescription = require(script.Parent.GetCurrentHumanoidDescription)
local GetAssetIdsFromDescription = require(script.Parent.GetAssetIdsFromDescription)
local GetAssetNamesForIds = require(script.Parent.GetAssetNamesForIds)

return function(p)
	local function getAddedAndRemovedIds(assetIds, assetIds2)
		local set = Cryo.List.toSet(assetIds)
		local set2 = Cryo.List.toSet(assetIds2)

		local filtered = Cryo.List.filter(assetIds2, function(assetId)
			return set[assetId] == nil
		end)

		local filtered2 = Cryo.List.filter(assetIds, function(assetId)
			return set2[assetId] == nil
		end)

		return filtered, filtered2
	end

	return GetCurrentHumanoidDescription():andThen(function(p2)
		local assetIds = GetAssetIdsFromDescription(p2)
		local assetIds2 = GetAssetIdsFromDescription(p)

		local addedAndRemovedIds, removedAssetIds = getAddedAndRemovedIds(assetIds, assetIds2)
		local joined = Cryo.List.join(addedAndRemovedIds, removedAssetIds)

		return GetAssetNamesForIds(joined):andThen(function(dict)
			local addedNames = {}
			for _, addedAndRemovedId in ipairs(addedAndRemovedIds) do
				table.insert(addedNames, dict[addedAndRemovedId])
			end

			local removedNames = {}
			for _, removedAssetId in ipairs(removedAssetIds) do
				table.insert(removedNames, dict[removedAssetId])
			end

			return {
				addedNames = addedNames,
				removedNames = removedNames,
				addedAssetIds = addedAndRemovedIds,
				removedAssetIds = removedAssetIds,
			}
		end)
	end)
end