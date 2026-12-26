local GuiService = game:GetService("GuiService")

return function(): Instance?
	return GuiService:FindFirstChildWhichIsA("ScreenshotHud")
end