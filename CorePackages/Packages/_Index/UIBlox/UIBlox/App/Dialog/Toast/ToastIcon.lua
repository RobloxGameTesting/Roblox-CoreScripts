local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent

local Roact = require(parent5.Roact)
local Cryo = require(parent5.Cryo)
local t = require(parent5.t)

local ImageSetComponent = require(parent4.Core.ImageSet.ImageSetComponent)
local validateColorInfo = require(parent4.Core.Style.Validator.validateColorInfo)
local withStyle = require(parent4.Core.Style.withStyle)

local ToastIcon = Roact.PureComponent:extend("ToastIcon")

ToastIcon.validateProps = t.interface({
	Image = t.union(t.table, t.string, t.callback),
	Size = t.UDim2,

	AnchorPoint = t.optional(t.Vector2),

	colorStyle = t.optional(validateColorInfo),
	LayoutOrder = t.optional(t.integer),
	Position = t.optional(t.UDim2),
})

ToastIcon.defaultProps = { BackgroundTransparency = 1 }

function ToastIcon:render()
	return withStyle(function(p)
		local theme = p.Theme

		local v = self.props.colorStyle
		if v == nil then
			v = theme.IconEmphasis
		end

		local color = v.Color
		local transparency = v.Transparency

		local joined = Cryo.Dictionary.join(self.props, {
			colorStyle = Cryo.None,
			ImageColor3 = color,
			ImageTransparency = transparency,
		})

		return Roact.createElement(ImageSetComponent.Label, joined)
	end)
end

return ToastIcon