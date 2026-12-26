local AvatarExperienceProfilePictureEditor = script:FindFirstAncestor("AvatarExperienceProfilePictureEditor")
local parent = AvatarExperienceProfilePictureEditor.Parent

local CFrameUtility = require(parent.Thumbnailing).CFrameUtility
local CameraUtility = require(parent.Thumbnailing).CameraUtility
local CharacterUtility = require(parent.Thumbnailing).CharacterUtility

local Constants = require(script.Parent.Parent.Constants)
local computeCutoutFieldOfViewDeg = require(script.Parent.computeCutoutFieldOfViewDeg)
local computeFocusAngleAboveCenterRad = require(script.Parent.computeFocusAngleAboveCenterRad)

local function frameCloseupPreviewCamera(data): CFrame?
	local character = data.character
	local head = character:FindFirstChild("Head")
	if not head or not head:IsA("BasePart") then
		return nil
	end

	local layout = data.layout
	local fieldOfViewDeg = data.fieldOfViewDeg or Constants.CameraFieldOfViewDeg
	local fieldOfViewForDistanceScaleDeg = data.fieldOfViewForDistanceScaleDeg or computeCutoutFieldOfViewDeg({
		viewportHeightPix = layout.viewportHeight,
		cutoutTopOffsetPix = layout.cutoutTopOffset,
		cutoutDiameterPix = layout.cutoutDiameter,
		cameraFieldOfViewDeg = fieldOfViewDeg,
	})

	local focusAngleAboveCenterRad = computeFocusAngleAboveCenterRad({
		viewportHeightPix = layout.viewportHeight,
		cutoutTopOffsetPix = layout.cutoutTopOffset,
		cutoutDiameterPix = layout.cutoutDiameter,
		cameraFieldOfViewDeg = fieldOfViewDeg,
	})

	local targetCFrame = CFrameUtility.CalculateTargetCFrame(head.CFrame)
	local headExtents, v = CharacterUtility.CalculateHeadExtents(character, targetCFrame)

	local product = CameraUtility.CalculateBaseDistanceToCamera(
		math.rad(fieldOfViewForDistanceScaleDeg),
		headExtents,
		v,
		CameraUtility.DefaultHeadMarginScale
	) * data.distanceScale

	local y = (headExtents.Y + v.Y) / 2
	local sum = targetCFrame + Vector3.new(0, y, 0)
	local cframe = sum * CFrame.Angles(0, math.rad(data.yRotDeg), 0)
	local position = (cframe * CFrame.new(0, 0, -product)).Position

	return CFrame.lookAt(position, sum.Position) * CFrame.fromEulerAnglesXYZ(-focusAngleAboveCenterRad, 0, 0)
end

return frameCloseupPreviewCamera