local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local Motion = require(parent.Motion)

local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens

local vectors = {
	[Enum.KeyCode.Left] = Vector2.new(-1, 0),
	[Enum.KeyCode.Right] = Vector2.new(1, 0),
	[Enum.KeyCode.Up] = Vector2.new(0, -1),
	[Enum.KeyCode.Down] = Vector2.new(0, 1),
}

local function getCameraDistance(degrees: number, size: Vector3, absoluteSize: Vector2): number -- 1 equivalent call inferred from this helper
	local v = if absoluteSize.X > 0 and absoluteSize.Y > 0 then absoluteSize.X / absoluteSize.Y else 1
	local angle = math.atan(math.tan(math.rad(degrees) / 2) * math.min(1, v))
	return math.max(size.Magnitude / 2, 0.01) / math.sin(angle)
end

local function ModelViewport(props)
	local tokens = useTokens()
	local reducedMotion = Foundation.Hooks.usePreferences().reducedMotion
	local ref = React.useRef(nil)
	local motion, current = Motion.useMotion({ size = UDim2.fromScale(1, 1) })
	local ref2 = React.useRef(current)
	ref2.current = current
	local state, setState = React.useState(nil)
	local state2, setState2 = React.useState(0)
	local model = props.model
	local fieldOfView = props.fieldOfView or 30
	local cameraDistanceScale = props.cameraDistanceScale or 1
	local isInteractive = props.isInteractive == true

	local ref3 = React.useRef({
		yaw = math.rad(20),
		pitch = math.rad(-15),
		zoom = 1,
		center = Vector3.zero,
		baseDistance = 0,
		camera = nil,
		sourceModel = nil,
		dragInput = nil,
		lastDragPosition = nil,
	})

	local callback = React.useCallback(function()
		local current = ref3.current
		local camera = current.camera
		if camera == nil then
			return
		end
		local cframe = CFrame.fromEulerAnglesYXZ(current.pitch, current.yaw, 0)
		local product = cframe * Vector3.new(0, 0, current.baseDistance * current.zoom)
		camera.CFrame = CFrame.lookAt(current.center + product, current.center)
	end, {})

	React.useEffect(function()
		local current = ref.current
		if current == nil or model == nil then
			return nil
		end

		local clone = model:Clone()
		if clone == nil then
			setState(model)
			local archivableChangedConnection = model:GetPropertyChangedSignal("Archivable"):Connect(function()
				setState2(function(x)
					return x + 1
				end)
			end)
			return function()
				archivableChangedConnection:Disconnect()
			end
		end

		setState(nil)
		local worldModel = Instance.new("WorldModel")
		worldModel.Parent = current
		clone.Parent = worldModel

		local camera = Instance.new("Camera")
		camera.CameraType = Enum.CameraType.Scriptable
		camera.FieldOfView = fieldOfView
		camera.Parent = worldModel
		current.CurrentCamera = camera

		local refCurrent = ref3.current
		refCurrent.camera = camera
		if refCurrent.sourceModel ~= model then
			refCurrent.yaw = math.rad(20)
			refCurrent.pitch = math.rad(-15)
			refCurrent.zoom = 1
			refCurrent.sourceModel = model
		end

		local cframe, size = clone:GetBoundingBox()
		clone:TranslateBy(-cframe.Position)
		refCurrent.center = Vector3.zero

		local function updateFit() -- 2 equivalent calls inferred from this helper
			refCurrent.baseDistance = getCameraDistance(fieldOfView, size, current.AbsoluteSize) * cameraDistanceScale -- inferred equivalent call
			callback()
		end
		local absoluteSizeChangedConnection = current:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateFit)
		updateFit() -- inferred equivalent call

		local flag = false
		local thread
		local connections = {}
		local function refreshPreview()
			thread = nil
			if flag then
				return
			end
			local modelClone = model:Clone()
			if modelClone == nil then
				return
			end
			local cframe, size2 = modelClone:GetBoundingBox()
			modelClone:TranslateBy(-cframe.Position)
			clone:Destroy()
			clone = modelClone
			clone.Parent = worldModel
			size = size2
			updateFit() -- inferred equivalent call
		end
		local function scheduleRefresh() -- 2 equivalent calls inferred from this helper
			if flag or thread ~= nil then
				return
			end
			thread = task.defer(refreshPreview)
		end
		local function observe(p) -- 3 equivalent calls inferred from this helper
			if connections[p] == nil then
				connections[p] = p.Changed:Connect(scheduleRefresh)
			end
		end
		local descendantAddedConnection
		local descendantRemovingConnection
		if isInteractive then
			observe(model) -- inferred equivalent call
			for _, descendant in model:GetDescendants() do
				observe(descendant) -- inferred equivalent call
			end

			descendantAddedConnection = model.DescendantAdded:Connect(function(descendant)
				observe(descendant) -- inferred equivalent call
				scheduleRefresh() -- inferred equivalent call
			end)
			descendantRemovingConnection = model.DescendantRemoving:Connect(function(descendant)
				local connection = connections[descendant]
				if connection ~= nil then
					connection:Disconnect()
					connections[descendant] = nil
				end
				scheduleRefresh() -- inferred equivalent call
			end)
		end

		return function()
			flag = true
			if thread ~= nil then
				task.cancel(thread)
			end
			if descendantAddedConnection then
				descendantAddedConnection:Disconnect()
			end
			if descendantRemovingConnection then
				descendantRemovingConnection:Disconnect()
			end
			for _, connection in connections do
				connection:Disconnect()
			end
			absoluteSizeChangedConnection:Disconnect()
			refCurrent.camera = nil
			refCurrent.dragInput = nil
			refCurrent.lastDragPosition = nil
			worldModel:Destroy()
		end
	end, { model or false, fieldOfView, cameraDistanceScale, isInteractive, callback, state2 })

	React.useEffect(function()
		local current = ref.current
		if current == nil or not isInteractive then
			return nil
		end
		local parent = current.Parent
		local flag = false
		local function resizeViewport()
			local absoluteSize = parent.AbsoluteSize
			if absoluteSize.X <= 0 or absoluteSize.Y <= 0 then
				return
			end
			ref2.current(Motion.createState({ size = UDim2.fromOffset(absoluteSize.X, absoluteSize.Y) }, {
				default = Motion.transition({
					duration = if flag and not reducedMotion then 0.25 else 0,
					easingStyle = Enum.EasingStyle.Quad,
				}),
			}))
			flag = true
		end
		resizeViewport()
		local absoluteSizeChangedConnection = parent:GetPropertyChangedSignal("AbsoluteSize"):Connect(resizeViewport)
		return function()
			absoluteSizeChangedConnection:Disconnect()
		end
	end, { isInteractive, reducedMotion })

	local callback2 = React.useCallback(function(_, dragInput)
		local current = ref3.current
		if not isInteractive or current.dragInput ~= nil then
			return
		end

		if
			dragInput.UserInputType == Enum.UserInputType.MouseButton1
			or dragInput.UserInputType == Enum.UserInputType.Touch
		then
			current.dragInput = dragInput
			current.lastDragPosition = dragInput.Position
		end
	end, { isInteractive })

	React.useEffect(function()
		if not isInteractive then
			return nil
		end
		local UserInputService = game:GetService("UserInputService")
		local inputChangedConnection = UserInputService.InputChanged:Connect(function(input)
			local current = ref3.current
			local dragInput = current.dragInput
			if dragInput == nil or current.lastDragPosition == nil then
				return
			end
			local isMouseMovement = dragInput.UserInputType == Enum.UserInputType.MouseButton1
				and input.UserInputType == Enum.UserInputType.MouseMovement
			if not isMouseMovement and input ~= dragInput then
				return
			end
			local offset = input.Position - current.lastDragPosition
			current.lastDragPosition = input.Position
			current.yaw -= offset.X * 0.01
			current.pitch = math.clamp(current.pitch - offset.Y * 0.01, math.rad(-85), math.rad(85))
			callback()
		end)
		local function clearDrag() -- 2 equivalent calls inferred from this helper
			ref3.current.dragInput = nil
			ref3.current.lastDragPosition = nil
		end
		local inputEndedConnection = UserInputService.InputEnded:Connect(function(input)
			if ref3.current.dragInput == input then
				clearDrag() -- inferred equivalent call
			end
		end)
		local windowFocusReleasedConnection = UserInputService.WindowFocusReleased:Connect(clearDrag)
		local inputBeganConnection = UserInputService.InputBegan:Connect(function(input, gameProcessed: boolean)
			local vector = vectors[input.KeyCode]
			if gameProcessed or vector == nil then
				return
			end
			local current = ref3.current
			current.yaw -= vector.X * math.rad(15)
			current.pitch = math.clamp(current.pitch - vector.Y * math.rad(15), math.rad(-85), math.rad(85))
			callback()
		end)
		return function()
			inputBeganConnection:Disconnect()
			inputChangedConnection:Disconnect()
			inputEndedConnection:Disconnect()
			windowFocusReleasedConnection:Disconnect()
			clearDrag() -- inferred equivalent call
		end
	end, { isInteractive, callback })

	local callback3 = React.useCallback(function(_, input)
		local current = ref3.current
		if isInteractive and current.dragInput == nil and input.UserInputType == Enum.UserInputType.MouseWheel then
			current.zoom = math.clamp(current.zoom - input.Position.Z * 0.12, 0.4, 2.5)
			callback()
		end
	end, { isInteractive, callback })

	return React.createElement(View, {
		Size = props.size or UDim2.fromScale(1, 1),
		backgroundStyle = if props.backgroundTransparency ~= nil
			then {
				Color3 = tokens.Color.Surface.Surface_200.Color3,
				Transparency = props.backgroundTransparency,
			}
			else nil,

		LayoutOrder = props.LayoutOrder,
		testId = props.testId,
	}, {
		Unavailable = if model ~= nil and state == model
			then React.createElement(Foundation.Text, {
				Text = props.unavailableText,
				tag = "size-full padding-small text-body-small text-wrap text-align-x-center content-default",
				testId = if props.testId ~= nil then `{props.testId}.Unavailable` else nil,
			})
			else nil,

		Viewport = React.createElement("ViewportFrame", {
			Visible = model == nil or state ~= model,
			Size = if isInteractive then motion.size else UDim2.fromScale(1, 1),
			BackgroundColor3 = tokens.Color.Surface.Surface_200.Color3,
			BackgroundTransparency = props.backgroundTransparency or tokens.Color.Surface.Surface_200.Transparency,
			BorderSizePixel = 0,
			Active = isInteractive,
			ref = ref,
			[React.Tag] = if props.testId ~= nil then `data-testid={props.testId}.Viewport` else nil,
			[React.Event.InputBegan] = callback2,
			[React.Event.InputChanged] = callback3,
		}),
	})
end

return React.memo(ModelViewport)