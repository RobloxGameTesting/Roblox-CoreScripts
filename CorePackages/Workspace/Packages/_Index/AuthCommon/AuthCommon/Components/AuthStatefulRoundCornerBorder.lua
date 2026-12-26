local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local Roact = require(parent.Roact)

local UIBlox = require(parent.UIBlox)
local withStyle = UIBlox.Style.withStyle

local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local GetImageData = require(parent.RobloxAppAssets).GetImageData

local borderState = {
	Hover = "Hover",
	Focused = "Focused",
	Error = "Error",
	Default = "Default",
}

local AuthStatefulRoundCornerBorder = Roact.PureComponent:extend("AuthStatefulRoundCornerBorder")

AuthStatefulRoundCornerBorder.defaultProps = { borderState = borderState.Default }

function AuthStatefulRoundCornerBorder:render()
	return withStyle(function(p)
		local size = self.props.size
		local propsBorderState = self.props.borderState
		local layoutOrder = self.props.layoutOrder

		local children = self.props[Roact.Children] or {}

		local imageColor = p.Theme.UIDefault.Color
		local imageTransparency = p.Theme.UIDefault.Transparency

		if propsBorderState == borderState.Focused then
			imageColor = p.Theme.IconEmphasis.Color
			imageTransparency = p.Theme.IconEmphasis.Transparency
		elseif propsBorderState == borderState.Hover then
			imageColor = p.Theme.IconDefault.Color
			imageTransparency = p.Theme.IconDefault.Transparency
		elseif propsBorderState == borderState.Error then
			imageColor = p.Theme.Alert.Color
			imageTransparency = p.Theme.Alert.Transparency
		end

		if self.props.borderColorOverride ~= nil then
			imageColor = self.props.borderColorOverride
		end
		if self.props.borderTransparencyOverride ~= nil then
			imageTransparency = self.props.borderTransparencyOverride
		end

		return Roact.createElement("Frame", {
			Size = size,
			LayoutOrder = layoutOrder,
			BackgroundTransparency = 1,
			ClipsDescendants = true,
		}, {
			Boundary = Roact.createElement(ImageSetLabel, {
				ZIndex = 2,
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(9, 9, 9, 9),
				Image = GetImageData("LuaApp/buttons/buttonStroke") or "LuaApp/buttons/buttonStroke",
				ImageColor3 = imageColor,
				ImageTransparency = imageTransparency,
			}),
			ContentWrapper = Roact.createElement("Frame", {
				ZIndex = 1,
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
			}, children),
		})
	end)
end

AuthStatefulRoundCornerBorder.BorderState = borderState

return AuthStatefulRoundCornerBorder