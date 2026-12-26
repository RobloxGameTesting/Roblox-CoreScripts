local Players = game:GetService("Players")

local parent = script.Parent.Parent
local parent2 = parent.Parent

local React = require(parent2.React)

local Portrait = Enum.ScreenOrientation.Portrait
local Sensor = Enum.ScreenOrientation.Sensor

return function(flag: boolean, p)
	React.useEffect(function()
		if not flag then
			return
		end

		local localPlayer = Players.LocalPlayer

		local instance = p or (if localPlayer then localPlayer:FindFirstChildOfClass("PlayerGui") else nil)
		if instance == nil then
			return
		end

		local screenOrientation = instance.ScreenOrientation
		local previousScreenOrientation

		if
			instance.CurrentScreenOrientation == Portrait
			and screenOrientation ~= Portrait
			and screenOrientation ~= Sensor
		then
			previousScreenOrientation = screenOrientation
			screenOrientation = Portrait
		end

		local done = false
		local count = 0
		local lastTime = 0

		local screenOrientationChangedConnection = instance:GetPropertyChangedSignal("ScreenOrientation")
			:Connect(function()
				local screenOrientation2 = instance.ScreenOrientation
				if done or screenOrientation2 == Portrait then
					return
				end

				if screenOrientation2 ~= previousScreenOrientation then
					screenOrientation = screenOrientation2
					previousScreenOrientation = nil
				end

				local now = os.clock()
				if now - lastTime > 1 then
					lastTime = now
					count = 0
				end
				if count >= 3 then
					done = true
					return
				end
				count += 1
				instance.ScreenOrientation = Portrait
			end)

		instance.ScreenOrientation = Portrait

		return function()
			screenOrientationChangedConnection:Disconnect()

			if not done and instance.ScreenOrientation == Portrait then
				instance.ScreenOrientation = screenOrientation
			end
		end
	end, { flag, p })
end