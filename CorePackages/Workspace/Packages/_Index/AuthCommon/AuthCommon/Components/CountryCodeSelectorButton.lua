local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local Roact = require(parent.Roact)
local AppFonts = require(parent.Style).AppFonts

local Colors = require(parent.Style).Colors
local White = Colors.White
local Gray2 = Colors.Gray2

local CountryCodeSelectorButton = Roact.PureComponent:extend("CountryCodeSelectorButton")
local Text = require(parent.AppCommonLib).Text

function CountryCodeSelectorButton:init()
	function self.selectionCallback()
		if self.props.ListButtonProps.SelectionCallback then
			self.props.ListButtonProps.SelectionCallback(self.props.Data)
		end
	end
end

function CountryCodeSelectorButton:render()
	local localizedName = self.props.Data.localizedName or ""
	local text = "+" .. (self.props.Data.prefix or "")
	local textSize = self.props.ListButtonProps.TextSize

	local textWidth = Text.GetTextWidth(text, AppFonts.default:getDefault(), textSize)

	return Roact.createElement("TextButton", {
		Size = self.props.Size,
		BackgroundTransparency = 1,
		LayoutOrder = self.props.LayoutOrder,
		Text = "",
		[Roact.Event.Activated] = self.selectionCallback,
	}, {
		CountryName = Roact.createElement("TextLabel", {
			Size = UDim2.new(1, -textWidth, 1, 0),
			Text = localizedName,
			BackgroundTransparency = 1,
			Font = AppFonts.default:getDefault(),
			TextColor3 = White,
			TextSize = textSize,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}),
		CountryPrefix = Roact.createElement("TextLabel", {
			Size = UDim2.new(1, 0, 1, 0),
			Text = text,
			BackgroundTransparency = 1,
			Font = AppFonts.default:getDefault(),
			TextColor3 = Gray2,
			TextSize = textSize,
			TextXAlignment = Enum.TextXAlignment.Right,
		}),
	})
end

return CountryCodeSelectorButton