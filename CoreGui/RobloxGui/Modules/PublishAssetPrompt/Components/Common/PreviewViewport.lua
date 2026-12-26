local AnimationClipProvider = game:GetService("AnimationClipProvider")
local CorePackages = game:GetService("CorePackages")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ContextActionService = game:GetService("ContextActionService")
local RunService = game:GetService("RunService")

local Roact = require(CorePackages.Packages.Roact)
local t = require(CorePackages.Packages.t)
local UIBlox = require(CorePackages.Packages.UIBlox)
local Foundation = require(CorePackages.Packages.Foundation)
local Skeleton = Foundation.Skeleton

local EmptyState = UIBlox.App.Indicator.EmptyState
local Button = UIBlox.App.Button.Button
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local ShortcutBar = UIBlox.App.Navigation.ShortcutBar
local InputType = UIBlox.Core.Enums.InputType
local getInputGroup = require(CorePackages.Workspace.Packages.InputType).getInputGroup
local ExternalEventConnection = require(CorePackages.Workspace.Packages.RoactUtils).ExternalEventConnection
local InputTypeConstants = require(CorePackages.Workspace.Packages.InputType).InputTypeConstants
local gamepadUtils = require(CorePackages.Workspace.Packages.InputUi).Gamepad.GamepadUtils

local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)
local InteractionFrame = require(script.Parent.InteractionFrame)
local Constants = require(script.Parent.Parent.Parent.Constants)
local MakeupPreviewUtils = require(script.Parent.Parent.Parent.MakeupPreviewUtils)

local Images = UIBlox.App.ImageSet.Images
local iconsactionspreviewShrink = Images["icons/actions/previewShrink"]
local iconsactionsreset = Images["icons/actions/reset"]

local _ = {
	LOADING = "loading",
	SUCCESSFULLY_LOADED = "successfullyLoaded",
	FAILED_TO_LOAD = "failedToLoad",
}

local PreviewViewport = Roact.PureComponent:extend("PreviewViewport")

PreviewViewport.validateProps = t.strictInterface({
	asset = t.union(t.instanceOf("Model"), t.instanceIsA("AnimationClip")),
	closePreviewView = t.callback,
	isMakeupPreview = t.optional(t.boolean),
})

local function isGamepadInput(input): boolean -- 2 equivalent calls inferred from this helper
	local inputGroup = getInputGroup(input)
	return inputGroup == InputTypeConstants.Gamepad
end

function PreviewViewport:init()
	self:setState({
		loadingState = "loading",
		isGamepad = isGamepadInput(UserInputService:GetLastInputType()), -- inferred equivalent call
		cameraMoved = false,
	})

	self.ref = Roact.createRef()
	self.zoomFactor = 0.8
	self.cameraDegreesAngle = Vector2.new(0, 0)
	self.cameraPanInPixels = Vector2.new(0, 0)

	self.cameraRef = Roact.createRef()
	self.worldModelRef = Roact.createRef()

	self.cameraCFrameBinding, self.updateCameraCFrameBinding = Roact.createBinding(CFrame.new())
	self.cameraFocusBinding, self.updateCameraFocusBinding = Roact.createBinding(CFrame.new())

	function self.panByPixels(amount)
		self.cameraPanInPixels += amount
		self:clampOffsets()
		self:updateCameraPosition()
		if not self.state.cameraMoved then
			self:setState({ cameraMoved = true })
		end
	end

	function self.rotateByPixels(vector)
		self.cameraDegreesAngle = Vector2.new(
			self.cameraDegreesAngle.X - vector.Y,
			self.cameraDegreesAngle.Y - vector.X
		)

		self:clampOffsets()
		self:updateCameraPosition()
		if not self.state.cameraMoved then
			self:setState({ cameraMoved = true })
		end
	end

	function self.storeInput(_, inputState, inputObject)
		self.inputState = inputState
		self.inputObject = inputObject

		return Enum.ContextActionResult.Sink
	end

	function self.rotateByRadians(x)
		local humanoidRootPart = self.model:FindFirstChild("HumanoidRootPart")

		if not humanoidRootPart then
			return
		end

		local v = -x * 180 / math.pi
		self.cameraDegreesAngle = Vector2.new(self.cameraDegreesAngle.X % 360, (self.cameraDegreesAngle.Y + v) % 360)

		self:updateCameraPosition()
		if not self.state.cameraMoved then
			self:setState({ cameraMoved = true })
		end
	end

	function self.setAngularVelocityByPixels(_) end

	function self.zoomToPoint(p: number, vector2: Vector2?)
		local v = 0.9 ^ p
		local zoomFactor = self.zoomFactor * v

		if zoomFactor ~= math.clamp(zoomFactor, 0.3, 10) then
			return
		end
		self.zoomFactor = zoomFactor

		if vector2 then
			local v2 = vector2 - (self.absolutePosition + self.absoluteSize / 2)
			v2 = v2 * Vector2.new(1, -1) * -1

			self.cameraPanInPixels = v2 - (v2 - self.cameraPanInPixels) * v
		end

		self:clampOffsets()
		self:updateCameraPosition()
		if not self.state.cameraMoved then
			self:setState({ cameraMoved = true })
		end
	end

	function self.onRetryLoading()
		self:processAsset()
	end

	function self.onResetButtonPressed()
		self:resetCameraPosition()
	end
