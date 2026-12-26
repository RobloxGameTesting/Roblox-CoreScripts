local CorePackages = game:GetService("CorePackages")
local Packages = CorePackages.Packages
local React = require(Packages.React)

local UIBlox = require(Packages.UIBlox)
local Images = UIBlox.App.ImageSet.Images
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel

local useCameraOn = require(script.Parent.Parent.Hooks.useCameraOn)

local udim = UDim2.fromScale(1, 1)

local function CameraStatusIcon(props)
	local cameraOn = useCameraOn()

	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
	}, {
		Icon = React.createElement(ImageSetLabel, {
			BackgroundTransparency = 1,
			Image = cameraOn and Images["icons/controls/video"] or Images["icons/controls/videoOff"],
			Size = props.iconSize or udim,
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			ImageTransparency = props.transparency or 0,
		}),
	})
end

return CameraStatusIcon