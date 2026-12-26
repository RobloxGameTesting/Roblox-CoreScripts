local CorePackages = game:GetService("CorePackages")
local RunService = game:GetService("RunService")

local Roact = require(CorePackages.Packages.Roact)
local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)

local UIBlox = require(CorePackages.Packages.UIBlox)
local Foundation = require(CorePackages.Packages.Foundation)
local Progress = Foundation.Progress
local Skeleton = Foundation.Skeleton
local Text = Foundation.Text
local View = Foundation.View
local ProgressShape = Foundation.Enums.ProgressShape
local ProgressSize = Foundation.Enums.ProgressSize

local withStyle = UIBlox.Style.withStyle
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local t = require(CorePackages.Packages.t)
local Images = UIBlox.App.ImageSet.Images
local Constants = require(script.Parent.Parent.Parent.Constants)
local MakeupPreviewUtils = require(script.Parent.Parent.Parent.MakeupPreviewUtils)
local FFlagIECPublishValidationLoadingUI = require(script.Parent.Parent.Parent.Flags.FFlagIECPublishValidationLoadingUI)
local CharacterUtility = require(CorePackages.Packages.Thumbnailing).CharacterUtility
local CameraUtility = require(CorePackages.Packages.Thumbnailing).CameraUtility
local CFrameUtility = require(CorePackages.Packages.Thumbnailing).CFrameUtility
local EmoteUtility = require(CorePackages.Packages.Thumbnailing).EmoteUtility

local IconButton = UIBlox.App.Button.IconButton
local IconSize = UIBlox.App.ImageSet.Enum.IconSize
local iconsactionspreviewExpand = Images["icons/actions/previewExpand"]
local component_assetsdropshadow_25 = Images["component_assets/dropshadow_25"]

local udim = UDim2.new(0.4, 50, 0.15, 10)
local udim_2 = UDim2.new(0.5, 0, 1, 0)

local ObjectViewport = Roact.PureComponent:extend("ObjectViewport")

local function getReviewingCreationText() -- 1 equivalent call inferred from this helper
	local success, result = pcall(
		RobloxTranslator.FormatByKey,
		RobloxTranslator,
		"CoreScripts.PublishCommon.ReviewingCreation"
	)
	return if success then result else "Reviewing your creation..."
end

ObjectViewport.validateProps = t.strictInterface({
	model = t.optional(t.instanceOf("Model")),
	fieldOfView = t.optional(t.number),
	isLoading = t.optional(t.boolean),

	useFullBodyCameraSettings = t.optional(t.boolean),
	openPreviewView = t.optional(t.callback),
	LayoutOrder = t.optional(t.number),
	isHumanoidModel = t.optional(t.boolean),
	isMakeupPreview = t.optional(t.boolean),
})

function ObjectViewport:createCamera()
	local camera = Instance.new("Camera")
	camera.CameraType = Enum.CameraType.Scriptable
	camera.Parent = self.worldModelRef:getValue()
	camera.HeadLocked = true
	camera.VRTiltAndRollEnabled = true

	return camera
end

function ObjectViewport:init()
	self.worldModelRef = Roact.createRef()
	self.camera, self.updateCamera = Roact.createBinding(nil)
	self.isMounted = false
end

local function getCameraDistance(degrees, vector) -- 1 equivalent call inferred from this helper
	local x, y, z = vector.X, vector.Y, vector.Z
	local max = math.max(x, y, z)
	local v = 1 / math.tan(math.rad(degrees) / 2)
	return max / 2 * v + z / 2
end

function ObjectViewport:setupViewportForAsset()
	if not self.props.model then
		return
	end

	local clone = self.props.model:Clone()
	clone.Parent = self.worldModelRef:getValue()
	local v, v2

	if clone:IsA("Model") then
		clone:MoveTo(Vector3.zero)
		local headPreviewCameraData
		local v3
		if self.props.isMakeupPreview then
			headPreviewCameraData, v3 = MakeupPreviewUtils.getHeadPreviewCameraData(clone)
		end
		v = headPreviewCameraData or clone:GetModelCFrame()
		v2 = v3 or clone:GetExtentsSize()
	else
		local meshPart = clone:FindFirstChildWhichIsA("MeshPart", true)
		if not meshPart then
			return
		end

		meshPart.CFrame = CFrame.new(0, 0, 0)
		v = meshPart.CFrame
		v2 = meshPart.Size
	end

	local lookVector = v.lookVector

	local camera = self:createCamera()

	local fieldOfView = if self.props.fieldOfView then self.props.fieldOfView else 30
	local cameraDistance = getCameraDistance(fieldOfView, v2) -- inferred equivalent call
	local vector2 = Vector2.new(5, 20)

	local currentLookVector = lookVector
	local x = math.rad(vector2.X)
	local y = math.rad(vector2.Y)

	currentLookVector = CFrame.fromAxisAngle(Vector3.xAxis, x):VectorToWorldSpace(currentLookVector)
	currentLookVector = CFrame.fromAxisAngle(Vector3.yAxis, y):VectorToWorldSpace(currentLookVector)

	local position = v.Position + currentLookVector * cameraDistance
	local cframe = CFrame.new(position, v.Position)

	camera.CFrame = cframe
	camera.FieldOfView = fieldOfView

	self.updateCamera(camera)
end

