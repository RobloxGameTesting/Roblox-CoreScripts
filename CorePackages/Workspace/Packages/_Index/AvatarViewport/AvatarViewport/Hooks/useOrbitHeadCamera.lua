local TweenService = game:GetService("TweenService")

local AvatarViewport = script:FindFirstAncestor("AvatarViewport")
local parent = AvatarViewport.Parent

local React = require(parent.React)

local computeOrbitHeadCFrame = require(AvatarViewport.Camera.computeOrbitHeadCFrame)
local Constants = require(AvatarViewport.Constants)
local Types = require(AvatarViewport.Types)

local function useOrbitHeadCamera(data)
	local ref = React.useRef(nil)

	local ref2 = React.useRef(data.config)
	ref2.current = data.config
	local ref3 = React.useRef(data.frameCloseupPreviewCamera)
	ref3.current = data.frameCloseupPreviewCamera

	local ref4 = React.useRef(data.yRotDeg)
	local ref5 = React.useRef(data.distanceScale)
	local yRotDegRef = data.yRotDegRef or ref4
	local distanceScaleRef = data.distanceScaleRef or ref5

	if not data.yRotDegRef then
		ref4.current = data.yRotDeg
	end
	if not data.distanceScaleRef then
		ref5.current = data.distanceScale
	end

	local callback = React.useCallback(function()
		local current = ref.current
		if current then
			current:Cancel()
			ref.current = nil
		end
	end, {})

	local frameCamera = React.useCallback(function(p)
		local current = data.cameraRef.current
		local model = data.model
		if not current or not model then
			return
		end

		local refCurrent = ref2.current

		local current2 = ref3.current

		local cframe
		if current2 then
			cframe = current2({
				character = model,
				yRotDeg = yRotDegRef.current,
				distanceScale = distanceScaleRef.current,
				config = refCurrent,
			})
		else
			cframe = computeOrbitHeadCFrame({
				character = model,
				yRotDeg = yRotDegRef.current,
				distanceScale = distanceScaleRef.current,
				baseDistance = refCurrent.baseDistance,
				fieldOfViewDeg = refCurrent.fieldOfViewDeg,
				fieldOfViewForDistanceScaleDeg = refCurrent.fieldOfViewForDistanceScaleDeg,
				focusPartName = refCurrent.focusPartName,
				layout = refCurrent.layout,
			})
		end

		if not cframe then
			return
		end

		current.FieldOfView = refCurrent.fieldOfViewDeg

		if p and p.tween then
			callback()
			local tween = TweenService:Create(current, Constants.EmoteCameraTweenInfo, {
				CFrame = cframe,
			})
			ref.current = tween
			tween.Completed:Connect(function()
				if ref.current == tween then
					ref.current = nil
				end
			end)
			tween:Play()
		else
			callback()
			current.CFrame = cframe
		end
	end, { data.model, callback, data.cameraRef })

	React.useEffect(
		function()
			frameCamera()
		end,
		{
			data.yRotDeg,
			data.distanceScale,
			data.model,
			data.config.fieldOfViewDeg,
			data.config.fieldOfViewForDistanceScaleDeg,
			data.config.layout.viewportHeight,
			data.config.layout.cutoutTopOffset,
			data.config.layout.cutoutDiameter,
			frameCamera,
		}
	)

	React.useEffect(function()
		return function()
			callback()
		end
	end, { callback })

	return { frameCamera = frameCamera }
end

return useOrbitHeadCamera