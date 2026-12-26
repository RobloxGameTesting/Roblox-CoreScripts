local CorePackages = game:GetService("CorePackages")
local ContextActionService = game:GetService("ContextActionService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Package = script.Parent.Parent
local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local Cryo = require(CorePackages.Packages.Cryo)
local Colors = require(Package.Colors)
local CharacterModelPool = require(Package.CharacterModelPool)
local InspectAndBuyContext = require(Package.Components.InspectAndBuyContext)
local FFlagEnableNewAvatarViewportProps = require(Package.Flags.FFlagEnableNewAvatarViewportProps)

local isInExperienceUIVREnabled = require(CorePackages.Workspace.Packages.SharedExperimentDefinition).isInExperienceUIVREnabled

local FFlagEnableInExperienceUIPCVRFix = require(CorePackages.Workspace.Packages.SharedFlags).FFlagEnableInExperienceUIPCVRFix

local FFlagEnableInspectAndBuyV2RootFlag = require(CorePackages.Workspace.Packages.SharedFlags).FFlagEnableInspectAndBuyV2RootFlag
local isSpatial = require(CorePackages.Workspace.Packages.AppCommonLib).isSpatial

local AvatarViewport = Roact.PureComponent:extend("AvatarViewport")

function AvatarViewport:init()
	self.viewportFrameRef = Roact.createRef()
	self.worldModelRef = Roact.createRef()
	self.connections = {}
	self.xRotation = 0
	self.yRotation = 0
	self.rotationDeltaX = 0
	self.rotationDeltaY = 0
	self.mouseOrTouchDown = false
	self.delta = 0
	self.keys = {}
	self.lastPosition = Vector3.zero
	self.viewportCamera = Instance.new("Camera")
	self.viewportCamera.CameraType = Enum.CameraType.Scriptable
	self.model = self.props.model
	self.lastInputTime = 2
	self.initialHrpPosition = self.props.model ~= nil and self.props.model.HumanoidRootPart.Position or nil
end

function AvatarViewport:didMount()
	if self.props.humanoidDescription and self.model then
		self.viewportCamera.Parent = self.viewportFrameRef.current
		self.viewportFrameRef.current.CurrentCamera = self.viewportCamera
		self:setRotation()

		local rigType = self.model.Humanoid.RigType
		self.characterModelPool = CharacterModelPool.new(self.worldModelRef, self.initialHrpPosition, rigType)
	end

	self.isMounted = true
	self:handleSpin()
	self:setUpGamepad()
end

function AvatarViewport:didUpdate(p, _)
	if self.props.visible and self.props.humanoidDescription ~= p.humanoidDescription and self.model then
		if FFlagEnableNewAvatarViewportProps and self.props.resetCameraAndAutoRotationOnModelChange then
			self.xRotation = 0
			self.yRotation = 0
			if not self.props.disableAutoRotation then
				self.lastInputTime = tick()
			end
		end

		coroutine.wrap(function()
			self.characterModelPool:maybeUpdateCharacter(self.props.humanoidDescription)
		end)()
	end

	self.gamepadRotating = false
	self.viewportCamera.Parent = self.viewportFrameRef.current
	self.viewportFrameRef.current.CurrentCamera = self.viewportCamera

	if self.props.gamepadEnabled ~= p.gamepadEnabled then
		if self.props.gamepadEnabled then
			self:setUpGamepad()
		else
			self:unbindActions()
		end
	end
end

function AvatarViewport:setRotation()
	local model = self.model

	if model then
		local humanoidRootPart = model.HumanoidRootPart

		local initialHrpPosition = self.initialHrpPosition or humanoidRootPart.Position

		local offset

		if FFlagEnableNewAvatarViewportProps and self.props.offsetOptions then
			offset = self.props.offsetOptions.defaultCameraOffset
			if self.model:FindFirstChildOfClass("Tool") then
				offset = self.props.offsetOptions.toolOffset
			end
		else
			local view = self.props.view

			local view2 = self.props.views[view]
			offset = view2.DefaultCameraOffset
			if self.model:FindFirstChildOfClass("Tool") then
				offset = view2.ToolOffset
			end
		end

		local p = (CFrame.new(initialHrpPosition) * CFrame.Angles(0, -self.yRotation, 0) * CFrame.Angles(
			self.xRotation,
			0,
			0
		) * offset).p

		self.viewportCamera.CFrame = CFrame.new(p, initialHrpPosition)

		if FFlagEnableNewAvatarViewportProps and self.props.cameraFieldOfView then
			self.viewportCamera.FieldOfView = self.props.cameraFieldOfView
		end
	end
end

function AvatarViewport:render()
	local size = self.props.size
	local position = self.props.position
	local visible = self.props.visible
	local backgroundTransparency = self.props.backgroundTransparency
	local setScrollingEnabled = self.props.setScrollingEnabled

	return Roact.createElement("ViewportFrame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = position,
		Size = size,
		BackgroundTransparency = backgroundTransparency,
		BackgroundColor3 = Colors.Graphite,
		BorderSizePixel = 0,
		Active = true,
		Visible = visible,
		[Roact.Ref] = self.viewportFrameRef,
		[Roact.Event.InputBegan] = function(_, input)
			if input.UserInputState == Enum.UserInputState.Begin then
				self.mouseOrTouchDown = true
				self.lastPosition = input.Position

				if FFlagEnableNewAvatarViewportProps then
					if setScrollingEnabled then
						setScrollingEnabled(false)
					end
				else
					setScrollingEnabled(false)
				end
				local inputChangedConnection = UserInputService.InputChanged:connect(
					function(input, _)
						if
							input.UserInputType == Enum.UserInputType.MouseMovement and self.mouseOrTouchDown
							or input.UserInputType == Enum.UserInputType.Touch
						then
							local offset = input.Position - self.lastPosition
							self.lastPosition = input.Position
							self.yRotation += offset.x * 0.0065
							self.xRotation += offset.y * 0.0065
							self.lastInputTime = tick()
						end
					end
				)
				local inputEndedConnection = UserInputService.InputEnded:connect(function(input, _)
					if
						input.UserInputType == Enum.UserInputType.MouseButton1
						or input.UserInputType == Enum.UserInputType.Touch
					then
						if self.mouseOrTouchDown then
							self.mouseOrTouchDown = false
							self.lastInputTime = tick()
							self:removeConnections()
						end

						if FFlagEnableNewAvatarViewportProps then
							if setScrollingEnabled then
								setScrollingEnabled(true)
							end
						else
							setScrollingEnabled(true)
						end
					end
				end)
				table.insert(self.connections, inputChangedConnection)
				table.insert(self.connections, inputEndedConnection)
			end
		end,
	}, {
		WorldModel = Roact.createElement("WorldModel", { [Roact.Ref] = self.worldModelRef }),
	})
