local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")

local function bindLibraryBackInput(callback)
	local buildLibraryBack = Instance.new("InputContext")
	buildLibraryBack.Name = "BuildLibraryBack"
	buildLibraryBack.Priority = 2000
	buildLibraryBack.Sink = true
	local back = Instance.new("InputAction")
	back.Name = "Back"
	back.Type = Enum.InputActionType.Bool
	for _, keyCode in { Enum.KeyCode.Escape, Enum.KeyCode.ButtonB } do
		local inputBinding = Instance.new("InputBinding")
		inputBinding.KeyCode = keyCode
		inputBinding.Parent = back
	end
	back.Parent = buildLibraryBack

	local currentChatOpen = false

	local isKeyDown = false

	local enabled = false
	local function update() -- 4 equivalent calls inferred from this helper
		local enabled2 = not currentChatOpen and not isKeyDown and UserInputService:GetFocusedTextBox() == nil

		if not enabled2 then
			enabled = false
		end
		buildLibraryBack.Enabled = enabled2
	end
	update() -- inferred equivalent call
	local connections = {
		back.Pressed:Connect(function()
			enabled = buildLibraryBack.Enabled
		end),
		back.Released:Connect(function()
			if enabled then
				enabled = false
				callback()
			end
		end),
		UserInputService.TextBoxFocused:Connect(update),
		UserInputService.TextBoxFocusReleased:Connect(function()
			isKeyDown = UserInputService:IsKeyDown(Enum.KeyCode.Escape)
				or UserInputService:IsGamepadButtonDown(Enum.UserInputType.Gamepad1, Enum.KeyCode.ButtonB)
			update() -- inferred equivalent call
		end),
		UserInputService.InputEnded:Connect(function(input)
			if isKeyDown and (input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.ButtonB) then
				isKeyDown = false
				update() -- inferred equivalent call
			end
		end),
	}
	buildLibraryBack.Parent = CoreGui
	return {
		setChatOpen = function(chatOpen: boolean)
			currentChatOpen = chatOpen
			update() -- inferred equivalent call
		end,
		unbind = function()
			for _, connection in connections do
				connection:Disconnect()
			end
			buildLibraryBack:Destroy()
		end,
	}
end

return bindLibraryBackInput