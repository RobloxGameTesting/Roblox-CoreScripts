local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent

local Roact = require(parent5.Roact)
local t = require(parent5.t)
local Foundation = require(parent5.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local withStyle = require(parent4.Core.Style.withStyle)

local TileBanner = Roact.PureComponent:extend("TileBanner")

TileBanner.validateProps = t.strictInterface({ bannerText = t.string })

function TileBanner:render()
	local bannerText = self.props.bannerText

	return withStyle(function(p)
		local font = p.Font
		local theme = p.Theme

		local yOffset = 6 + font.CaptionBody.RelativeSize * font.BaseSize

		return Roact.createElement("Frame", {
			BackgroundColor3 = theme.SystemPrimaryDefault.Color,
			BackgroundTransparency = theme.SystemPrimaryDefault.Transparency,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, yOffset),
		}, {
			TextLabel = Roact.createElement("TextLabel", {
				BackgroundTransparency = 1,
				FontFace = normalizeFontFace(font.CaptionBody.Font),
				TextSize = font.CaptionBody.RelativeSize * font.BaseSize,
				Text = bannerText,
				TextColor3 = theme.SystemPrimaryContent.Color,
				TextTransparency = theme.SystemPrimaryContent.Transparency,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Center,
				Size = UDim2.new(1, 0, 1, 0),
			}),
		})
	end)
end

return TileBanner