local CorePackages = game:GetService("CorePackages")
local React = require(CorePackages.Packages.React)

local UIBlox = require(CorePackages.Packages.UIBlox)
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local IconSize = UIBlox.App.Constant.IconSize
local Images = UIBlox.App.ImageSet.Images

local presenceType = {
	Offline = "OFFLINE",
	Online = "ONLINE",
	InGame = "IN_GAME",
	InStudio = "IN_STUDIO",
}

local guiObjects = {
	[presenceType.Online] = {
		Image = "component_assets/circle_16",
		Color = Color3.fromRGB(0, 180, 109),
		Size = UDim2.new(0, 12, 0, 12),
	},
	[presenceType.InGame] = { Image = "icons/menu/games_small" },
	[presenceType.InStudio] = { Image = "icons/logo/studiologo_small" },
}

local function GetIcon(key: string)
	local guiObject = guiObjects[key]
	if not guiObject then
		return
	end
	return React.createElement(ImageSetLabel, {
		Image = Images[guiObject.Image],
		BackgroundTransparency = 1,
		ImageColor3 = guiObject.Color,
		Size = guiObject.Size or UDim2.new(0, IconSize.Small, 0, IconSize.Small),
	})
end

return {
	PresenceType = presenceType,
	GetIcon = GetIcon,
}