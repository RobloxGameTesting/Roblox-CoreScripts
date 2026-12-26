local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)

local font = Font.new("rbxasset://fonts/families/BuilderMono.json", Enum.FontWeight.Regular)

local function colorToHex(p): string -- 3 equivalent calls inferred from this helper
	return `#{p.Color3:ToHex()}`
end

local function typographyToTextStyles(p, p2)
	local font = p.Font
	local state = {
		textSize = p.FontSize,
		color = colorToHex(p2), -- inferred equivalent call
		transparency = p2.Transparency,
	}
	if typeof(font) == "EnumItem" then
		state.font = font
	elseif typeof(font) == "Font" then
		state.fontFace = font
	elseif typeof(font) == "table" then
		state.fontFace = Font.new(font.Family, font.Weight, font.Style)
	end

	return state
end

local function getTextSize(bodyMedium) -- 1 equivalent call inferred from this helper
	return bodyMedium.FontSize
end

local function getLineHeight(bodyMedium) -- 1 equivalent call inferred from this helper
	return bodyMedium.LineHeight
end

local function getColor3(surface_300) -- 1 equivalent call inferred from this helper
	return surface_300.Color3
end

local function getTransparency(p) -- 2 equivalent calls inferred from this helper
	return p.Transparency
end

local function getSize(p: number): number
	return p
end

local function getMarkdownRendererProps(data, p)
	local typography = data.Typography
	local content = data.Color.Content
	local surface = data.DarkMode.Surface

	return {
		textStyles = typographyToTextStyles(typography.BodyMedium, p),
		headerStyles = {
			typographyToTextStyles(typography.HeadingLarge, content.Emphasis),
			typographyToTextStyles(typography.HeadingMedium, content.Emphasis),
			typographyToTextStyles(typography.HeadingSmall, content.Emphasis),
			typographyToTextStyles(typography.TitleLarge, content.Emphasis),
			typographyToTextStyles(typography.TitleMedium, content.Emphasis),
			typographyToTextStyles(typography.TitleMedium, content.Emphasis),
		},
		codeStyles = {
			fontFace = font,
			textSize = getTextSize(typography.BodyMedium), -- inferred equivalent call
			lineHeight = getLineHeight(typography.BodyMedium), -- inferred equivalent call
			color = colorToHex(content.Emphasis), -- inferred equivalent call
			transparency = getTransparency(content.Emphasis), -- inferred equivalent call
		},
		codeBackgroundStyles = {
			backgroundColor3 = getColor3(surface.Surface_300), -- inferred equivalent call
			backgroundTransparency = getTransparency(surface.Surface_300), -- inferred equivalent call
		},
		linkStyles = { linkColor = colorToHex(content.Link) }, -- inferred equivalent call
		imageStyles = {
			size = UDim2.fromOffset(data.Size.Size_400, data.Size.Size_400),
		},
	}
end

return getMarkdownRendererProps