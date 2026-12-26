local Package = script.Parent.Parent

local Types = require(Package.util.Types)
local Analytics = require(Package.Analytics)
local getEditableMeshFromContext = require(Package.util.getEditableMeshFromContext)

local list = { "InnerCage", "OuterCage" }
local fieldNames = { "ReferenceMeshId", "CageMeshId" }
local cageIds = {
	Analytics.ErrorType.validateLayeredClothingAccessory_NoInnerCageId,
	Analytics.ErrorType.validateLayeredClothingAccessory_NoOuterCageId,
}

local function getCageMeshInfos(instance, p)
	local handle = instance:FindFirstChild("Handle")
	local wrapLayer = handle:FindFirstChildOfClass("WrapLayer")
	local states = {}
	local texts = {}

	if not wrapLayer then
		return false, { "Missing wraplayer" }, nil
	end

	local meshIds = { wrapLayer.ReferenceMeshId, wrapLayer.CageMeshId }

	for k, fieldName in fieldNames do
		local state = {
			fullName = string.format("%s %s", wrapLayer:GetFullName(), list[k]),
			fieldName = fieldName,
			contentId = meshIds[k],
			context = instance.Name,
		}

		local v = state.contentId ~= "" and state.contentId ~= nil or p.allowEditableInstances
		if v then
			local editableMesh, editableMesh2 = getEditableMeshFromContext(wrapLayer, fieldName, p)

			if editableMesh then
				state.editableMesh = editableMesh2

				table.insert(states, state)
			else
				table.insert(
					texts,
					string.format(
						"Failed to %s for layered clothing accessory '%s'. Make sure mesh exists and try again.",
						list[k],
						instance.Name
					)
				)
			end
		else
			Analytics.reportFailure(cageIds[k], nil, p)
			table.insert(
				texts,
				string.format(
					"Missing %s (i.e. invalid %s) on layered clothing accessory '%s'. Make sure you are using a valid meshId and try again.\n",
					list[k],
					fieldName,
					instance.Name
				)
			)
		end
	end

	if #texts > 0 then
		return false, texts, nil
	end

	return true, nil, states
end

return getCageMeshInfos