end

function PreviewViewport:setLoadingState(loadingState)
	self:setState({ loadingState = loadingState })
end

function PreviewViewport:clampOffsets()
	self.zoomFactor = math.clamp(self.zoomFactor, 0.3, 10)

	local min = -80
	if self.props.asset and self.props.asset:IsA("AnimationClip") then
		min = self:angleToMakeBasePlateParallel()
	end
	self.cameraDegreesAngle = Vector2.new(
		math.clamp(self.cameraDegreesAngle.X, min, 80),
		self.cameraDegreesAngle.Y
	)

	local max = math.max(
		self.zoomFactor * self.modelExtentsSize.X / 2 / self:pointsToPixelsFactor(),
		self.absoluteSize.X / 2
	)

	local max2 = math.max(
		self.zoomFactor * self.modelExtentsSize.Y / 2 / self:pointsToPixelsFactor(),
		self.absoluteSize.Y / 2
	)
	self.cameraPanInPixels = Vector2.new(
		math.clamp(self.cameraPanInPixels.X, -max, max),
		math.clamp(self.cameraPanInPixels.Y, -max2, max2)
	)
end

function PreviewViewport:angleToMakeBasePlateParallel(): number
	local ratio = self.cameraDistance / self.zoomFactor

	local ratio2 = self:pointsToPixelsFactor() / self.zoomFactor
	local product = ratio2 * self.cameraPanInPixels.Y

	local value = (self.modelExtentsSize.Y / 2 + product) / ratio

	value = math.clamp(value, -0.99, 0.99)

	local radians = math.asin(value)
	local v = math.deg(radians)
	return -v
end

function PreviewViewport:processAsset()
	local asset = self.props.asset
	if not asset then
		return
	end

	if asset:IsA("AnimationClip") then
		self:setLoadingState("loading")
		task.spawn(function()
			local success, result = pcall(function()
				local humanoidDescription = Players:GetHumanoidDescriptionFromOutfitIdAsync(1342485078)
				return humanoidDescription
			end)

			local humanoidModelFromDescriptionAsync
			if success then
				humanoidModelFromDescriptionAsync = Players:CreateHumanoidModelFromDescriptionAsync(
					result,
					Enum.HumanoidRigType.R15
				)
			end

			if not self.isMounted or asset ~= self.props.asset then
				return
			end
			if not humanoidModelFromDescriptionAsync then
				self:setLoadingState("failedToLoad")
				return
			end

			self.model = humanoidModelFromDescriptionAsync
			self:addModelToViewportIfNeeded()

			local animationId = AnimationClipProvider:RegisterActiveAnimationClip(asset)
			self.animation = Instance.new("Animation")
			self.animation.AnimationId = animationId

			local humanoid = self.model:FindFirstChildWhichIsA("Humanoid")
			if humanoid then
				local track = humanoid:LoadAnimation(self.animation)
				track:Play()
			end

			self:setLoadingState("successfullyLoaded")
		end)
	elseif asset:IsA("Model") or asset:IsA("Accessory") then
		if asset:IsA("Accessory") then
			local model = Instance.new("Model")
			local assetClone = asset:Clone()
			assetClone.Parent = model
			self.model = model
		else
			self.model = asset:Clone()
		end
		self.model.Parent = nil
		self:addModelToViewportIfNeeded()

		self:setLoadingState("successfullyLoaded")
	end
