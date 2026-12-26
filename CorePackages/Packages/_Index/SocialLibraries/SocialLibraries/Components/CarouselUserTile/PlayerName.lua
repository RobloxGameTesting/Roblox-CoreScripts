local SocialLibraries = script:FindFirstAncestor("SocialLibraries")
local dependencies = require(SocialLibraries.dependencies)
local Roact = dependencies.Roact
local llama = dependencies.llama

local UIBlox = dependencies.UIBlox
local StyledTextLabel = UIBlox.App.Text.StyledTextLabel
local Style = UIBlox.Style

local StyleTypes = require(script.Parent.StyleTypes)
local Constants = require(script.Parent.Constants)

local v = { width = Constants.TILE_SIZE }

local function PlayerName(player)
	local joined = llama.Dictionary.join(v, player)

	return Style.withStyle(function(p)
		local theme = p.Theme
		local font = p.Font
		local yOffset = font.BaseSize * font.CaptionHeader.RelativeSize

		return Roact.createElement(StyledTextLabel, {
			layoutOrder = joined.layoutOrder,
			text = joined.name,
			fontStyle = font.CaptionHeader,
			colorStyle = theme.TextEmphasis,
			size = UDim2.fromOffset(joined.width, yOffset),
			textTruncate = Enum.TextTruncate.AtEnd,
			textXAlignment = Enum.TextXAlignment.Left,
			textYAlignment = Enum.TextYAlignment.Center,
			lineHeight = 1,
			fluidSizing = false,
			richText = false,
		})
	end)
end

return PlayerName