local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")

local parent = script.Parent.Parent
local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local Colors = require(parent.Colors)

local AvatarHeadShot = Roact.PureComponent:extend("AvatarHeadShot")

local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local Modules = RobloxGui:WaitForChild("Modules")

local LegacyThumbnailUrls = require(Modules.Common.LegacyThumbnailUrls)

local Headshot = LegacyThumbnailUrls.Headshot

function AvatarHeadShot:render()
	local playerId = self.props.playerId

	local image
	if playerId and playerId ~= "" then
		image = Headshot:format(playerId, 48, 48)
	end

	if not image then
		return nil
	end

	return Roact.createElement("ImageLabel", {
		Size = UDim2.new(0, 48, 0, 48),
		BackgroundColor3 = Colors.GrayBackground,
		BorderSizePixel = 0,
		Image = image,
		LayoutOrder = 1,
	}, {
		MaskFrame = Roact.createElement("ImageLabel", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Image = "rbxasset://textures/ui/LuaApp/graphic/gr-avatar mask-90x90.png",
			ImageColor3 = Colors.Carbon,
		}),
	})
end

return RoactRodux.UNSTABLE_connect2(function(p, _)
	return { playerId = p.playerId }
end)(AvatarHeadShot)