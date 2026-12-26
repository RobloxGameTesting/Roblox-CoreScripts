local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent

local React = require(parent2.React)
local UIBlox = require(parent2.UIBlox)
local GetTextSize = require(parent2.Style).GetTextSize

local Button = UIBlox.App.Button.Button
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local useStyle = UIBlox.Core.Style.useStyle

local function MenuButton(props)
	local style = useStyle()

	local font = style.Tokens.Typography.TitleLarge.Font
	local product = style.Font.BaseSize * style.Font.Header2.RelativeSize

	local xOffset = React.useMemo(function()
		if props.buttonWidth then
			return props.buttonWidth
		end

		local x = GetTextSize(props.text, product, font, Vector2.new(10000, 10000)).X
		return x + 24
	end, { props.text, font, product, props.buttonWidth })

	local udim
	if props.buttonHeight then
		udim = UDim2.fromOffset(xOffset, props.buttonHeight)
	else
		udim = UDim2.new(0, xOffset, 1, 0)
	end

	return React.createElement("Frame", {
		AnchorPoint = props.AnchorPoint,
		BackgroundTransparency = 1,
		LayoutOrder = props.LayoutOrder,
		Position = props.Position,
		Size = udim,
	}, {
		ShowMoreButton = React.createElement(Button, {
			buttonType = ButtonType.Secondary,
			onActivated = props.onActivated,
			size = UDim2.fromScale(1, 1),
			text = props.text,
		}),
	})
end

return MenuButton