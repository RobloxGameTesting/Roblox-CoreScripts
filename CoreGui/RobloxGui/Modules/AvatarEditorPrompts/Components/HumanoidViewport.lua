local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")

local Roact = require(CorePackages.Packages.Roact)
local t = require(CorePackages.Packages.t)
local UIBlox = require(CorePackages.Packages.UIBlox)
local Foundation = require(CorePackages.Packages.Foundation)
local Skeleton = Foundation.Skeleton

local Promise = require(CorePackages.Packages.Promise)
local EmptyState = UIBlox.App.Indicator.EmptyState

local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)

local cframe = CFrame.fromEulerAnglesXYZ(math.rad(20), math.rad(15), math.rad(40))

local defineFastInt = game:DefineFastInt("AXClusterCompositionTimeoutMs", 3000)

local HumanoidViewport = Roact.PureComponent:extend("HumanoidViewport")

HumanoidViewport.validateProps = t.strictInterface({
	humanoidDescription = t.optional(t.instanceOf("HumanoidDescription")),
	loadingFailed = t.boolean,
	retryLoadDescription = t.callback,
	rigType = t.optional(t.enum(Enum.HumanoidRigType)),
})

function HumanoidViewport:init()
	self:setState({
		loading = true,
		loadingFailed = false,
	})

	self.cameraRef = Roact.createRef()
	self.worldModelRef = Roact.createRef()

	self.cameraCFrameBinding, self.updateCameraCFrameBinding = Roact.createBinding(CFrame.new())
	self.cameraFocusBinding, self.updateCameraFocusBinding = Roact.createBinding(CFrame.new())

	self.humanoidModel = nil

	self.mounted = false

	function self.onRetryLoading()
		self:setState({
			loading = true,
			loadingFailed = false,
		})

		if self.props.humanoidDescription then
			self:loadHumanoidModel()
		else
			self.props.retryLoadDescription()
		end
	end
end

local function rotateLookVector(lookVector) -- 1 equivalent call inferred from this helper
	local unit
	if math.abs(lookVector.Y) > 0.95 then
		unit = Vector3.new(0, 0, -1)
	else
		unit = Vector3.new(lookVector.X, 0, lookVector.Z).unit
	end

	local cframe2 = CFrame.new(Vector3.zero, unit)
	cframe2 *= cframe
	return cframe2.lookVector
end

local function getCameraOffset(degrees, vector)
	local x, y, z = vector.X, vector.Y, vector.Z

	local max = math.max(x, y)

	local v = 1 / math.tan(math.rad(degrees) / 2)
	return max / 2 * v + z / 2
end

local function zoomExtents(humanoidModel, rotatedLookVector, cframe) -- 1 equivalent call inferred from this helper
	local modelCFrame = humanoidModel:GetModelCFrame()
	local p = modelCFrame.p
	local extentsSize = humanoidModel:GetExtentsSize()
	local x, y, z = extentsSize.X, extentsSize.Y, extentsSize.Z

	local max = math.max(x, y)

	local v = max / 2 * 1.4281480067421146 + z / 2

	v *= 1
	local difference = cframe - cframe.p
	return difference + p + rotatedLookVector * v
end

function HumanoidViewport:positionCamera()
	local humanoidModel = self.humanoidModel
	local modelCFrame = humanoidModel:GetModelCFrame()
	local lookVector = modelCFrame.lookVector
	local humanoidRootPart = humanoidModel:FindFirstChild("HumanoidRootPart")
	if humanoidRootPart then
		lookVector = humanoidRootPart.CFrame.lookVector
	end
	local rotatedLookVector = rotateLookVector(lookVector) -- inferred equivalent call

	local cframe = CFrame.new(modelCFrame.p + rotatedLookVector * 5, modelCFrame.p)
	local zoomExtents2 = zoomExtents(humanoidModel, rotatedLookVector, cframe) -- inferred equivalent call

	self.updateCameraCFrameBinding(zoomExtents2)
	self.updateCameraFocusBinding(modelCFrame)
end

