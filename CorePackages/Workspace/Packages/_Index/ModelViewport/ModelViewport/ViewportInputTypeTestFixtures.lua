local function makeInput(userInputType, position: Vector3?) -- 6 equivalent calls inferred from this helper
	return {
		UserInputType = userInputType,
		Position = position or Vector3.zero,
	}
end

local ViewportInputTypeTestFixtures = {}

function ViewportInputTypeTestFixtures.mouseMovement(position: Vector3?)
	return makeInput(Enum.UserInputType.MouseMovement, position) -- inferred equivalent call
end
function ViewportInputTypeTestFixtures.mouseButton1(position: Vector3?)
	return makeInput(Enum.UserInputType.MouseButton1, position) -- inferred equivalent call
end
function ViewportInputTypeTestFixtures.mouseButton2(position: Vector3?)
	return makeInput(Enum.UserInputType.MouseButton2, position) -- inferred equivalent call
end
function ViewportInputTypeTestFixtures.mouseButton3(position: Vector3?)
	return makeInput(Enum.UserInputType.MouseButton3, position) -- inferred equivalent call
end
function ViewportInputTypeTestFixtures.mouseWheel(z: number)
	return makeInput(Enum.UserInputType.MouseWheel, Vector3.new(0, 0, z)) -- inferred equivalent call
end
function ViewportInputTypeTestFixtures.touch(position: Vector3?)
	return makeInput(Enum.UserInputType.Touch, position) -- inferred equivalent call
end

return ViewportInputTypeTestFixtures