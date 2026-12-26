local AvatarExperienceProfilePictureEditor = script:FindFirstAncestor("AvatarExperienceProfilePictureEditor")
local parent = AvatarExperienceProfilePictureEditor.Parent

local React = require(parent.React)
local Responsive = require(parent.Responsive)
local AvatarViewport = require(parent.AvatarViewport)

local CameraMath = AvatarViewport.CameraMath

local yRotDeg = CameraMath.getYRotDegFromSliderValue(1)

local function useRotatableAvatarPreviewViewModel(data)
	local lastInput = Responsive.useLastInput()

	local showCameraControlBar = not data.isDisabled and lastInput ~= Responsive.Input.Touch

	local onZoomIn = React.useCallback(function()
		data.onDistanceScaleChanged(
			CameraMath.adjustDistanceScaleBySliderStep(data.distanceScale, 1)
		)
	end, { data.distanceScale, data.onDistanceScaleChanged })

	local onZoomOut = React.useCallback(function()
		data.onDistanceScaleChanged(
			CameraMath.adjustDistanceScaleBySliderStep(data.distanceScale, -1)
		)
	end, { data.distanceScale, data.onDistanceScaleChanged })

	local onRotateLeft = React.useCallback(function()
		data.onYRotDegChanged(CameraMath.clampYRotDeg(data.committedYRotDeg + yRotDeg))
	end, { data.committedYRotDeg, data.onYRotDegChanged })

	local onRotateRight = React.useCallback(function()
		data.onYRotDegChanged(CameraMath.clampYRotDeg(data.committedYRotDeg - yRotDeg))
	end, { data.committedYRotDeg, data.onYRotDegChanged })

	return {
		showCameraControlBar = showCameraControlBar,
		onZoomIn = onZoomIn,
		onZoomOut = onZoomOut,
		onRotateLeft = onRotateLeft,
		onRotateRight = onRotateRight,
	}
end

return useRotatableAvatarPreviewViewModel