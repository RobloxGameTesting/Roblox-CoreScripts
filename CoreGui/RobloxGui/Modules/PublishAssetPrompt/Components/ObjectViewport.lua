local CorePackages = game:GetService("CorePackages")

local Roact = require(CorePackages.Packages.Roact)
local t = require(CorePackages.Packages.t)
local ExternalEventConnection = require(CorePackages.Workspace.Packages.RoactUtils).ExternalEventConnection
local RunService = game:GetService("RunService")

local ObjectViewport = Roact.PureComponent:extend("ObjectViewport")

ObjectViewport.validateProps = t.strictInterface({ model = t.instanceOf("Model") })

local function getCameraDistance(degrees, vector)
	local x, y, z = vector.X, vector.Y, vector.Z

	local max = math.max(x, y, z)

	local v = 1 / math.tan(math.rad(degrees) / 2)
	return max / 2 * v + z / 2
end

local function rotateVectorAround(initialLookVector, value: number, vector3): Vector3 -- 1 equivalent call inferred from this helper
	return CFrame.fromAxisAngle(vector3, value):VectorToWorldSpace(initialLookVector)
end

function ObjectViewport:init()
	self.cameraRef = Roact.createRef()
	self.worldModelRef = Roact.createRef()

	self.cameraCFrameBinding, self.updateCameraCFrameBinding = Roact.createBinding(CFrame.new())
	self.cameraRotationBinding, self.updateCameraRotationBinding = Roact.createBinding(0)
	self.cameraFocusBinding, self.updateCameraFocusBinding = Roact.createBinding(CFrame.new())

	self:OnModelChanged()
end

function ObjectViewport:OnModelChanged()
	if self.props.model ~= nil then
		self.modelCFrame = self.props.model:GetModelCFrame()
		self.initialLookVector = self.modelCFrame.lookVector
		self.modelExtentsSize = self.props.model:GetExtentsSize()
		local modelExtentsSize = self.modelExtentsSize
		local x, y, z = modelExtentsSize.X, modelExtentsSize.Y, modelExtentsSize.Z

		local max = math.max(x, y, z)

		local cameraDistance = max / 2 * 1.4281480067421146 + z / 2

		self.cameraDistance = cameraDistance
	end
end

function ObjectViewport:render()
	return Roact.createElement("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0, 0),
		AnchorPoint = Vector2.new(0, 0),
		Size = UDim2.fromScale(1, 1),
	}, {
		AspectRatioConstraint = Roact.createElement("UIAspectRatioConstraint", {
			AspectRatio = 1,
			AspectType = Enum.AspectType.FitWithinMaxSize,
			DominantAxis = Enum.DominantAxis.Width,
		}),

		ViewportFrame = Roact.createElement("ViewportFrame", {
			BackgroundTransparency = 0,
			BackgroundColor3 = Color3.new(0, 0, 0),
			Size = UDim2.fromScale(1, 1),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			LightColor = Color3.fromRGB(240, 240, 240),
			LightDirection = Vector3.one,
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

			RenderSteppedConnection = Roact.createElement(ExternalEventConnection, {
				event = RunService.RenderStepped,
				callback = function()
					self.updateCameraRotationBinding(self.cameraRotationBinding:getValue() + 0.01)

					local rotatedVectorAround = rotateVectorAround( -- inferred equivalent call
						self.initialLookVector,
						self.cameraRotationBinding:getValue(),
						Vector3.yAxis
					)

					local cframe = CFrame.new(
						self.modelCFrame.p + rotatedVectorAround * self.cameraDistance,
						self.modelCFrame.p
					)
					self.updateCameraCFrameBinding(cframe)
				end,
			}),
		}),
	})
end

function ObjectViewport:didMount()
	if self.worldModelRef:getValue() and self.props.model ~= nil then
		self.props.model.Parent = self.worldModelRef:getValue()
	end
end

function ObjectViewport:willUnmount()
	if self.props.model then
		self.props.model.Parent = nil
	end
end

function ObjectViewport:didUpdate(p)
	if self.props.model ~= p.model then
		if p.model ~= nil then
			p.model.Parent = nil
		end

		if self.props.model ~= nil then
			self.props.model.Parent = self.worldModelRef:getValue()
		end
		self:OnModelChanged()
	end
end

return ObjectViewport