end

function PreviewViewport:addModelToViewportIfNeeded()
	if self.model ~= nil and self.model.Parent ~= nil then
		return
	end

	if self.worldModelRef:getValue() and self.model ~= nil then
		self.model.Parent = self.worldModelRef:getValue()
		self:resetCameraPosition()

		if self.props.asset and self.props.asset:IsA("AnimationClip") then
			self.baseplate = Instance.new("Part")
			self.baseplate.Size = Vector3.new(8, 0.5, 8)
			self.baseplate.Transparency = 0.6
			self.baseplate.Parent = self.worldModelRef:getValue()
			local position = self.modelCFrame.Position + Vector3.new(0, -self.modelExtentsSize.Y / 2, 0)
			self.baseplate.Position = position + Vector3.new(0, -0.25, 0)
		end
	end
end

local function getCameraDistance(degrees, modelExtentsSize) -- 1 equivalent call inferred from this helper
	local x, y, z = modelExtentsSize.X, modelExtentsSize.Y, modelExtentsSize.Z

	local max = math.max(x, y)

	local v = 1 / math.tan(math.rad(degrees) / 2)
	return max / 2 * v + z / 2
end

local function rotateVectorAround(p: Vector3, p2: number, vector3): Vector3 -- 2 equivalent calls inferred from this helper
	return CFrame.fromAxisAngle(vector3, p2):VectorToWorldSpace(p)
end

function PreviewViewport:resetCameraPosition()
	if not self.model then
		return
	end

	local headPreviewCameraData
	local modelExtentsSize
	if self.props.isMakeupPreview then
		headPreviewCameraData, modelExtentsSize = MakeupPreviewUtils.getHeadPreviewCameraData(self.model)
	end
	self.modelCFrame = headPreviewCameraData or self.model:GetModelCFrame()
	self.initialLookVector = self.modelCFrame.lookVector

	local humanoidRootPart = self.model:FindFirstChild("HumanoidRootPart")
	if humanoidRootPart then
		self.initialLookVector = humanoidRootPart.CFrame.lookVector
	end

	self.modelExtentsSize = modelExtentsSize or self.model:GetExtentsSize()
	self.cameraDistance = getCameraDistance(30, self.modelExtentsSize) -- inferred equivalent call

	if self.props.asset and self.props.asset:IsA("AnimationClip") then
		self.cameraDegreesAngle = Vector2.new(0, 0)
		self.zoomFactor = 0.75
	else
		self.cameraDegreesAngle = Vector2.new(5, 20)
		self.zoomFactor = 0.8
	end

	self.cameraPanInPixels = Vector2.new(0, 0)

	self:updateCameraPosition()

	if self.state.cameraMoved then
		self:setState({ cameraMoved = false })
	end
end

function PreviewViewport:pointsToPixelsFactor()
	if
		self.absoluteSize == nil
		or self.modelExtentsSize == nil
		or self.absoluteSize.Y == 0
		or self.modelExtentsSize.Y == 0
		or self.modelExtentsSize.X == 0
	then
		return 1
	end

	return math.max(self.modelExtentsSize.X, self.modelExtentsSize.Y) / self.absoluteSize.Y
end

function PreviewViewport:updateCameraPosition()
	if self.absoluteSize == nil or self.cameraDistance == nil then
		return
	end

	local ratio = self.cameraDistance / self.zoomFactor

	local initialLookVector = self.initialLookVector
	local x = math.rad(self.cameraDegreesAngle.X)
	local y = math.rad(self.cameraDegreesAngle.Y)
	local rotatedVectorAround = rotateVectorAround(initialLookVector, x, Vector3.xAxis) -- inferred equivalent call
	local rotatedVectorAround2 = rotateVectorAround(rotatedVectorAround, y, Vector3.yAxis) -- inferred equivalent call
	local cframe = CFrame.new(self.modelCFrame.p + rotatedVectorAround2 * ratio, self.modelCFrame.p)

	local ratio2 = self:pointsToPixelsFactor() / self.zoomFactor

	local sum = cframe + cframe.UpVector * ratio2 * self.cameraPanInPixels.Y
	cframe = sum + cframe.RightVector * ratio2 * self.cameraPanInPixels.X

	self.updateCameraCFrameBinding(cframe)
	self.updateCameraFocusBinding(self.modelCFrame)
