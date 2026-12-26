local function isHeader(configuration): boolean
	return configuration.Name == "SnapshotHeader" and configuration:IsA("Configuration")
end

local function typeError(p: string, p2: string, value)
	error(`Snapshot3D: SnapshotHeader.{p} must be a {p2}, got {typeof(value)}`)
end

local function isFinite(value: number): boolean -- 4 equivalent calls inferred from this helper
	return value == value and math.abs(value) ~= math.huge
end

local function isFiniteCFrame(cframe: CFrame): boolean
	for _, v in { cframe:GetComponents() } do
		if not isFinite(v) then -- inferred equivalent call
			return false
		end
	end
	return true
end

local function finiteError(value: string, p)
	error(`Snapshot3D: SnapshotHeader.{value} must be finite, got {p}`)
end

local function read(instance)
	local presentationOrigin = instance:GetAttribute("PresentationOrigin")
	if typeof(presentationOrigin) ~= "Vector3" then
		return typeError("PresentationOrigin", "Vector3", presentationOrigin)
	end
	if
		not isFinite(presentationOrigin.X) -- inferred equivalent call
		or not isFinite(presentationOrigin.Y) -- inferred equivalent call
		or not isFinite(presentationOrigin.Z) -- inferred equivalent call
	then
		return finiteError("PresentationOrigin", presentationOrigin)
	end
	local selectionCameraCFrame = instance:GetAttribute("SelectionCameraCFrame")
	if typeof(selectionCameraCFrame) ~= "CFrame" then
		return typeError("SelectionCameraCFrame", "CFrame", selectionCameraCFrame)
	end
	if not isFiniteCFrame(selectionCameraCFrame) then
		return finiteError("SelectionCameraCFrame", selectionCameraCFrame)
	end
	local selectionFovDeg = instance:GetAttribute("SelectionFovDeg")
	if typeof(selectionFovDeg) ~= "number" then
		return typeError("SelectionFovDeg", "number", selectionFovDeg)
	end

	if not (selectionFovDeg >= 1 and selectionFovDeg <= 120) then
		error(
			`Snapshot3D: SnapshotHeader.SelectionFovDeg must be between {1} and {120}, got {selectionFovDeg}`
		)
	end
	return {
		presentationOrigin = presentationOrigin,
		cameraCFrame = selectionCameraCFrame,
		fieldOfView = selectionFovDeg,
	}
end

return {
	HEADER_NAME = "SnapshotHeader",
	isHeader = isHeader,
	read = read,
}