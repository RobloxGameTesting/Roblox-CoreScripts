local foundation = game:GetService("CorePackages").Packages._Index.Foundation.Foundation

local Wrappers = require(foundation.Utility.Wrappers)

local GuiService = Wrappers.Services.GuiService

local function getHardwareSafeAreaInsets()
	local insetArea = GuiService:GetInsetArea(Enum.ScreenInsets.DeviceSafeInsets)
	local guiServiceInsetArea = GuiService:GetInsetArea(Enum.ScreenInsets.None)

	return {
		left = insetArea.Min.X - guiServiceInsetArea.Min.X,
		top = insetArea.Min.Y - guiServiceInsetArea.Min.Y,
		right = guiServiceInsetArea.Max.X - insetArea.Max.X,
		bottom = guiServiceInsetArea.Max.Y - insetArea.Max.Y,
	}
end

return getHardwareSafeAreaInsets