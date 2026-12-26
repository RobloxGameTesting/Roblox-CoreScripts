-- 1 of 1 functions is the same as in FocusNavigation 2.2.0 (Roblox/focus-navigation, MIT) and takes its names from there

local function isValidFocusTarget(maybeInstance)
	if not maybeInstance then
		return false, "`nil` value provided to isValidFocusTarget"
	end

	if not maybeInstance:IsA("GuiBase2d") then
		return
			false,
			string.format("provided Instance is of class %s, which is not a GuiBase2d", maybeInstance.ClassName)
	end
	if not maybeInstance:FindFirstAncestorWhichIsA("LayerCollector") then
		return false, "provided Instance is not a descendant of a LayerCollector like a ScreenGui or SurfaceGui"
	end
	if not maybeInstance:FindFirstAncestorWhichIsA("BasePlayerGui") then
		return false, "provided Instance is not a descendant of a BasePlayerGui like PlayerGui or CoreGui"
	end

	return true
end

return isValidFocusTarget