end

local v = {
	resetViewButtonText = RobloxTranslator:FormatByKey("CoreScripts.AssetPreviewView.Action.ResetView"),
	loadingFailedText = RobloxTranslator:FormatByKey("CoreScripts.AssetPreviewView.Label.LoadingFailed"),
}

function PreviewViewport:render()
	local loadingState = self.state.loadingState
	local items = {
		{
			icon = {
				[InputType.MouseAndKeyboard] = Images["icons/controls/mouse/scroll"],
				[InputType.Gamepad] = Images["icons/controls/keys/xboxRSVertical"],
			},
			text = RobloxTranslator:FormatByKey("CoreScripts.PublishAvatarPrompt.Zoom"),
		},
		{
			icon = {
				[InputType.MouseAndKeyboard] = Images["icons/controls/mouse/clickLeft"],
				[InputType.Gamepad] = Images["icons/controls/keys/xboxRSHorizontal"],
			},
			text = RobloxTranslator:FormatByKey("CoreScripts.PublishAvatarPrompt.Rotate"),
		},
		{
			icon = { [InputType.MouseAndKeyboard] = Images["icons/controls/mouse/clickRight"] },
			text = RobloxTranslator:FormatByKey("CoreScripts.PublishAvatarPrompt.Pan"),
		},
		{
			icon = { [InputType.Gamepad] = Images["icons/controls/keys/xboxY"] },
			text = RobloxTranslator:FormatByKey("CoreScripts.PublishAvatarPrompt.ResetView"),
		},
		{
			icon = { [InputType.Gamepad] = Images["icons/controls/keys/xboxB"] },
			text = RobloxTranslator:FormatByKey("CoreScripts.PublishAvatarPrompt.Close"),
		},
	}

	local v2 = self.state.cameraMoved and not self.state.isGamepad

	return Roact.createElement("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		[Roact.Ref] = self.ref,
		[Roact.Change.AbsoluteSize] = function(guiObject)
			self.absoluteSize = guiObject.AbsoluteSize
			self:updateCameraPosition()
		end,
		[Roact.Change.AbsolutePosition] = function(p)
			local guiInset = GuiService:GetGuiInset()
			self.absolutePosition = p.absolutePosition + guiInset
		end,
	}, {
		LastInputTypeConnection = Roact.createElement(ExternalEventConnection, {
			event = UserInputService.LastInputTypeChanged,
			callback = function(p)
				self:setState({ isGamepad = isGamepadInput(p) }) -- inferred equivalent call
			end,
		}) or nil,

		ButtonFrame = Roact.createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			Position = UDim2.fromScale(0, 0),
			BackgroundTransparency = 1,
		}, {
			UIPadding = Roact.createElement("UIPadding", {
				PaddingBottom = UDim.new(0, 24),
				PaddingLeft = UDim.new(0, 24),
				PaddingRight = UDim.new(0, 24),
			}),
			ResetViewButton = if v2
				then Roact.createElement(Button, {
					buttonType = ButtonType.Secondary,
					size = UDim2.fromOffset(36, 36),

					position = UDim2.fromScale(0, 1),
					anchorPoint = Vector2.new(0, 1),
					icon = iconsactionsreset,
					onActivated = self.onResetButtonPressed,
				})
				else nil,

			ShrinkPreviewButton = Roact.createElement(Button, {
				buttonType = ButtonType.PrimarySystem,
				size = UDim2.fromOffset(36, 36),
				icon = iconsactionspreviewShrink,
				position = UDim2.fromScale(1, 1),
				anchorPoint = Vector2.new(1, 1),
				onActivated = self.props.closePreviewView,
			}),
		}),

		TooltipHint = if self.props.asset:IsA("Model")
			then Roact.createElement(ShortcutBar, {
				position = UDim2.fromScale(0.5, 0.9),
				anchorPoint = Vector2.new(0.5, 1),
				transitionDelaySeconds = 2,
				items = items,
			})
			else nil,

		ShimmerFrame = loadingState == "loading" and Roact.createElement(Skeleton, {
			Size = UDim2.fromScale(1, 1),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
		}),

		LoadingFailed = loadingState == "failedToLoad" and Roact.createElement(EmptyState, {
			text = v.loadingFailedText,
			size = UDim2.fromScale(1, 1),
			onActivated = self.onRetryLoading,
		}),

		InteractionFrame = Roact.createElement(InteractionFrame, {
			ZIndex = -1,
			Size = UDim2.fromScale(1, 1),
			Visible = loadingState == "successfullyLoaded",
			panByPixels = self.panByPixels,
			rotateByPixels = self.rotateByPixels,
			setAngularVelocityByPixels = self.setAngularVelocityByPixels,
			zoomToPoint = self.zoomToPoint,
		}, {
			ViewportFrame = Roact.createElement("ViewportFrame", {
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
				LightColor = Constants.ViewportLightColor,
				Ambient = Constants.ViewportLightAmbient,
				LightDirection = Constants.ViewportLightDirection,
				CurrentCamera = self.cameraRef,
			}, {
				Camera = Roact.createElement("Camera", {
					CameraType = Enum.CameraType.Scriptable,
					FieldOfView = 30,

					HeadLocked = true,
					VRTiltAndRollEnabled = true,

					CFrame = self.cameraCFrameBinding,
					Focus = self.cameraFocusBinding,

					[Roact.Ref] = self.cameraRef,
				}),

				WorldModel = Roact.createElement("WorldModel", { [Roact.Ref] = self.worldModelRef }),
			}),
		}),
	})
