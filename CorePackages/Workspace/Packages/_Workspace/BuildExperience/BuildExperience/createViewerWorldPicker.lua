local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local FFlagBuildExperienceWorldJoystick = require(parent.SharedFlags).FFlagBuildExperienceWorldJoystick

local function toScreenPoint(input): Vector2 -- 3 equivalent calls inferred from this helper
	return Vector2.new(input.Position.X, input.Position.Y)
end

local function raycast(camera, world, screenPoint: Vector2)
	local ray = camera:ScreenPointToRay(screenPoint.X, screenPoint.Y)
	local filterDescendantsInstances = {}
	local terrain = world:FindFirstChildWhichIsA("Terrain")
	if terrain ~= nil then
		table.insert(filterDescendantsInstances, terrain)
	end
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.BruteForceAllSlow = true
	for _ = 1, 50 do
		raycastParams.FilterDescendantsInstances = filterDescendantsInstances
		local raycastResult = world:Raycast(ray.Origin, ray.Direction * 1000, raycastParams)
		if raycastResult == nil then
			return nil
		end
		local instance = raycastResult.Instance
		if instance:IsA("BasePart") and instance.Transparency < 1 then
			return instance
		end
		table.insert(filterDescendantsInstances, instance)
	end
	return nil
end

local function createViewerWorldPicker(data)
	local valuesByKey = {}

	local function pick(input) -- 2 equivalent calls inferred from this helper
		local instance = raycast(data.camera, data.world, toScreenPoint(input))
		if instance ~= nil then
			data.onPick(instance)
		elseif data.onMiss ~= nil then
			data.onMiss()
		end
	end

	local connections = {
		data.userInputService.InputBegan:Connect(function(input, gameProcessed: boolean)
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				if not gameProcessed and not data.isBlocked() then
					pick(input) -- inferred equivalent call
				end
			elseif input.UserInputType == Enum.UserInputType.Touch then
				if FFlagBuildExperienceWorldJoystick and gameProcessed then
					return
				end
				local isGesture = gameProcessed or data.isBlocked() or next(valuesByKey) ~= nil
				for _, value in valuesByKey do
					value.isGesture = true
				end
				valuesByKey[input] = { start = toScreenPoint(input), isGesture = isGesture } -- inferred equivalent call
			end
		end),
		data.userInputService.InputChanged:Connect(function(input)
			local value = valuesByKey[input]
			if value ~= nil and (toScreenPoint(input) - value.start).Magnitude > 12 then -- inferred equivalent call
				value.isGesture = true
			end
		end),
		data.userInputService.InputEnded:Connect(function(input, gameProcessed: boolean)
			local value = valuesByKey[input]
			if value == nil then
				return
			end
			valuesByKey[input] = nil

			if
				value.isGesture
				or gameProcessed
				or input.UserInputState == Enum.UserInputState.Cancel
				or (toScreenPoint(input) - value.start).Magnitude > 12 -- inferred equivalent call
				or data.isBlocked()
			then
				return
			end
			pick(input) -- inferred equivalent call
		end),
	}

	return function()
		for _, connection in connections do
			connection:Disconnect()
		end
		table.clear(valuesByKey)
	end
end

return createViewerWorldPicker