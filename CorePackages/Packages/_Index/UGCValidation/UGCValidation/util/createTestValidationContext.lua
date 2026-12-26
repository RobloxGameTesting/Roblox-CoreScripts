local parent = script.Parent.Parent

local UGCValidationService = game:GetService("UGCValidationService")

local Types = require(parent.util.Types)

return function(assetTypeEnum, instances)
	local state = {
		isServer = true,
		assetTypeEnum = assetTypeEnum,
		validateMeshPartAccessories = false,
	}

	local editableMeshes = {}
	local editableImages = {}
	for _, instance in instances do
		for _, binaryStringValue in instance:GetDescendants() do
			if binaryStringValue:IsA("BinaryStringValue") then
				if
					binaryStringValue.Name == "MeshId"
					or binaryStringValue.Name == "CageMeshId"
					or binaryStringValue.Name == "ReferenceMeshId"
				then
					if not editableMeshes[binaryStringValue.Parent] then
						editableMeshes[binaryStringValue.Parent] = {}
					end
					editableMeshes[binaryStringValue.Parent][binaryStringValue.Name] = {
						created = true,
						instance = UGCValidationService:CreateEditableMeshFromBinaryStringRobloxOnly(binaryStringValue),
					}
				else
					if not editableImages[binaryStringValue.Parent] then
						editableImages[binaryStringValue.Parent] = {}
					end
					editableImages[binaryStringValue.Parent][binaryStringValue.Name] = {
						created = true,
						instance = UGCValidationService:CreateEditableImageFromBinaryStringRobloxOnly(binaryStringValue),
					}
				end
			end
		end
	end

	state.editableMeshes = editableMeshes
	state.editableImages = editableImages

	return state
end