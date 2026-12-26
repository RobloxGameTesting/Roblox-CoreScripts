local Package = script.Parent.Parent

local getCageMeshInfos = require(Package.validation.getCageMeshInfos)

local getFStringLCCageQualityDocumentationLink = require(Package.flags.getFStringLCCageQualityDocumentationLink)
local validateLCCagingRelevancy = require(Package.validation.validateLCCagingRelevancy)
local validateRenderMeshInsideOuterCageMesh = require(Package.validation.validateRenderMeshInsideOuterCageMesh)

local Types = require(Package.util.Types)

local function validateLCCageQuality(instance, p, p2)
	local flag = true
	local result = {}
	local handle = instance:FindFirstChild("Handle")
	local wrapLayer = handle:FindFirstChildOfClass("WrapLayer")
	assert(wrapLayer, "calling validateInstanceTree() means we would not get this far if there was no WrapLayer")

	local cageMeshInfos, v, v2 = getCageMeshInfos(instance, p2)
	if not cageMeshInfos or v2 == nil then
		return false, v
	end

	local list = { v2[1], v2[2] }
	local v3, v4 = unpack(list)

	local success, result2 = validateLCCagingRelevancy(
		v3,
		v4,
		p,
		wrapLayer.ReferenceOrigin.Position,
		wrapLayer.CageOrigin.Position,
		p2
	)

	if not success and result2 ~= nil then
		flag = false
		for _, v5 in result2 do
			table.insert(result, v5)
		end
	end

	local success2, list2 = validateRenderMeshInsideOuterCageMesh(wrapLayer, v4, p, p2)
	if not success2 then
		table.insert(result, table.concat(list2, "\n"))
		flag = false
	end

	if not flag then
		if getFStringLCCageQualityDocumentationLink() ~= "" then
			local text = string.format("[Caging best practices](%s)", getFStringLCCageQualityDocumentationLink())

			table.insert(result, text)
		end

		return false, result
	end
	return true
end

return validateLCCageQuality