local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local Roact = require(parent.Roact)
local Foundation = require(parent.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local GetTextSize = require(parent.Style).GetTextSize

local Colors = require(parent.Style).Colors
local White = Colors.White
local Gray2 = Colors.Gray2
local _CountryCodeSelectorButton = Roact.PureComponent:extend("CountryCodeSelectorButton")
local GetFFlagCountryCodeBoldPrefixEnabled = require(AuthCommon.Flags.GetFFlagCountryCodeBoldPrefixEnabled)
local useStyle = require(parent.UIBlox).Core.Style.useStyle
local Types = require(AuthCommon.Common.Types)

local function CountryCodeSelectorButton(props)
	local localizedName = props.CountryCode.localizedName or ""
	local text = "+" .. (props.CountryCode.prefix or "")
	local textSize = props.ListButtonProps.TextSize
	local boldPrefixEnabled = GetFFlagCountryCodeBoldPrefixEnabled() and props.BoldPrefixEnabled
	local tokens = Foundation.Hooks.useTokens()

	local x = GetTextSize(text, textSize, tokens.Typography.BodySmall.Font, Vector2.new(10000, 10000)).X
	local text2 = string.format("%s (%s)", localizedName, text)
	local size = props.Size
	local layoutOrder = props.LayoutOrder
	local selectionCallback = props.ListButtonProps.SelectionCallback or function(_) end
	local style = useStyle()

	local children
	if boldPrefixEnabled then
		children = {
			FullText = Roact.createElement("TextLabel", {
				Size = UDim2.new(1, 0, 1, 0),
				Text = text2,
				BackgroundTransparency = 1,
				FontFace = normalizeFontFace(tokens.Typography.BodySmall.Font),
				TextColor3 = style.Tokens.Color.Shift.Shift_400.Color3,
				TextSize = textSize,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
			}),
		}
	else
		children = {
			CountryName = Roact.createElement("TextLabel", {
				Size = UDim2.new(1, -x, 1, 0),
				Text = localizedName,
				BackgroundTransparency = 1,
				FontFace = normalizeFontFace(tokens.Typography.BodySmall.Font),
				TextColor3 = White,
				TextSize = textSize,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
			}),

			CountryPrefix = Roact.createElement("TextLabel", {
				Size = UDim2.new(1, 0, 1, 0),
				Text = text,
				BackgroundTransparency = 1,
				FontFace = normalizeFontFace(tokens.Typography.BodySmall.Font),
				TextColor3 = Gray2,
				TextSize = textSize,
				TextXAlignment = Enum.TextXAlignment.Right,
				TextTruncate = Enum.TextTruncate.AtEnd,
			}),
		}
	end

	return Roact.createElement("TextButton", {
		Size = size,
		BackgroundTransparency = 1,
		LayoutOrder = layoutOrder,
		Text = "",
		[Roact.Event.Activated] = function()
			selectionCallback(props.CountryCode)
		end,
	}, children)
end

return CountryCodeSelectorButton