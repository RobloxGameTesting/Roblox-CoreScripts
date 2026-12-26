local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:FindFirstChild("RobloxGui")
local Modules = RobloxGui:FindFirstChild("Modules")
local Shell = Modules:FindFirstChild("Shell")
local GetFFlagXboxFixPrimaryNavABEvents = require(Shell.Flags.GetFFlagXboxFixPrimaryNavABEvents)

local function contentHistory()
	local functions = {}

	local currentSelectedContent

	function functions:setLastSelectedContent(lastSelectedContent)
		currentSelectedContent = lastSelectedContent
	end

	function functions:getLastContentName()
		local success, result = pcall(function()
			if GetFFlagXboxFixPrimaryNavABEvents() then
				return currentSelectedContent:GetId()
			end
			return currentSelectedContent:GetName()
		end)

		if success then
			return result
		end
	end

	return functions
end

return contentHistory()