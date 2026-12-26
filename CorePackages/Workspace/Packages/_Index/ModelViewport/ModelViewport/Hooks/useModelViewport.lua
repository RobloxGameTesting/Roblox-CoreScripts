local RunService = game:GetService("RunService")

local ModelViewport = script:FindFirstAncestor("ModelViewport")
local parent = ModelViewport.Parent

local React = require(parent.React)

local Constants = require(ModelViewport.Constants)
local RotationMode = require(ModelViewport.Enums.RotationMode)
local Types = require(ModelViewport.Types)
local createCameraController = require(ModelViewport.createCameraController)
local useModelViewportScene = require(ModelViewport.Hooks.useModelViewportScene)
local useViewportGamepadInput = require(ModelViewport.Hooks.useViewportGamepadInput)
local useViewportPointerInput = require(ModelViewport.Hooks.useViewportPointerInput)

local v = {}
local v2 = {}

local function applyCameraToScene(sceneRefs, p)
	local current = sceneRefs.camera.current
	local viewportFrameCurrent = sceneRefs.viewportFrame.current
	if not current or not viewportFrameCurrent then
		return
	end
	local absoluteSize = viewportFrameCurrent.AbsoluteSize
	if absoluteSize.X <= 0 or absoluteSize.Y <= 0 then
		return
	end
	local cameraCFrame = p.getCameraCFrame(absoluteSize.X / absoluteSize.Y)
	if cameraCFrame then
		current.FieldOfView = p.getFieldOfViewDeg()
		current.CFrame = cameraCFrame
	end
end

local function useModelViewport(data)
	local framing = data.framing or v
	local interaction = data.interaction or v2
	local sceneRefs = useModelViewportScene()
	local ref = React.useRef(nil)
	local ref2 = React.useRef(framing)
	ref2.current = framing
	local ref3 = React.useRef(data.onInteractionEnded)
	ref3.current = data.onInteractionEnded

	local result = React.useState(function()
		local cameraController
		local function onChanged()
			applyCameraToScene(sceneRefs, cameraController)

			local current = ref.current
			if cameraController.isTransitioning() then
				if not current then
					ref.current = RunService.RenderStepped:Connect(cameraController.step)
				end
			elseif current then
				current:Disconnect()
				ref.current = nil
			end
		end
		cameraController = createCameraController({
			framing = framing,
			interaction = interaction,
			onChanged = onChanged,
		})
		return cameraController
	end)

	React.useLayoutEffect(function()
		result.setOptions(framing, interaction)
	end, { result, framing, interaction })

	local ref4 = React.useRef(nil)
	React.useLayoutEffect(function()
		local focus = framing.focus
		if focus ~= ref4.current then
			ref4.current = focus

			result.setModel(data.model, false)
			result.focusOn(focus, ref2.current.transition)
		else
			result.setModel(data.model, true)
		end
	end, { result, data.model, framing.focus })

	local ref5 = React.useRef(nil)
	local ref6 = React.useRef(nil)
	local ref7 = React.useRef(nil)
	local current = React.useCallback(function()
		local current = sceneRefs.viewportFrame.current
		local cameraCurrent = sceneRefs.camera.current
		if current == ref5.current and cameraCurrent == ref6.current then
			return
		end
		ref6.current = cameraCurrent
		if current ~= ref5.current then
			ref5.current = current
			if ref7.current then
				ref7.current:Disconnect()
				ref7.current = nil
			end
			if current then
				ref7.current = current:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
					applyCameraToScene(sceneRefs, result)
				end)
			end
		end
		applyCameraToScene(sceneRefs, result)
	end, { sceneRefs, result })
	if sceneRefs.onSceneChanged then
		sceneRefs.onSceneChanged.current = current
	end
	React.useEffect(function()
		current()
	end)

	React.useEffect(function()
		return function()
			if ref7.current then
				ref7.current:Disconnect()
				ref7.current = nil
			end
			if ref.current then
				ref.current:Disconnect()
				ref.current = nil
			end
		end
	end, {})

	local enabled = interaction.enabled ~= false
	local rotation = interaction.rotation or RotationMode.Yaw
	local canRotate = rotation ~= RotationMode.None
	local canZoom = interaction.zoom ~= nil
	local canPan = interaction.pan ~= nil
	local enabled2 = enabled and (canRotate or canZoom or canPan)
	local degreesPerPixel = interaction.degreesPerPixel or Constants.DefaultDegreesPerPixel

	local onEnded = React.useCallback(function()
		local state = result.getState()
		local current = ref3.current
		if state and current then
			current(state)
		end
	end, { result })

	local viewportPointerInput = useViewportPointerInput({
		enabled = enabled2,
		canRotate = canRotate,
		canZoom = canZoom,
		canPan = canPan,
		onRotate = function(vector: Vector2)
			result.rotate(-vector.X * degreesPerPixel, vector.Y * degreesPerPixel)
		end,
		onZoom = result.zoomBySteps,
		onPan = function(vector2: Vector2)
			local current = sceneRefs.viewportFrame.current
			if current then
				result.panByPixels(vector2, current.AbsoluteSize)
			end
		end,
		onEnded = onEnded,
	})

	useViewportGamepadInput({
		enabled = enabled and (canRotate or canZoom),
		config = interaction.gamepad,
		rotation = rotation,
		canZoom = canZoom,
		onRotate = result.rotate,
		onZoom = result.zoomBySteps,
		onEnded = onEnded,
	})

	local reset = React.useCallback(function()
		result.reset(ref2.current.transition)
	end, { result })

	local focusOn = React.useCallback(function(a, b)
		result.focusOn(a, b)
	end, { result })

	return {
		sceneRefs = sceneRefs,
		inputHandlers = if enabled2 then viewportPointerInput else nil,
		reset = reset,
		refit = result.refit,
		focusOn = focusOn,
	}
end

return useModelViewport