function ObjectViewport:setupViewport()
	local clone = self.props.model:Clone()
	assert(clone.PrimaryPart, "The Model should have a PrimaryPart for setting up Camera")
	clone.Parent = self.worldModelRef:getValue()
	clone:MoveTo(Vector3.zero)

	local useFullBodyCameraSettings = self.props.useFullBodyCameraSettings

	if useFullBodyCameraSettings then
		EmoteUtility.SetPlayerCharacterPoseWithMoodFallback(clone)

		RunService.PostSimulation:Wait()
		if not self.isMounted then
			return
		end
	end
	local camera = self:createCamera()
	local targetCFrame

	if useFullBodyCameraSettings then
		local targetCFrame2 = CFrameUtility.CalculateTargetCFrame(clone.Head.CFrame)
		targetCFrame = targetCFrame2 - targetCFrame2.Position + clone.PrimaryPart.CFrame.Position
	else
		targetCFrame = clone.PrimaryPart.CFrame
	end

	local minExtent, maxExtent = CharacterUtility.CalculateModelExtents(clone, targetCFrame)
	local state = {
		optFieldOfView = if self.props.fieldOfView then self.props.fieldOfView else 30,
		targetCFrame = targetCFrame,
		minExtent = minExtent,
		maxExtent = maxExtent,
		extentScale = 1,
	}
	if useFullBodyCameraSettings then
		state.optCameraXRot = CameraUtility.XRotForFullBody
		state.optCameraDistanceScale = CameraUtility.DistanceScaleForFullBody
		state.extentScale = CameraUtility.DefaultBodyMarginScale
	else
		state.optCameraYRot = 25
	end
	CameraUtility.SetupCamera(camera, state)
	self.updateCamera(camera)
end

function ObjectViewport:didMount()
	self.isMounted = true
	task.spawn(function()
		if not self.props.isLoading then
			if self.props.isHumanoidModel then
				self:setupViewport()
			else
				self:setupViewportForAsset()
			end
		end
	end)
end

function ObjectViewport:didUpdate(p)
	if p.isLoading and not self.props.isLoading then
		task.spawn(function()
			if self.props.isHumanoidModel then
				self:setupViewport()
			else
				self:setupViewportForAsset()
			end
		end)
	end
end

function ObjectViewport:render()
	return withStyle(function(p)
		local theme = p.Theme
		if not self.props.isLoading then
			return Roact.createElement("Frame", {
				BackgroundColor3 = Color3.fromRGB(0, 0, 0),
				BackgroundTransparency = 0,

				Size = UDim2.new(1, Constants.PromptSidePadding * 2, 0, 240),
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
				LayoutOrder = self.props.LayoutOrder,
			}, {
				ViewportFrame = Roact.createElement("ViewportFrame", {
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 1),
					Position = UDim2.fromScale(0.5, 0.5),
					AnchorPoint = Vector2.new(0.5, 0.5),
					LightColor = Constants.ViewportLightColor,
					Ambient = Constants.ViewportLightAmbient,
					LightDirection = Constants.ViewportLightDirection,
					CurrentCamera = self.camera,
				}, {
					WorldModel = Roact.createElement("WorldModel", {
						[Roact.Ref] = self.worldModelRef,
					}),
				}),
				ExpandPreviewButton = self.props.openPreviewView and Roact.createElement(IconButton, {
					position = UDim2.new(1, -Constants.PromptSidePadding, 1, 0),
					anchorPoint = Vector2.new(1, 1),
					icon = iconsactionspreviewExpand,
					iconSize = IconSize.Medium,
					onActivated = self.props.openPreviewView,
				}),
				Gradient = Roact.createElement("UIGradient", {
					Rotation = 90,
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, theme.BackgroundMuted.Color),
						ColorSequenceKeypoint.new(1, theme.BackgroundMuted.Color),
					}),
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 1),
						NumberSequenceKeypoint.new(0.7, 0.75),
						NumberSequenceKeypoint.new(1, 1),
					}),
				}),
				DropShadow = Roact.createElement(ImageSetLabel, {
					Position = udim_2,
					AnchorPoint = Vector2.new(0.5, 1),
					Image = component_assetsdropshadow_25,
					BackgroundTransparency = 1,
					ImageTransparency = 0.5,
					Size = udim,
					ZIndex = 0,
				}),
			})
		end
		if FFlagIECPublishValidationLoadingUI then
			return (Roact.createElement("CanvasGroup", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 240),
				LayoutOrder = self.props.LayoutOrder,
			}, {
				Content = Roact.createElement(
					View,
					{ tag = "col align-x-center align-y-center gap-medium size-full" },
					{
						ProgressCircle = Roact.createElement(Progress, {
							shape = ProgressShape.Circle,
							size = ProgressSize.Large,
						}),
						Status = Roact.createElement(
							View,
							{
								tag = "row align-x-center align-y-center size-0-800 auto-x radius-circle clip bg-action-utility",
								testId = "reviewing-creation-status",
							},
							{
								Text = Roact.createElement(Text, {
									Text = getReviewingCreationText(), -- inferred equivalent call
									tag = "shrink size-0-full auto-x padding-x-medium text-label-medium text-truncate-end content-action-utility",
								}),
							}
						),
					}
				),
			}))
		end
		return (Roact.createElement(Skeleton, {
			Size = UDim2.new(1, Constants.PromptSidePadding * 2, 0, 240),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			LayoutOrder = self.props.LayoutOrder,
		}))
	end)
end

function ObjectViewport:willUnmount()
	self.isMounted = false
end

return ObjectViewport