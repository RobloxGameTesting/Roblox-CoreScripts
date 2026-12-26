local Constants = require(script.Parent.Parent.Constants)

local function computeOrbitHeadCFrame(data): CFrame?
	local focusPartName = data.focusPartName or Constants.DefaultFocusPartName
	local part = data.character:FindFirstChild(focusPartName)
	if not part or not part:IsA("BasePart") then
		return nil
	end

	local baseDistance = data.baseDistance or Constants.DefaultOrbitBaseDistance
	local fieldOfViewDeg = data.fieldOfViewDeg or Constants.DefaultOrbitFieldOfViewDeg
	local layout = data.layout

	local position = part.Position

	local fieldOfViewForDistanceScaleDeg = data.fieldOfViewForDistanceScaleDeg or fieldOfViewDeg
	local v = 1
	if
		fieldOfViewForDistanceScaleDeg > 0
		and fieldOfViewDeg > 0
		and fieldOfViewForDistanceScaleDeg ~= fieldOfViewDeg
	then
		v = math.tan(math.rad(fieldOfViewForDistanceScaleDeg * 0.5)) / math.tan(math.rad(fieldOfViewDeg * 0.5))
	end
	local product = baseDistance * data.distanceScale * v

	local ratio = (layout.cutoutTopOffset + layout.cutoutDiameter * 0.5) / math.max(layout.viewportHeight, 1)

	local v2 = (0.5 - ratio) * product * math.tan(math.rad(fieldOfViewDeg * 0.5)) * 2

	local target = position + Vector3.new(0, -v2, 0)

	local cframe = CFrame.new(position) * CFrame.Angles(0, math.rad(data.yRotDeg), 0)
	local position2 = (cframe * CFrame.new(0, 0.05, -product)).Position
	return CFrame.lookAt(position2, target)
end

return computeOrbitHeadCFrame