local VrSpatialUi = script:FindFirstAncestor("VrSpatialUi")
local parent = VrSpatialUi.Parent
local React = require(parent.React)
local UIManager = require(VrSpatialUi.UIManager)
local InExperienceUIVRIXP = require(parent.SharedExperimentDefinition).InExperienceUIVRIXP

local function checkAndScalePart(part, vector: Vector2) -- 2 equivalent calls inferred from this helper
	local additionalCameraScaleIfNeeded = UIManager.getInstance():getAdditionalCameraScaleIfNeeded()
	if part and part.current then
		part.current.Size = Vector3.new(
			vector.X * additionalCameraScaleIfNeeded,
			vector.Y * additionalCameraScaleIfNeeded,
			part.current.Size.Z
		)
	end
end

local function useHeadScale(p, vector: Vector2)
	local state, setState = React.useState(function()
		return UIManager.getInstance():getAdditionalCameraScaleIfNeeded()
	end)
	React.useEffect(function()
		if InExperienceUIVRIXP:isSpatialUIScalingFixEnabled() then
			checkAndScalePart(p, vector) -- inferred equivalent call
		else
			setState(UIManager.getInstance():getAdditionalCameraScaleIfNeeded())
		end
		local currentCamera = workspace.CurrentCamera
		local headScaleChangedConnection = currentCamera:GetPropertyChangedSignal("HeadScale"):Connect(function()
			if InExperienceUIVRIXP:isSpatialUIScalingFixEnabled() then
				checkAndScalePart(p, vector) -- inferred equivalent call
			else
				setState(UIManager.getInstance():getAdditionalCameraScaleIfNeeded())
			end
		end)
		return function()
			headScaleChangedConnection:Disconnect()
		end
	end, if InExperienceUIVRIXP:isSpatialUIScalingFixEnabled() then { p, vector } else {})
	return state, setState
end

return useHeadScale