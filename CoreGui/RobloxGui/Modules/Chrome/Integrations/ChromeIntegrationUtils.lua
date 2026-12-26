local CorePackages = game:GetService("CorePackages")
local GuiService = game:GetService("GuiService")
local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local UserInputService = game:GetService("UserInputService")

local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagEnableConsoleExpControls = SharedFlags.FFlagEnableConsoleExpControls

function dismissRobloxMenuAndRun(callback)
	if FFlagEnableConsoleExpControls and UserInputService.GamepadEnabled then
		GuiService.SelectedCoreObject = nil
	end

	local SettingsHub = require(RobloxGui.Modules.Settings.SettingsHub)
	if GuiService.MenuIsOpen then
		local endTime = tick() + 3
		local menuClosedConnection
		menuClosedConnection = GuiService.MenuClosed:Connect(function()
			if menuClosedConnection then
				menuClosedConnection:Disconnect()
				menuClosedConnection = nil
			end
			if tick() < endTime then
				callback(true)
			end
		end)
		SettingsHub:SetVisibility(false)
		return
	end
	callback(false)
end

return { dismissRobloxMenuAndRun = dismissRobloxMenuAndRun }