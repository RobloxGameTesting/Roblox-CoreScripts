local ControlVisibility = {}

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local mouse = LocalPlayer:GetMouse()

local TweenService = game:GetService("TweenService")

function ControlVisibility.setupControl(data)
	local lastTime = os.time()
	local flag = false
	local flag2 = false

	mouse.Move:Connect(function()
		lastTime = os.time()
	end)

	data.ControlBarContainer.MouseEnter:Connect(function()
		flag = true
	end)

	data.ControlBarContainer.MouseLeave:Connect(function()
		flag = false
	end)

	local tween
	local function createTween()
		tween = TweenService:Create(
			data.ControlBarContainer,
			TweenInfo.new(2),
			{ Position = data.ControlBarContainerNonVisiblePosition }
		)
		if tween then
			tween.Completed:Connect(function()
				createTween()
			end)
		else
			error("Failed to create tween for control visibility")
		end
	end
	createTween()

	task.spawn(function()
		while true do
			if not tween then
				error("No current tween for control visibility")
			end
			if not flag and os.time() - lastTime > 2 then
				if not flag2 then
					flag2 = true
					tween:Play()
				end
			elseif flag2 then
				flag2 = false
				tween:Cancel()
				data.ControlBarContainer.Position = data.ControlBarContainerVisiblePosition
			end

			task.wait(0.1)
		end
	end)
end

return ControlVisibility