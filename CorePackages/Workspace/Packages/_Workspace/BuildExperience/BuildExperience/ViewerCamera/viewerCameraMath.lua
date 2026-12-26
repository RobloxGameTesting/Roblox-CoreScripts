local function grab(cframe: CFrame, vector3: Vector3, vector3_2: Vector3, vector: Vector3): CFrame?
	local dot = (cframe.Position - vector3):Dot(vector3_2)
	local currentVector3 = vector3_2
	if dot < 0 then
		currentVector3 = -vector3_2
		dot = -dot
	end
	local vectorDot = vector:Dot(currentVector3)
	if dot < 0.001 or vectorDot > -0.05 then
		return nil
	end
	return CFrame.new(vector3 - vector * (dot / -vectorDot)) * cframe.Rotation
end

return { grab = grab }