end

function AvatarViewport:handleSpin()
	local flag = false
	spawn(function()
		while self.isMounted do
			if tick() - self.lastInputTime > 2 and not self.mouseOrTouchDown and not self.gamepadRotating then
				if not FFlagEnableNewAvatarViewportProps or not self.props.disableAutoRotation then
					flag = true
				end
			else
				flag = false
			end

			local function returnToDefaultPosition(xRotation, p) -- 1 equivalent call inferred from this helper
				xRotation %= 2 * math.pi
				if xRotation > math.pi then
					xRotation += p
					if xRotation > 2 * math.pi then
						return 0
					end
				else
					xRotation -= p
					if xRotation < 0 then
						return 0
					end
				end
				return xRotation
			end

			if flag then
				self.xRotation = returnToDefaultPosition(self.xRotation, math.rad(2)) -- inferred equivalent call
				self.yRotation += 0.012217304763960306
			elseif self.gamepadRotating then
				self.yRotation += self.delta * self.rotationDeltaY
				self.xRotation += self.delta * self.rotationDeltaX
			end

			self:setRotation()
			self.delta = RunService.RenderStepped:wait()
		end
	end)
end

function AvatarViewport:setUpGamepad()
	if
		isInExperienceUIVREnabled
		and FFlagEnableInExperienceUIPCVRFix
		and isSpatial()
		and FFlagEnableInspectAndBuyV2RootFlag
	then
		return
	end

	if UserInputService.GamepadEnabled then
		local vector2 = Vector2.new(0, 0)

		ContextActionService:UnbindCoreAction("RotateModel")
		ContextActionService:BindCoreAction(
			"RotateModel",
			function(_, userInputState, p)
				if userInputState == Enum.UserInputState.Change then
					vector2 = p.Position or vector2
					vector2 = Vector2.new(vector2.X, vector2.Y)
					if math.abs(vector2.X) > 0.2 or math.abs(vector2.Y) > 0.2 then
						self.lastInputTime = tick()
						self.gamepadRotating = true
						self.rotationDeltaY = 3 * vector2.X
						self.rotationDeltaX = 3 * vector2.Y
					else
						self.gamepadRotating = false
					end
				end

				return Enum.ContextActionResult.Sink
			end,
			false,
			Enum.KeyCode.Thumbstick2,
			Enum.KeyCode.ButtonA
		)
	end
end

function AvatarViewport:unbindActions()
	ContextActionService:UnbindCoreAction("RotateModel")
end

function AvatarViewport:removeConnections()
	for _, connection in pairs(self.connections) do
		connection:disconnect()
	end
end

function AvatarViewport:willUnmount()
	self.isMounted = false

	if self.characterModelPool then
		self.characterModelPool:onDestroy()
	end
	self:unbindActions()
	self:removeConnections()
end

local function AvatarViewportWrapper(props)
	return Roact.createElement(InspectAndBuyContext.Consumer, {
		render = function(views)
			local joined = Cryo.Dictionary.join(props, { views = views })
			return Roact.createElement(AvatarViewport, joined)
		end,
	})
end

return RoactRodux.UNSTABLE_connect2(function(data, _)
	return {
		view = data.view,
		tryingOnInfo = data.tryingOnInfo,
		gamepadEnabled = data.gamepadEnabled,
	}
end)(AvatarViewportWrapper)