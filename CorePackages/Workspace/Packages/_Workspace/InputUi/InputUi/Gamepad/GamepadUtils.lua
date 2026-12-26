local defineFastFlag = game:DefineFastFlag("AXSetAngularVelocityIsOptional", false)

local GamepadUtils = {}

function GamepadUtils.normalizeStickByDeadzone(vector2: Vector2, value: number?): Vector2
	local magnitude = vector2.Magnitude
	local v = value or 0.2
	if magnitude < v then
		return Vector2.new(0, 0)
	end
	return (magnitude - v) / (1 - v) * vector2.Unit
end

function GamepadUtils.rotateAndZoom(p, p2: number, callback, callback2, callback3)
	local stickByDeadzone = GamepadUtils.normalizeStickByDeadzone(Vector2.new(p.Position.X, p.Position.Y))
	if stickByDeadzone == Vector2.new(0, 0) then
		return
	end
	if defineFastFlag then
		if callback then
			callback(0)
		end
	else
		callback(0)
	end
	if callback2 and math.abs(stickByDeadzone.X) > 0.5 then
		callback2(p2 * stickByDeadzone.X * math.rad(120))
	end

	if callback3 and math.abs(stickByDeadzone.Y) > 0.5 then
		callback3(p2 * -stickByDeadzone.Y * 10)
	end
end

function GamepadUtils.mapPositionToDirection(vector2: Vector2)
	local stickByDeadzone = GamepadUtils.normalizeStickByDeadzone(vector2)
	local x = stickByDeadzone.X
	local y = stickByDeadzone.Y

	if x * x + y * y > 0.25 then
		local v = math.atan2(y, x)

		if v > math.rad(-135) and v <= math.rad(-45) then
			return Enum.KeyCode.Down
		elseif v > math.rad(-45) and v <= math.rad(45) then
			return Enum.KeyCode.Right
		elseif v > math.rad(45) and v <= math.rad(135) then
			return Enum.KeyCode.Up
		elseif v > math.rad(135) or v <= math.rad(-135) then
			return Enum.KeyCode.Left
		end
	end

	return nil
end

return GamepadUtils