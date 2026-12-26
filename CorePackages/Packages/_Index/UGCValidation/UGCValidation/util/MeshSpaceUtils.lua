local Package = script.Parent.Parent

local BoundsDataUtils = require(Package.util.BoundsDataUtils)
local getAttachmentCFrameInPartSpace = require(Package.util.getAttachmentCFrameInPartSpace)

local MeshSpaceUtils = {}

local function toWorldSpace(vector3: Vector3, boundsDimensions: Vector3): Vector3 -- 2 equivalent calls inferred from this helper
	return vector3 * (boundsDimensions / 2)
end

local function calculateLocalSpaceTransform(cframe: CFrame, cframe2: CFrame): CFrame -- 1 equivalent call inferred from this helper
	local product = cframe.Rotation:Inverse() * cframe2.Rotation
	local position = cframe.Rotation:Inverse() * (cframe2.Position - cframe.Position)

	return CFrame.new(position) * product
end

function MeshSpaceUtils.clampAttachmentToBounds(p, p2, p3, value: number?)
	value = value or 0.001

	local product = p2.cframe * getAttachmentCFrameInPartSpace(p)

	local boundsCenters = BoundsDataUtils.calculateBoundsCenters(p2.boundsData)
	local boundsDimensions = BoundsDataUtils.calculateBoundsDimensions(p2.boundsData)
	assert(boundsCenters, "meshCenterPos is nil")
	assert(boundsDimensions, "meshDimensions is nil")

	local vector = product.Position - boundsCenters
	local worldSpace = toWorldSpace(p3.min, boundsDimensions) -- inferred equivalent call
	local worldSpace2 = toWorldSpace(p3.max, boundsDimensions) -- inferred equivalent call

	local vector_2 = {}
	for _, key in { "X", "Y", "Z" } do
		vector_2[key] = {}
		vector_2[key].min, vector_2[key].max = worldSpace[key] + value, worldSpace2[key] - value
		if vector_2[key].min > vector_2[key].max then
			local midpoint = (worldSpace[key] + worldSpace2[key]) * 0.5
			local entry, entry2 = vector_2[key], vector_2[key]
			entry.min = midpoint
			entry2.max = midpoint
		end
	end

	local vector3 = Vector3.new(
		math.clamp(vector.X, vector_2.X.min, vector_2.X.max),
		math.clamp(vector.Y, vector_2.Y.min, vector_2.Y.max),
		math.clamp(vector.Z, vector_2.Z.min, vector_2.Z.max)
	)

	local sum = boundsCenters + vector3
	local sum2 = product.Rotation + sum

	return calculateLocalSpaceTransform(p2.cframe, sum2) -- inferred equivalent call
end

return MeshSpaceUtils