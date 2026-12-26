-- 2 of 3 functions are the same as in FocusNavigation 2.2.0 (Roblox/focus-navigation, MIT) and take their names from there; others: the main chunk

local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")

local parent = script.Parent.Parent
local FocusNavigationUtils = require(parent.FocusNavigationUtils)

local warn = FocusNavigationUtils.mockableWarn

local types = require(script.Parent.types)

local success, result = pcall(function()
	return GuiService:GetPropertyChangedSignal("SelectedCoreObject")
end)

local canAccessCoreGui, CoreGui = pcall(function()
	return game:GetService("CoreGui")
end)

local functions = {
	Connect = function()
		error("Could not access SelectedCoreObject signal; you may not have the correct permissions")
	end,
}

return {
	CoreGui = {
		getSelection = function()
			return GuiService.SelectedCoreObject
		end,
		setSelection = function(guiObject)
			if _G.__DEV__ and canAccessCoreGui and guiObject ~= nil and not guiObject:IsDescendantOf(CoreGui) then
				warn(
					string.format(
						"Attempting to focus non-CoreGui descendant '%s' from a CoreGui FocusNavigationService instance. Consider creating this FocusNavigationService with `FocusNavigation.EnginInterface.PlayerGui` instead",
						guiObject:GetFullName()
					)
				)
			end

			if guiObject and not guiObject.Selectable then
				GuiService:Select(guiObject)
			else
				GuiService.SelectedCoreObject = guiObject
			end
		end,
		SelectionChanged = if success then result else functions,
		InputBegan = UserInputService.InputBegan,
		InputChanged = UserInputService.InputChanged,
		InputEnded = UserInputService.InputEnded,
		LastInputTypeChanged = UserInputService.LastInputTypeChanged,
	},

	PlayerGui = {
		getSelection = function()
			return GuiService.SelectedObject
		end,
		setSelection = function(guiObject)
			if _G.__DEV__ and canAccessCoreGui and guiObject ~= nil and guiObject:IsDescendantOf(CoreGui) then
				warn(
					string.format(
						"Attempting to focus CoreGui descendant '%s' from a non-CoreGui FocusNavigationService instance.Consider creating this FocusNavigationService with `FocusNavigation.EnginInterface.CoreGui` instead",
						guiObject:GetFullName()
					)
				)
			end

			if guiObject and not guiObject.Selectable then
				GuiService:Select(guiObject)
			else
				GuiService.SelectedObject = guiObject
			end
		end,
		SelectionChanged = GuiService:GetPropertyChangedSignal("SelectedObject"),
		InputBegan = UserInputService.InputBegan,
		InputChanged = UserInputService.InputChanged,
		InputEnded = UserInputService.InputEnded,
		LastInputTypeChanged = UserInputService.LastInputTypeChanged,
	},
}