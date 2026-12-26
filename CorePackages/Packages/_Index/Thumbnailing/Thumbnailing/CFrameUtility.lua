local CFrameUtility = {}

function CFrameUtility.CalculateTargetCFrame(cframe: CFrame): CFrame
	local vector
	if math.abs(cframe.LookVector.Y) > 0.9 then
		vector = cframe.UpVector
	else
		vector = cframe.LookVector
	end

	vector = Vector3.new(vector.X, 0, vector.Z).Unit

	return CFrame.lookAt(cframe.Position, cframe.Position + vector)
end

function CFrameUtility.AdjustTargetCFrameWithExtents(targetCFrame: CFrame, vector3: Vector3, vector3_2: Vector3)
	local midpoint = (vector3 + vector3_2) / 2
	local difference = targetCFrame - targetCFrame.Position
	midpoint = difference * midpoint
	targetCFrame += midpoint
	return targetCFrame
end

function CFrameUtility.CalculateTargetCFrameWithExtents(cframe: CFrame, vector3: Vector3, vector3_2: Vector3)
	local targetCFrame = CFrameUtility.CalculateTargetCFrame(cframe)
	return CFrameUtility.AdjustTargetCFrameWithExtents(targetCFrame, vector3, vector3_2)
end

return CFrameUtility