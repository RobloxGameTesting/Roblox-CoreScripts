local AvatarExperienceProfilePictureEditor = script:FindFirstAncestor("AvatarExperienceProfilePictureEditor")
local parent = AvatarExperienceProfilePictureEditor.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local AvatarViewport = require(parent.AvatarViewport)
local applyCloseupPreviewPose = require(AvatarExperienceProfilePictureEditor.Shared.applyCloseupPreviewPose)
local frameCloseupPreviewCamera = require(AvatarExperienceProfilePictureEditor.Shared.frameCloseupPreviewCamera)
local PreviewCutoutOverlay = require(script.Parent.PreviewCutoutOverlay)
local ProfilePictureCameraControlBar = require(script.Parent.ProfilePictureCameraControlBar)
local useRotatableAvatarPreviewViewModel = require(script.Parent.useRotatableAvatarPreviewViewModel)
local FFlagEditProfileImageCameraControlBar = require(AvatarExperienceProfilePictureEditor.Flags.FFlagEditProfileImageCameraControlBar)
local SharedFlags = require(parent.SharedFlags)
local FFlagEditProfileImageRigTypeOverride = SharedFlags.FFlagEditProfileImageRigTypeOverride
local View = Foundation.View
local Loading = Foundation.Loading
local IconSize = Foundation.Enums.IconSize
local useTokens = Foundation.Hooks.useTokens

local CameraMath = AvatarViewport.CameraMath
local useRotatableOrbitViewport = AvatarViewport.useRotatableOrbitViewport
local AvatarViewportScene = AvatarViewport.AvatarViewportScene
local ViewportInteractionOverlay = AvatarViewport.ViewportInteractionOverlay

local function stopAnimatorTracks(animator) -- 1 equivalent call inferred from this helper
	if not animator then
		return
	end
	for _, playingAnimationTrack in animator:GetPlayingAnimationTracks() do
		playingAnimationTrack:Stop(0)
	end
end

