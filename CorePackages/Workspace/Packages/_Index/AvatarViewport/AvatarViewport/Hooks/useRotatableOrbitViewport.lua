local AvatarViewport = script:FindFirstAncestor("AvatarViewport")
local parent = AvatarViewport.Parent

local React = require(parent.React)

local Constants = require(AvatarViewport.Constants)
local Types = require(AvatarViewport.Types)
local useAvatarViewportScene = require(AvatarViewport.Hooks.useAvatarViewportScene)
local useViewportModelLoader = require(AvatarViewport.Hooks.useViewportModelLoader)
local useViewportOrbitInteractions = require(AvatarViewport.Hooks.useViewportOrbitInteractions)
local useViewportGamepadOrbit = require(AvatarViewport.Hooks.useViewportGamepadOrbit)
local useOrbitHeadCamera = require(AvatarViewport.Hooks.useOrbitHeadCamera)

local function useRotatableOrbitViewport(data)
	local ref = React.useRef(function(_) end)

	local refs = useAvatarViewportScene()

	local viewportOrbitInteractions = useViewportOrbitInteractions({
		initialYRotDeg = data.committedYRotDeg or data.initialYRotDeg,
		distanceScale = data.distanceScale,
		onYRotDegChanged = data.onYRotDegChanged,
		onDistanceScaleChanged = data.onDistanceScaleChanged,
		onCameraUpdateRequested = function()
			ref.current()
		end,
	})

	useViewportGamepadOrbit({
		applyYawDelta = viewportOrbitInteractions.applyYawDelta,
		applyZoomGesture = viewportOrbitInteractions.applyZoomGesture,
		onOrbitEnded = viewportOrbitInteractions.commitYaw,
		actionName = data.gamepadActionName,
	})

	local viewportModelLoader = useViewportModelLoader({
		modelSource = data.modelSource,
		worldModelRef = refs.worldModel,
		onModelReady = function(p)
			viewportOrbitInteractions.resetYaw(data.committedYRotDeg or data.initialYRotDeg)
			if data.onModelReady then
				data.onModelReady(p)
			end
		end,
	})

	local config = React.useMemo(
		function()
			return {
				baseDistance = data.baseDistance or Constants.DefaultOrbitBaseDistance,
				fieldOfViewDeg = data.fieldOfViewDeg or Constants.DefaultOrbitFieldOfViewDeg,
				fieldOfViewForDistanceScaleDeg = data.fieldOfViewForDistanceScaleDeg,
				focusPartName = data.focusPartName or Constants.DefaultFocusPartName,
				layout = data.layout,
			}
		end,
		{
			data.baseDistance,
			data.fieldOfViewDeg,
			data.fieldOfViewForDistanceScaleDeg,
			data.focusPartName,
			data.layout,
			data.layout.viewportHeight,
			data.layout.cutoutTopOffset,
			data.layout.cutoutDiameter,
		}
	)

	local orbitHeadCamera = useOrbitHeadCamera({
		cameraRef = refs.camera,
		model = viewportModelLoader.model,
		yRotDeg = viewportOrbitInteractions.yRotDeg,
		yRotDegRef = viewportOrbitInteractions.yRotDegRef,
		distanceScale = data.distanceScale,
		distanceScaleRef = viewportOrbitInteractions.distanceScaleRef,
		config = config,
		frameCloseupPreviewCamera = data.frameCloseupPreviewCamera,
	})
	ref.current = orbitHeadCamera.frameCamera

	React.useEffect(function()
		if data.committedYRotDeg ~= nil then
			viewportOrbitInteractions.resetYaw(data.committedYRotDeg)
		end
	end, { data.committedYRotDeg, viewportOrbitInteractions.resetYaw })

	return {
		refs = refs,
		inputHandlers = viewportOrbitInteractions.inputHandlers,
		modelLoader = {
			isLoading = viewportModelLoader.isLoading,
			isReady = viewportModelLoader.isReady,
			model = viewportModelLoader.model,
		},
		frameCamera = orbitHeadCamera.frameCamera,
		resetYaw = viewportOrbitInteractions.resetYaw,
	}
end

return useRotatableOrbitViewport