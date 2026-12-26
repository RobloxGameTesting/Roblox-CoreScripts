local EventType = require(script.Parent.Parent.EventType)

local MoveToGoalEvent = { Name = "MoveToGoalEvent" }

local touchedConnection

local function spawnGoalArea(a: Vector3, b: Vector3)
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.Transparency = 1
	part.Size = Vector3.new(math.abs(b.X - a.X), 1, math.abs(b.Z - a.Z))
	part.Position = Vector3.new((b.X + a.X) / 2, 6.3, (b.Z + a.Z) / 2)
	part.Parent = workspace

	return part
end

function MoveToGoalEvent.StartEvent(callback)
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.Transparency = 1
	part.Size = Vector3.new(17, 1, 18)
	part.Position = Vector3.new(0.5, 6.3, -40)
	part.Parent = workspace

	task.wait(1)

	touchedConnection = part.Touched:Connect(function(otherPart)
		local player = game:GetService("Players"):GetPlayerFromCharacter(otherPart.Parent)
		if player then
			part:Destroy()

			task.wait(0.2)
			callback()

			if touchedConnection then
				touchedConnection:Disconnect()
				touchedConnection = nil
			end
		end
	end)
end

function MoveToGoalEvent.StopEvent()
	if touchedConnection then
		touchedConnection:Disconnect()
		touchedConnection = nil
	end
end

return MoveToGoalEvent