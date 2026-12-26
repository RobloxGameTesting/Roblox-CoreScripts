local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local FFlagBuildExperienceWorldJoystick = require(parent.SharedFlags).FFlagBuildExperienceWorldJoystick
local createWorldTouchInput = require(BuildExperience.WorldTouchControls.createWorldTouchInput)
local joystickMath = require(BuildExperience.WorldTouchControls.joystickMath)
local viewerCameraMath = require(BuildExperience.ViewerCamera.viewerCameraMath)
local viewerWorldRaycast = require(BuildExperience.ViewerCamera.viewerWorldRaycast)

local functions = {
	pick = function(state, vector2: Vector2)
		local result = viewerWorldRaycast(state, workspace, vector2)
		if result == nil then
			return nil
		end
		return { position = result.Position, normal = result.Normal, part = result.Instance }
	end,
	getRayDirection = function(object: Camera, vector: Vector2)
		return object:ScreenPointToRay(vector.X, vector.Y).Direction.Unit
	end,
}

local function createInputAction(parent, name: string, kind, items)
	local inputAction = Instance.new("InputAction")
	inputAction.Name = name
	inputAction.Type = kind
	for _, item in items do
		local inputBinding = Instance.new("InputBinding")
		inputBinding.KeyCode = item.KeyCode or Enum.KeyCode.None
		inputBinding.PrimaryModifier = item.PrimaryModifier or Enum.KeyCode.None
		inputBinding.Up = item.Up or Enum.KeyCode.None
		inputBinding.Down = item.Down or Enum.KeyCode.None
		inputBinding.Left = item.Left or Enum.KeyCode.None
		inputBinding.Right = item.Right or Enum.KeyCode.None
		inputBinding.Vector2Scale = item.Vector2Scale or Vector2.one
		inputBinding.Parent = inputAction
	end
	inputAction.Parent = parent
	return inputAction
end

local function getFocusCFrame(
	target: Vector3,
	radius: number,
	rect: Rect?,
	viewportSize: Vector2,
	degrees: number,
	model,
	flag: boolean
): CFrame?
	local rotation = CFrame.lookAt(Vector3.new(0.5, 0.5, 1), Vector3.zero).Rotation
	if rect == nil or viewportSize.X <= 1 or viewportSize.Y <= 1 then
		local z = math.max(10, radius * 2.5)
		return CFrame.lookAt(target + Vector3.new(z * 0.5, z * 0.5, z), target)
	end
	local width, height = rect.Width, rect.Height
	if width <= 1 or height <= 1 then
		return nil
	end
	local clamped = math.min(32, width / 4, height / 4)
	local ratio = math.tan(math.rad(degrees) / 2) * 2 / viewportSize.Y
	local product = (rect.Min.X + clamped - viewportSize.X / 2) * ratio
	local product2 = (rect.Max.X - clamped - viewportSize.X / 2) * ratio
	local product3 = (viewportSize.Y / 2 - rect.Max.Y + clamped) * ratio
	local product4 = (viewportSize.Y / 2 - rect.Min.Y - clamped) * ratio
	local midpoint, midpoint2 = (product + product2) / 2, (product3 + product4) / 2
	local v = math.max(
		10,
		radius * math.sqrt(1 + product * product) / (midpoint - product),
		radius * math.sqrt(1 + product2 * product2) / (product2 - midpoint),
		radius * math.sqrt(1 + product3 * product3) / (midpoint2 - product3),
		radius * math.sqrt(1 + product4 * product4) / (product4 - midpoint2)
	)

	if flag and model ~= nil then
		local cframe, size = model:GetBoundingBox()
		local v2 = 10
		for i = -1, 1, 2 do
			for j = -1, 1, 2 do
				for k = -1, 1, 2 do
					local worldPoint = cframe:PointToWorldSpace(size * Vector3.new(i, j, k) / 2)
					local localVector = rotation:VectorToObjectSpace(worldPoint - target)
					v2 = math.max(
						v2,
						localVector.Z + 1,
						(-localVector.X - product * localVector.Z) / (midpoint - product),
						(localVector.X + product2 * localVector.Z) / (product2 - midpoint),
						(-localVector.Y - product3 * localVector.Z) / (midpoint2 - product3),
						(localVector.Y + product4 * localVector.Z) / (product4 - midpoint2)
					)
				end
			end
		end

		v = math.max(v / 1.5, v2)
	end
	local worldVector = rotation:VectorToWorldSpace(Vector3.new(midpoint * v, midpoint2 * v, -v))
	return CFrame.new(target - worldVector) * rotation
