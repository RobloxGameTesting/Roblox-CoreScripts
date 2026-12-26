local ViewportInputTypeTestFixtures = {}

function ViewportInputTypeTestFixtures.mouseMovement(position: Vector3?)
	return {
		UserInputType = Enum.UserInputType.MouseMovement,
		Position = position or Vector3.zero,
	}
end

function ViewportInputTypeTestFixtures.mouseButton1(position: Vector3?)
	return {
		UserInputType = Enum.UserInputType.MouseButton1,
		Position = position or Vector3.zero,
	}
end

function ViewportInputTypeTestFixtures.mouseButton2(position: Vector3?)
	return {
		UserInputType = Enum.UserInputType.MouseButton2,
		Position = position or Vector3.zero,
	}
end

function ViewportInputTypeTestFixtures.mouseWheel(z: number)
	return {
		UserInputType = Enum.UserInputType.MouseWheel,
		Position = Vector3.new(0, 0, z),
	}
end

function ViewportInputTypeTestFixtures.touch(position: Vector3?)
	return {
		UserInputType = Enum.UserInputType.Touch,
		Position = position or Vector3.zero,
	}
end

function ViewportInputTypeTestFixtures.keyboard()
	return { UserInputType = Enum.UserInputType.Keyboard }
end

return ViewportInputTypeTestFixtures