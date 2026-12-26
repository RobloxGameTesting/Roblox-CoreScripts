local Package = script.Parent.Parent

local BundlesMetadata = require(Package.util.BundlesMetadata)
local Constants = require(Package.Constants)

local function getUGCBodyPartsAssetTypeMap(model, dict, key: string)
	assert(model:IsA("Model"))

	local entry = dict[key]
	if entry == nil then
		return {}
	end

	local result = {}

	for _, childName in Constants.UGC_BODY_PARTS do
		local child = model:FindFirstChild(childName)

		if child == nil then
			continue
		end

		local entry2 = Constants.UGC_BODY_PART_NAMES_TO_ASSET_TYPE[childName]
		assert(entry2 ~= nil, "Body part doesn't map to an asset type")

		if entry.allowedAssetTypeSettings[entry2.Name] == nil then
			continue
		end

		if result[entry2] == nil then
			result[entry2] = { child }
		else
			table.insert(result[entry2], child)
		end
	end

	return result
end

local function createUGCBodyPartFolders(model, p, p2: string, flag: boolean?)
	assert(model:IsA("Model"), "Invalid root instance, must be a model")

	local ugcBodyPartsAssetTypeMap = getUGCBodyPartsAssetTypeMap(model, p, p2)

	local ugcBodyPartFolders = {}
	for k, ugcBodyPartsAssetType in ugcBodyPartsAssetTypeMap do
		if table.find(Constants.ASSET_TYPES_THAT_SKIP_FOLDER, k) ~= nil then
			ugcBodyPartFolders[k] = ugcBodyPartsAssetType
		else
			local folder = Instance.new("Folder")
			folder.Name = Constants.FOLDER_NAMES.R15ArtistIntent

			for _, v in ugcBodyPartsAssetType do
				v.Parent = folder
			end
			ugcBodyPartFolders[k] = { folder }

			if flag then
				local clone = folder:Clone()
				clone.Name = Constants.FOLDER_NAMES.R15Fixed
				table.insert(ugcBodyPartFolders[k], clone)

				local folder2 = Instance.new("Folder")
				folder2.Name = Constants.FOLDER_NAMES.R6
				table.insert(ugcBodyPartFolders[k], folder2)
			end
		end
	end
	return ugcBodyPartFolders
end

return createUGCBodyPartFolders