end

local function getRecenteredCFrame(
	position: Vector3,
	cframe: CFrame,
	rect: Rect,
	viewportSize: Vector2,
	degrees: number
): CFrame?
	local v = -cframe:PointToObjectSpace(position).Z
	if v <= 0 or rect.Width <= 1 or rect.Height <= 1 or viewportSize.X <= 1 or viewportSize.Y <= 1 then
		return nil
	end
	local ratio = math.tan(math.rad(degrees) / 2) * 2 / viewportSize.Y
	local midpoint = (rect.Min + rect.Max) / 2
	local rotation = cframe.Rotation
	local worldVector = rotation:VectorToWorldSpace(
		Vector3.new(
			(midpoint.X - viewportSize.X / 2) * ratio * v,
			(viewportSize.Y / 2 - midpoint.Y) * ratio * v,
			-v
		)
	)

	return CFrame.new(position - worldVector) * rotation
end

local function createTeamCreateFreeCamera(state, object, data, p, callback, p2, p3)
	local v = p or game:GetService("GuiService")
	local fn = callback or createInputAction
	state.CameraType = Enum.CameraType.Scriptable
	state.CFrame = CFrame.new(0, 150, 300) * CFrame.Angles(math.rad(-15), 0, 0)

	local token = 0
	local v2, ry = state.CFrame:ToEulerAnglesYXZ()
	local position
	local radius = 0
	local model
	local flag = false
	local flag2 = false
	local state2
	local lastRect
	local lastViewportSize = state.ViewportSize
	local fieldOfView = state.FieldOfView
	local elapsed = 0
	local flag3 = false
	local v3
	local lastTotalTranslation
	local valuesByKey = {}
	local v4
	local v5
	local v6

	local flag4 = false
	local lastToken = 0
	local lastValue
	local flag5 = false

	local function rotateBy(vector2: Vector2)
		if vector2.Magnitude > 0 then
			flag = false
			state2 = nil
		end
		ry -= vector2.X * 0.003
		v2 = math.clamp(v2 - vector2.Y * 0.003, -1.5676547341413067, 1.5676547341413067)
		state.CFrame = CFrame.new(state.CFrame.Position) * CFrame.fromEulerAnglesYXZ(v2, ry, 0)
	end

	local function getWorldPick() -- 2 equivalent calls inferred from this helper
		return p3 or functions
	end

	local function startLook(key, flag: boolean)
		v4 = key
		local vector2 = Vector2.new(key.Position.X, key.Position.Y)
		v5 = vector2
		local isWorldItem = data.isWorldItem
		local v = if flag and isWorldItem ~= nil then getWorldPick().pick(state, vector2) else nil -- inferred equivalent call
		v6 = if v ~= nil and isWorldItem ~= nil and isWorldItem(v.part) then v else nil
	end

	local function endLook() -- 4 equivalent calls inferred from this helper
		v4 = nil
		v5 = nil
		v6 = nil
	end

	local function isTouchOver(input): boolean -- 3 equivalent calls inferred from this helper
		return input.UserInputState == Enum.UserInputState.End or input.UserInputState == Enum.UserInputState.Cancel
	end

	local function countFreeTouches() -- 1 equivalent call inferred from this helper
		local count = 0
		for _, value in valuesByKey do
			if not value then
				count += 1
			end
		end
		return count
	end

	local function isInputBlocked() -- 6 equivalent calls inferred from this helper
		return data.getIsOpen() or object:GetFocusedTextBox() ~= nil
	end

	local function isChatUsingInput(): boolean
		if not data.getIsChatOpen() then
			return false
		end
		if v.SelectedObject ~= nil then
			return true
		end
		local worldChatTop = data.getWorldChatTop()
		local worldChatLeft = data.getWorldChatLeft()
		local guiInset = v:GetGuiInset()
		local mouseLocation = object:GetMouseLocation()
		return worldChatTop ~= nil and mouseLocation.Y >= worldChatTop + guiInset.Y
			or worldChatLeft ~= nil and mouseLocation.X >= worldChatLeft + guiInset.X
	end

	local teamCreateFreeCamera = Instance.new("InputContext")
	teamCreateFreeCamera.Name = "TeamCreateFreeCamera"
	teamCreateFreeCamera.Priority = 1000
	teamCreateFreeCamera.Sink = true
	teamCreateFreeCamera.Enabled = not isInputBlocked() -- inferred equivalent call

	teamCreateFreeCamera.Parent = game:GetService("CoreGui")

	local result = fn(teamCreateFreeCamera, "Move", Enum.InputActionType.Direction2D, {
		{ Up = Enum.KeyCode.W, Down = Enum.KeyCode.S, Left = Enum.KeyCode.A, Right = Enum.KeyCode.D },
		{ Up = Enum.KeyCode.Up, Down = Enum.KeyCode.Down, Left = Enum.KeyCode.Left, Right = Enum.KeyCode.Right },
		{ KeyCode = Enum.KeyCode.Thumbstick1 },
	})
	local result2 = fn(teamCreateFreeCamera, "Elevate", Enum.InputActionType.Direction1D, {
		{ Up = Enum.KeyCode.E, Down = Enum.KeyCode.Q },
		{ Up = Enum.KeyCode.ButtonR2, Down = Enum.KeyCode.ButtonL2 },
	})
	local result3 = fn(teamCreateFreeCamera, "Sprint", Enum.InputActionType.Bool, {
		{ KeyCode = Enum.KeyCode.LeftShift },
		{ KeyCode = Enum.KeyCode.RightShift },
	})
	local result4 = fn(teamCreateFreeCamera, "Look", Enum.InputActionType.Bool, {
		{ KeyCode = Enum.KeyCode.MouseRightButton },
	})
	local result5 = fn(teamCreateFreeCamera, "Pan", Enum.InputActionType.Direction2D, {
		{
			KeyCode = Enum.KeyCode.MouseDelta,
			PrimaryModifier = Enum.KeyCode.MouseRightButton,
			Vector2Scale = Vector2.new(-0.003, -0.003),
		},
		{
			KeyCode = Enum.KeyCode.TrackpadPan,
			Vector2Scale = Vector2.new(-0.042, -0.042),
		},
		{ KeyCode = Enum.KeyCode.Thumbstick2, Vector2Scale = Vector2.new(-2.5, 2.5) },
	})

	local function isTouchGestureBlocked(gameProcessed: boolean): boolean -- 2 equivalent calls inferred from this helper
		for _, value in valuesByKey do
			if value then
				return true
			end
		end
		return gameProcessed
	end

	local touchStartedConnection = object.TouchStarted:Connect(
		function(key, flag: boolean)
			if flag5 then
				return
			end
			if FFlagBuildExperienceWorldJoystick and p2 ~= nil then
				for k in valuesByKey do
					if isTouchOver(k) then -- inferred equivalent call
						valuesByKey[k] = nil
					end
				end
				if v4 ~= nil and isTouchOver(v4) then -- inferred equivalent call
					endLook() -- inferred equivalent call
				end
			end
			valuesByKey[key] = flag or isInputBlocked() -- inferred equivalent call
			if valuesByKey[key] then
				lastTotalTranslation = nil
				v3 = nil
			end
			if FFlagBuildExperienceWorldJoystick and p2 ~= nil and not valuesByKey[key] and v4 == nil then
				startLook(key, true)
			end
		end
	)
	local touchEndedConnection = object.TouchEnded:Connect(function(otherPart)
		valuesByKey[otherPart] = nil
		if FFlagBuildExperienceWorldJoystick and otherPart == v4 then
			endLook() -- inferred equivalent call

			for k, value in valuesByKey do
				if not value and not isTouchOver(k) then -- inferred equivalent call
					v4 = k
					local vector2 = Vector2.new(k.Position.X, k.Position.Y)
					v5 = vector2
					local _isWorldItem = data.isWorldItem

					v6 = nil

					return
				end
			end
		end
	end)

	local windowFocusReleasedConnection = if FFlagBuildExperienceWorldJoystick and p2 ~= nil
		then object.WindowFocusReleased:Connect(function()
			table.clear(valuesByKey)
			endLook() -- inferred equivalent call
		end)
		else nil

	local inputChangedConnection = if FFlagBuildExperienceWorldJoystick and p2 ~= nil
		then object.InputChanged:Connect(function(input)
			if flag5 or input ~= v4 or v5 == nil then
				return
			end
			local vector2 = Vector2.new(input.Position.X, input.Position.Y)
			local difference = vector2 - v5
			v5 = vector2

			if v3 ~= nil or isInputBlocked() or countFreeTouches() ~= 1 then -- inferred equivalent call
				v6 = nil
				return
			end
			local v = v6
			if v == nil then
				rotateBy(difference)
				return
			end
			local cframe = viewerCameraMath.grab(
				state.CFrame,
				v.position,
				v.normal,
				getWorldPick().getRayDirection(state, vector2) -- inferred equivalent call
			)
			if cframe ~= nil then
				flag = false
				state2 = nil
				state.CFrame = cframe
			end
		end)
		else nil

	local touchPanConnection = object.TouchPan:Connect(
		function(touchPositions, totalTranslation: Vector2, _: Vector2, state3, gameProcessed: boolean)
			if FFlagBuildExperienceWorldJoystick and p2 ~= nil then
				return
			end

			if
				flag5
				or isTouchGestureBlocked(gameProcessed) -- inferred equivalent call
				or isInputBlocked() -- inferred equivalent call
				or #touchPositions ~= 1
				or v3 ~= nil
				or state3 == Enum.UserInputState.End
				or state3 == Enum.UserInputState.Cancel
			then
				lastTotalTranslation = nil
				return
			end
			if state3 == Enum.UserInputState.Begin then
				lastTotalTranslation = totalTranslation
			elseif state3 == Enum.UserInputState.Change and lastTotalTranslation ~= nil then
				local difference = totalTranslation - lastTotalTranslation
				lastTotalTranslation = totalTranslation
				if difference.Magnitude > 0 then
					flag = false
					state2 = nil
				end
				ry -= difference.X * 0.003
				v2 = math.clamp(v2 - difference.Y * 0.003, -1.5676547341413067, 1.5676547341413067)
				state.CFrame = CFrame.new(state.CFrame.Position) * CFrame.fromEulerAnglesYXZ(v2, ry, 0)
			end
		end
	)

	local touchPinchConnection = object.TouchPinch:Connect(
		function(_, scale: number, _: number, state3, gameProcessed: boolean)
			if
				flag5
				or isTouchGestureBlocked(gameProcessed) -- inferred equivalent call
				or isInputBlocked() -- inferred equivalent call
				or state3 == Enum.UserInputState.End
				or state3 == Enum.UserInputState.Cancel
			then
				v3 = nil
				return
			end
			if not (scale > 0 and scale < math.huge) then
				return
			end
			if state3 == Enum.UserInputState.Begin then
				lastTotalTranslation = nil
				v3 = {
					cframe = state.CFrame,
					distance =
						if position ~= nil then math.max(1, (state.CFrame.Position - position).Magnitude) else 300,

					scale = scale,
				}
			elseif state3 == Enum.UserInputState.Change and v3 ~= nil then
				if scale ~= v3.scale then
					flag = false
					state2 = nil
				end

				local clamped = math.clamp(v3.distance * (v3.scale / scale) ^ 0.35, 1, 100_000)
				local position2 = v3.cframe.Position + v3.cframe.LookVector * (v3.distance - clamped)
				state.CFrame = CFrame.new(position2) * v3.cframe.Rotation
			end
		end
	)

	local function reportSettling(setWorldCameraSettling)
		if token ~= lastToken then
			lastToken = token
			local focusRequest = data.getFocusRequest()
			flag4 = position ~= nil and not (focusRequest ~= nil and focusRequest.isInWorld == true)
		end
		if not flag or not flag3 and state2 == nil then
			flag4 = false
		end
		if lastValue ~= flag4 then
			lastValue = flag4
			setWorldCameraSettling(flag4)
		end
	end

	local function step(dt: number)
		if flag5 then
			return
		end
		local rect = data.getWorldViewportRect()
		local worldChatTop = data.getWorldChatTop()
		local worldChatLeft = data.getWorldChatLeft()
		local viewportSize = state.ViewportSize
		local rect2
		if rect ~= nil then
			local guiInset = v:GetGuiInset()
			rect = Rect.new(rect.Min + guiInset, rect.Max + guiInset)
			if worldChatTop ~= nil then
				worldChatTop += guiInset.Y
			end
			if worldChatLeft ~= nil then
				worldChatLeft += guiInset.X
			end
			local vector2 = Vector2.new(
				math.clamp(rect.Min.X, 0, viewportSize.X),
				math.clamp(rect.Min.Y, 0, viewportSize.Y)
			)
			local x = math.max(vector2.X, math.min(viewportSize.X, rect.Max.X, worldChatLeft or math.huge))
			local min = math.min(viewportSize.Y, rect.Max.Y)

			rect = Rect.new(vector2, Vector2.new(x, math.max(vector2.Y, math.min(min, worldChatTop or math.huge))))

			local y = if object.OnScreenKeyboardVisible then object.OnScreenKeyboardSize.Y else 0

			local min2 = math.min(min, if worldChatTop ~= nil then worldChatTop + y else math.huge)
			rect2 = Rect.new(
				vector2,
				Vector2.new(
					x,
					math.max(min2, math.min(min, vector2.Y + (min - vector2.Y) * 0.3))
				)
			)
		end

		if rect ~= lastRect or viewportSize ~= lastViewportSize or state.FieldOfView ~= fieldOfView then
			lastRect = rect
			lastViewportSize = viewportSize
			fieldOfView = state.FieldOfView
			elapsed = 0
			flag3 = true
		else
			elapsed += dt
		end
		local focusRequest = data.getFocusRequest()
		if focusRequest == nil then
			position = nil
			model = nil
			flag = false
			state2 = nil
		end
		if focusRequest ~= nil and focusRequest.token ~= token and focusRequest ~= nil then
			token = focusRequest.token
			state2 = nil
			position = focusRequest.position
			radius = focusRequest.radius
			model = focusRequest.model
			flag = true
			flag2 = false
			flag3 = true
			v3 = nil
			lastTotalTranslation = nil
			elapsed = 0
		end
		local flag6 = rect ~= nil and (not data.getIsChatOpen() or worldChatTop ~= nil or worldChatLeft ~= nil)

		if position ~= nil and flag6 and flag and flag3 and elapsed >= 0.1 then
			flag3 = false
			v3 = nil
			lastTotalTranslation = nil

			local cframe
			if flag2 then
				cframe = getRecenteredCFrame(
					position,
					if state2 ~= nil then state2.target else state.CFrame,
					rect,
					viewportSize,
					state.FieldOfView
				)
			else
				cframe = getFocusCFrame(
					position,
					radius,
					rect2,
					viewportSize,
					state.FieldOfView,
					model,
					worldChatTop ~= nil or worldChatLeft ~= nil
				)
			end
			if cframe ~= nil then
				flag2 = true
				state2 = { start = state.CFrame, target = cframe, elapsed = 0 }
			end
		end

		if state2 ~= nil then
			state2.elapsed += dt
			local progress = math.clamp(state2.elapsed / 0.25, 0, 1)
			local alpha = progress * progress * (3 - progress * 2)
			if progress == 1 then
				state.CFrame = state2.target
			else
				state.CFrame = state2.start:Lerp(state2.target, alpha)
			end
			v2, ry = state.CFrame:ToEulerAnglesYXZ()
			if progress == 1 then
				state2 = nil
			end
		end
		local setWorldCameraSettling = data.setWorldCameraSettling
		if FFlagBuildExperienceWorldJoystick and p2 ~= nil and setWorldCameraSettling ~= nil then
			reportSettling(setWorldCameraSettling)
		end
		local inputBlocked = isInputBlocked() -- inferred equivalent call
		teamCreateFreeCamera.Enabled = not inputBlocked and not isChatUsingInput()
		if not teamCreateFreeCamera.Enabled then
			if inputBlocked then
				v3 = nil
				lastTotalTranslation = nil
			end
			object.MouseBehavior = Enum.MouseBehavior.Default
			return
		end

		local state3 = result4:GetState()
		if state3 then
			object.MouseBehavior = Enum.MouseBehavior.LockCurrentPosition
		else
			object.MouseBehavior = Enum.MouseBehavior.Default
		end

		local product = result5:GetState() * dt
		if product.Magnitude > 0 then
			flag = false
			state2 = nil
		end
		ry += product.X
		v2 = math.clamp(v2 + product.Y, -1.5676547341413067, 1.5676547341413067)

		local cframe = CFrame.fromEulerAnglesYXZ(v2, ry, 0)
		local product2 = dt * 50 * (result3:GetState() and 5 or 1)
		local state4 = result:GetState()
		local cframePosition = state.CFrame.Position

		local position2 = cframePosition
			+ (cframe.RightVector * state4.X + cframe.LookVector * state4.Y + Vector3.yAxis * result2:GetState())
				* product2

		if FFlagBuildExperienceWorldJoystick and p2 ~= nil then
			local combinedMove = joystickMath.combineMove(state4, p2.getMove())
			local clamped = math.clamp(result2:GetState() + p2.getElevate(), -1, 1)
			local position3 = state.CFrame.Position
			position2 = position3
				+ (cframe.RightVector * combinedMove.X + cframe.LookVector * combinedMove.Y + Vector3.yAxis * clamped)
					* product2
		end

		if position2 ~= state.CFrame.Position then
			flag = false
			state2 = nil
		end

		state.CFrame = CFrame.new(position2) * cframe
	end

	return {
		step = step,
		destroy = function()
			flag5 = true
			teamCreateFreeCamera:Destroy()
			state2 = nil
			v3 = nil
			lastTotalTranslation = nil
			table.clear(valuesByKey)
			if FFlagBuildExperienceWorldJoystick and inputChangedConnection ~= nil then
				inputChangedConnection:Disconnect()
				endLook() -- inferred equivalent call
			end
			if FFlagBuildExperienceWorldJoystick and windowFocusReleasedConnection ~= nil then
				windowFocusReleasedConnection:Disconnect()
			end
			touchStartedConnection:Disconnect()
			touchEndedConnection:Disconnect()
			touchPanConnection:Disconnect()
			touchPinchConnection:Disconnect()
			object.MouseBehavior = Enum.MouseBehavior.Default
		end,
	}
end

return createTeamCreateFreeCamera