function HumanoidViewport:loadIdleAnimation(humanoidModelFromDescriptionAsync)
	local humanoid = humanoidModelFromDescriptionAsync:FindFirstChildOfClass("Humanoid")
	local humanoidDescription = humanoid.HumanoidDescription

	if humanoidDescription.IdleAnimation == 0 then
		return
	end

	local animate = humanoidModelFromDescriptionAsync:FindFirstChild("Animate")
	if not animate then
		return
	end

	local idle = animate:FindFirstChild("idle")
	if not idle then
		return
	end

	local animation = idle:FindFirstChildOfClass("Animation")
	if not animation then
		return
	end

	local track = humanoid:LoadAnimation(animation)
	track.Looped = true
	track:Play()
end

function HumanoidViewport:loadHumanoidModel()
	local humanoidDescription = self.props.humanoidDescription
	local rigType = self.props.rigType

	coroutine.wrap(function()
		local humanoidModelFromDescriptionAsync
		pcall(function()
			humanoidModelFromDescriptionAsync = Players:CreateHumanoidModelFromDescriptionAsync(
				humanoidDescription,
				rigType
			)
		end)

		if not self.mounted then
			return
		end

		if self.props.humanoidDescription ~= humanoidDescription then
			return
		end

		if self.props.rigType ~= rigType then
			return
		end

		if humanoidModelFromDescriptionAsync == nil then
			self:setState({ loadingFailed = true })
			return
		end

		self.humanoidModel = humanoidModelFromDescriptionAsync
		if self.worldModelRef:getValue() then
			self.humanoidModel.Parent = self.worldModelRef:getValue()
		end

		local accessories = humanoidDescription:GetAccessories(false)
		if #accessories > 0 then
			Promise.race({
				Promise.fromEvent(humanoidModelFromDescriptionAsync.Humanoid.ClusterCompositionFinished),
				Promise.delay(defineFastInt * 0.001),
			}):await()
		end

		if not self.mounted then
			return
		end

		self:positionCamera()
		self:loadIdleAnimation(humanoidModelFromDescriptionAsync)

		self:setState({ loading = false, loadingFailed = false })
	end)()
end

function HumanoidViewport:render()
	local loadingFailed = self.props.loadingFailed or self.state.loadingFailed
	local loading = not loadingFailed and self.state.loading
	local visible = not (loadingFailed or self.state.loading)

	return Roact.createElement("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
	}, {
		AspectRatioConstraint = Roact.createElement("UIAspectRatioConstraint", {
			AspectRatio = 1,
			AspectType = Enum.AspectType.FitWithinMaxSize,
			DominantAxis = Enum.DominantAxis.Width,
		}),

		ShimmerFrame = loading and Roact.createElement(Skeleton, {
			Size = UDim2.fromScale(1, 1),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
		}),

		LoadingFailed = loadingFailed and Roact.createElement(EmptyState, {
			text = RobloxTranslator:FormatByKey("CoreScripts.AvatarEditorPrompts.ItemsListLoadingFailed"),
			size = UDim2.fromScale(1, 1),
			onActivated = self.onRetryLoading,
		}),

		ViewportFrame = Roact.createElement("ViewportFrame", {
			Visible = visible,
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			LightColor = Color3.fromRGB(240, 240, 240),
			Ambient = Color3.fromRGB(240, 240, 240),
			CurrentCamera = self.cameraRef,
		}, {
			Camera = Roact.createElement("Camera", {
				CameraType = Enum.CameraType.Scriptable,
				FieldOfView = 70,

				CFrame = self.cameraCFrameBinding,
				Focus = self.cameraFocusBinding,

				[Roact.Ref] = self.cameraRef,
			}),

			WorldModel = Roact.createElement("WorldModel", { [Roact.Ref] = self.worldModelRef }),
		}),
	})
end

function HumanoidViewport:didMount()
	self.mounted = true

	if self.props.humanoidDescription then
		self:loadHumanoidModel()
	end
end

function HumanoidViewport:didUpdate(p)
	if self.worldModelRef:getValue() and self.humanoidModel then
		self.humanoidModel.Parent = self.worldModelRef:getValue()
	end

	local flag = self.props.humanoidDescription ~= p.humanoidDescription
	local flag2 = self.props.rigType ~= p.rigType

	local v = self.props.rigType ~= nil and self.props.humanoidDescription ~= nil and (flag or flag2)
	if v then
		self:setState({ loading = true })

		if self.props.humanoidDescription ~= nil then
			self:loadHumanoidModel()
		end
	end
end

function HumanoidViewport:willUnmount()
	self.mounted = false
end

return HumanoidViewport