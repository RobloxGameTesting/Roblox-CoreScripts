local function getDiffBetweenOrientations(cframe: CFrame, cframe2: CFrame): number
	local _, angle = (cframe * cframe2:Inverse()):ToAxisAngle()
	return math.deg(angle)
end

return getDiffBetweenOrientations