local UGCValidationService = game:GetService("UGCValidationService")

local Package = script.Parent.Parent.Parent

local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local getFIntUGCValidationVertexDensityThreshold = require(Package.flags.getFIntUGCValidationVertexDensityThreshold)
local VertexDensityBounded = {}
VertexDensityBounded.categories = {
	ValidationEnums.UploadCategory.LAYERED_CLOTHING,
	ValidationEnums.UploadCategory.EYEBROW_EYELASH,
}
VertexDensityBounded.requiredData = { ValidationEnums.SharedDataMember.renderMeshesData }
VertexDensityBounded.expectedFailures = {}

function VertexDensityBounded.run(call, p)
	for _, v in p.renderMeshesData do
		local editableMeshMaxNearbyVerticesCollisions = UGCValidationService:GetEditableMeshMaxNearbyVerticesCollisions(
			v.editable,
			v.scale
		)

		if getFIntUGCValidationVertexDensityThreshold() < editableMeshMaxNearbyVerticesCollisions then
			call:fail(ErrorSourceStrings.Keys.MeshGeometry_VertexDensityExceeded, {})
		end
	end
end

return VertexDensityBounded