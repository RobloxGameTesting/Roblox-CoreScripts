local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Roact = require(parent.Roact)
local UIBlox = require(parent.UIBlox)
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local Images = UIBlox.App.ImageSet.Images

local Checkbox = Roact.PureComponent:extend("Checkbox")
Checkbox.defaultProps = { activated = false }

function Checkbox:render()
	return UIBlox.Style.withStyle(function(p)
		return Roact.createElement("Frame", {
			Size = UDim2.new(0, 64, 1, 0),
			BackgroundTransparency = 1,
		}, {
			layout = Roact.createElement("UIListLayout", {
				VerticalAlignment = Enum.VerticalAlignment.Center,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
			}),

			image = Roact.createElement(ImageSetLabel, {
				Size = UDim2.new(0, 20, 0, 20),
				BackgroundTransparency = 1,
				Image = if self.props.activated then Images["squircles/fill"] else Images["squircles/hollow"],
				ImageColor3 =
					if self.props.activated then p.Tokens.Color.System.Emphasis.Color3 else p.Theme.IconEmphasis.Color,
				ImageTransparency = if self.props.activated then 0 else p.Theme.IconEmphasis.Transparency,
			}, {
				FillImage = if self.props.activated
					then Roact.createElement(ImageSetLabel, {
						BackgroundTransparency = 1,
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.new(0.5, 0, 0.5, 0),
						Size = UDim2.fromOffset(16, 16),
						Image = Images["icons/status/success_small"],
					})
					else nil,
			}),
		})
	end)
end

return Checkbox