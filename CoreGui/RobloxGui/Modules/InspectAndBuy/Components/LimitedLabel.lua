local CorePackages = game:GetService("CorePackages")
local parent = script.Parent.Parent
local AppFonts = require(CorePackages.Workspace.Packages.Style).AppFonts
local UIBlox = require(CorePackages.Packages.UIBlox)
local Images = UIBlox.App.ImageSet.Images
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local Roact = require(CorePackages.Packages.Roact)

local LimitedLabel = Roact.PureComponent:extend("LimitedLabel")

local GetFFlagIBEnableCollectiblesSystemSupport = require(parent.Flags.GetFFlagIBEnableCollectiblesSystemSupport)

function LimitedLabel:render()
	local frameSize = self.props.frameSize
	local framePosition = self.props.framePosition
	local imageSize = self.props.imageSize
	local imagePosition = self.props.imagePosition
	local textSize = self.props.textSize
	local textPosition = self.props.textPosition
	local text = self.props.text

	local iconsstatusitemlimited = Images["icons/status/item/limited"]

	return Roact.createElement("Frame", {
		Size = frameSize,
		BorderSizePixel = 0,
		LayoutOrder = 3,
		Position = framePosition,
		BackgroundColor3 = Color3.fromRGB(120, 120, 120),
	}, {
		Corner = Roact.createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
		CollectiblesIcon = Roact.createElement(ImageSetLabel, {
			Position = imagePosition,
			Size = imageSize,
			BackgroundTransparency = 1,
			ZIndex = 2,
			Visible = true,
			Image = iconsstatusitemlimited,
		}),
		CollectiblesText = if GetFFlagIBEnableCollectiblesSystemSupport() and not text
			then nil
			else Roact.createElement("TextLabel", {
				Position = textPosition,
				Size = textSize,
				BackgroundTransparency = 1,
				Text = text,
				Font = AppFonts.default:getDefault(),
				TextXAlignment = Enum.TextXAlignment.Left,
				TextSize = 12,
				TextColor3 = Color3.new(1, 1, 1),
			}),
	})
end

return LimitedLabel