local function RotatableAvatarPreview(props)
	local tokens = useTokens()
	local cutoutSize = props.cutoutSize
	local width = props.width
	local height = props.height
	local cutoutTopOffset = props.cutoutTopOffset
	local distanceScale = CameraMath.clampDistanceScale(props.distanceScale)

	local rotatableAvatarPreviewViewModel
	if FFlagEditProfileImageCameraControlBar then
		rotatableAvatarPreviewViewModel = useRotatableAvatarPreviewViewModel({
			isDisabled = props.isCameraControlBarDisabled,
			distanceScale = distanceScale,
			committedYRotDeg = props.committedYRotDeg,
			onDistanceScaleChanged = props.onDistanceScaleChanged,
			onYRotDegChanged = props.onYRotDegChanged,
		})
	end

	local layout = React.useMemo(function()
		return {
			viewportHeight = height,
			cutoutTopOffset = cutoutTopOffset,
			cutoutDiameter = cutoutSize,
		}
	end, { height, cutoutTopOffset, cutoutSize })

	local frameCloseupPreviewCamera2 = React.useMemo(function()
		return function(data)
			return frameCloseupPreviewCamera({
				character = data.character,
				yRotDeg = data.yRotDeg,
				distanceScale = data.distanceScale,
				layout = layout,
				fieldOfViewDeg = data.config.fieldOfViewDeg,
				fieldOfViewForDistanceScaleDeg = data.config.fieldOfViewForDistanceScaleDeg,
			})
		end
	end, { layout })

	local ref = React.useRef(0)

	local modelSources = React.useMemo(
		function()
			if FFlagEditProfileImageRigTypeOverride and props.rigTypeOverride then
				return AvatarViewport.ModelSources.fromUserIdWithRigType(props.userId, props.rigTypeOverride)
			end
			return AvatarViewport.ModelSources.fromUserId(props.userId)
		end,
		{
			props.userId,
			if FFlagEditProfileImageRigTypeOverride then props.rigTypeOverride or false else nil,
		}
	)

	local rotatableOrbitViewport = useRotatableOrbitViewport({
		modelSource = modelSources,
		distanceScale = distanceScale,
		fieldOfViewDeg = props.fieldOfViewDeg,
		fieldOfViewForDistanceScaleDeg = props.fieldOfViewForDistanceScaleDeg,
		committedYRotDeg = props.committedYRotDeg,
		onYRotDegChanged = props.onYRotDegChanged,
		onDistanceScaleChanged = props.onDistanceScaleChanged,
		gamepadActionName = "EditProfileRotatableAvatarPreviewOrbit",
		layout = layout,
		frameCloseupPreviewCamera = frameCloseupPreviewCamera2,
	})

	React.useEffect(
		function()
			if not rotatableOrbitViewport.modelLoader.isReady or not rotatableOrbitViewport.modelLoader.model then
				return
			end

			ref.current += 1
			local current = ref.current
			local model = rotatableOrbitViewport.modelLoader.model
			local emoteAssetId = props.emoteAssetId

			task.spawn(function()
				local humanoid = model:FindFirstChildOfClass("Humanoid")
				local animator = if humanoid then humanoid:FindFirstChildOfClass("Animator") else nil
				stopAnimatorTracks(animator) -- inferred equivalent call
				applyCloseupPreviewPose(model, emoteAssetId)
				if ref.current ~= current then
					return
				end
				rotatableOrbitViewport.frameCamera({ tween = true })
			end)

			return function()
				ref.current += 1
			end
		end,
		{
			props.emoteAssetId,
			rotatableOrbitViewport.modelLoader.isReady,
			rotatableOrbitViewport.modelLoader.model,
			rotatableOrbitViewport.frameCamera,
		}
	)

	local surface_300 = tokens.Color.Surface.Surface_300
	local color3 = surface_300.Color3
	local transparency = surface_300.Transparency or 0
	local xOffset = math.max(0, math.floor((width - cutoutSize) / 2 + 0.5))

	return React.createElement(View, {
		Size = if props.fillContainer then UDim2.fromScale(1, 1) else UDim2.fromOffset(width, height),
		backgroundStyle = surface_300,
	}, {
		Viewport = React.createElement(AvatarViewportScene, {
			size = UDim2.fromScale(1, 1),
			backgroundColor3 = color3,
			backgroundTransparency = transparency,
			refs = rotatableOrbitViewport.refs,
		}),

		CutoutOverlay = React.createElement(PreviewCutoutOverlay, {
			width = width,
			height = height,
			cutoutSize = cutoutSize,
			cutoutTopOffset = cutoutTopOffset,
			frameImage = props.frameImage,
		}),

		LoadingSpinner = if rotatableOrbitViewport.modelLoader.isLoading
			then React.createElement(
				View,
				{ tag = "align-x-center align-y-center size-full", ZIndex = 5 },
				{
					Spinner = React.createElement(Loading, { size = IconSize.Large }),
				}
			)
			else nil,

		CameraControlBar = if rotatableAvatarPreviewViewModel and rotatableAvatarPreviewViewModel.showCameraControlBar
			then React.createElement(ProfilePictureCameraControlBar, {
				topOffset = cutoutTopOffset,
				zIndex = 6,
				onZoomIn = rotatableAvatarPreviewViewModel.onZoomIn,
				onZoomOut = rotatableAvatarPreviewViewModel.onZoomOut,
				onRotateLeft = rotatableAvatarPreviewViewModel.onRotateLeft,
				onRotateRight = rotatableAvatarPreviewViewModel.onRotateRight,
			})
			else nil,

		InteractionOverlay = React.createElement(ViewportInteractionOverlay, {
			name = "InteractionOverlay",
			size = UDim2.fromOffset(cutoutSize, cutoutSize),
			position = UDim2.fromOffset(xOffset, cutoutTopOffset),
			zIndex = 5,
			inputHandlers = rotatableOrbitViewport.inputHandlers,
		}),
	})
end

return RotatableAvatarPreview