end

function PreviewViewport:setUpGamepad()
	ContextActionService:UnbindCoreAction("PreviewViewportClose")
	ContextActionService:UnbindCoreAction("PreviewViewportReset")
	ContextActionService:UnbindCoreAction("PreviewViewportRotateAndZoom")

	ContextActionService:BindCoreAction(
		"PreviewViewportClose",
		self.props.closePreviewView,
		false,
		Enum.KeyCode.ButtonB
	)
	local function fn()
		self:resetCameraPosition()
	end
	ContextActionService:BindCoreAction("PreviewViewportReset", fn, false, Enum.KeyCode.ButtonY)
	ContextActionService:BindCoreAction(
		"PreviewViewportRotateAndZoom",
		self.storeInput,
		false,
		Enum.KeyCode.Thumbstick2
	)
	self.gamePadConnection = RunService.RenderStepped:Connect(function(dt)
		if self.inputState == Enum.UserInputState.Change and self.inputObject then
			gamepadUtils.rotateAndZoom(
				self.inputObject,
				dt,
				self.setAngularVelocityByPixels,
				self.rotateByRadians,
				self.zoomToPoint
			)
		end
	end)
end

function PreviewViewport:didMount()
	local guiInset = GuiService:GetGuiInset()
	self.isMounted = true
	self.absolutePosition = self.ref.current.AbsolutePosition + guiInset
	self:processAsset()
	self:setUpGamepad()
end

function PreviewViewport:cleanupGamepad()
	ContextActionService:UnbindCoreAction("PreviewViewportClose")
	ContextActionService:UnbindCoreAction("PreviewViewportReset")
	ContextActionService:UnbindCoreAction("PreviewViewportRotateAndZoom")
	if self.gamePadConnection then
		self.gamePadConnection:Disconnect()
	end
end

function PreviewViewport:willUnmount()
	self.isMounted = false
	self:cleanupGamepad()
end

function PreviewViewport:didUpdate(p)
	if self.props.asset ~= p.asset then
		if self.model ~= nil then
			self.model.Parent = nil
			self.model = nil
		end

		if self.baseplate ~= nil then
			self.baseplate.Parent = nil
			self.baseplate:Destroy()
		end

		self:processAsset()
	end
end

return PreviewViewport