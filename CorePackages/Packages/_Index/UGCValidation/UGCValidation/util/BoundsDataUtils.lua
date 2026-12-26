local Package = script.Parent.Parent
local Types = require(Package.util.Types)

local calculateMinMax = require(Package.util.calculateMinMax)

local BoundsDataUtils = {}

function BoundsDataUtils.combineBounds(self, b)
	local overallBounds = {}

	overallBounds.minMeshCorner, overallBounds.maxMeshCorner = calculateMinMax(
		self.minMeshCorner,
		self.maxMeshCorner,
		b.minMeshCorner,
		b.maxMeshCorner
	)

	overallBounds.minRigAttachment, overallBounds.maxRigAttachment = calculateMinMax(
		self.minRigAttachment,
		self.maxRigAttachment,
		b.minRigAttachment,
		b.maxRigAttachment
	)

	BoundsDataUtils.setOverallBounds(overallBounds)
	return overallBounds
end

function BoundsDataUtils.expandMeshBounds(self, vector3: Vector3)
	self.minMeshCorner, self.maxMeshCorner = calculateMinMax(self.minMeshCorner, self.maxMeshCorner, vector3, vector3)
end

function BoundsDataUtils.expandRigAttachmentBounds(self, vector3: Vector3)
	self.minRigAttachment, self.maxRigAttachment = calculateMinMax(
		self.minRigAttachment,
		self.maxRigAttachment,
		vector3,
		vector3
	)
end

function BoundsDataUtils.setOverallBounds(overallBounds)
	overallBounds.minOverall, overallBounds.maxOverall = calculateMinMax(
		overallBounds.minMeshCorner,
		overallBounds.maxMeshCorner,
		overallBounds.minRigAttachment,
		overallBounds.maxRigAttachment
	)
end

function BoundsDataUtils.calculateBoundsCenters(self)
	local midpoint
	if self.minMeshCorner and self.maxMeshCorner then
		midpoint = (self.minMeshCorner + self.maxMeshCorner) / 2
	end

	local midpoint2
	if self.minRigAttachment and self.maxRigAttachment then
		midpoint2 = (self.minRigAttachment + self.maxRigAttachment) / 2
	end

	if self.minOverall and self.maxOverall then
		return midpoint, midpoint2, (self.minOverall + self.maxOverall) / 2
	end
	return midpoint, midpoint2, nil
end

function BoundsDataUtils.calculateBoundsDimensions(self)
	local meshCornerDifference
	if self.minMeshCorner and self.maxMeshCorner then
		meshCornerDifference = self.maxMeshCorner - self.minMeshCorner
	end

	local rigAttachmentDifference
	if self.minRigAttachment and self.maxRigAttachment then
		rigAttachmentDifference = self.maxRigAttachment - self.minRigAttachment
	end

	local overallDifference = if self.minOverall and self.maxOverall then self.maxOverall - self.minOverall else nil
	return meshCornerDifference, rigAttachmentDifference, overallDifference
end

return BoundsDataUtils