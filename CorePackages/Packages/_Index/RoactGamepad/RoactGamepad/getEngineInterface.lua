local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local functions = {}

function functions.getGamepadConnected(p)
	return UserInputService:GetGamepadConnected(p)
end

function functions.getGamepadState(p)
	return UserInputService:GetGamepadState(p)
end

function functions.getNavigationGamepads()
	return UserInputService:GetNavigationGamepads()
end

function functions.getSelection()
	return GuiService.SelectedCoreObject
end

function functions.setSelection(selectedCoreObject)
	GuiService.SelectedCoreObject = selectedCoreObject
end

function functions.subscribeToSelectionChanged(p)
	return GuiService:GetPropertyChangedSignal("SelectedCoreObject"):Connect(p)
end

function functions.subscribeToRenderStepped(onRenderStepped)
	return RunService.RenderStepped:Connect(onRenderStepped)
end

function functions.subscribeToGamepadConnected(onGamepadConnected)
	return UserInputService.GamepadConnected:Connect(onGamepadConnected)
end

function functions.subscribeToGamepadDisconnected(onGamepadDisconnected)
	return UserInputService.GamepadDisconnected:Connect(onGamepadDisconnected)
end

function functions.subscribeToInputBegan(onInputBegan)
	return UserInputService.InputBegan:Connect(onInputBegan)
end

function functions.subscribeToInputEnded(onInputEnded)
	return UserInputService.InputEnded:Connect(onInputEnded)
end

local v = {}

function v.getSelection()
	return GuiService.SelectedObject
end

function v.setSelection(selectedObject)
	GuiService.SelectedObject = selectedObject
end

function v.subscribeToSelectionChanged(p)
	return GuiService:GetPropertyChangedSignal("SelectedObject"):Connect(p)
end

v.getGamepadConnected = functions.getGamepadConnected
v.getGamepadState = functions.getGamepadState
v.getNavigationGamepads = functions.getNavigationGamepads
v.subscribeToRenderStepped = functions.subscribeToRenderStepped
v.subscribeToGamepadConnected = functions.subscribeToGamepadConnected
v.subscribeToGamepadDisconnected = functions.subscribeToGamepadDisconnected
v.subscribeToInputBegan = functions.subscribeToInputBegan
v.subscribeToInputEnded = functions.subscribeToInputEnded

return function(instance)
	if instance:IsDescendantOf(CoreGui) then
		return functions
	end
	local playerGui = instance:FindFirstAncestorWhichIsA("PlayerGui")
	if playerGui == nil then
		error("Gamepad navigation not supported. Must be a child of CoreGui or a PlayerGui")
	end

	return v
end