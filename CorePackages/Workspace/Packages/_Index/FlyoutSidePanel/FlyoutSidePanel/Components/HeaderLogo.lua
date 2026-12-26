local FlyoutSidePanel = script:FindFirstAncestor("FlyoutSidePanel")
local parent = FlyoutSidePanel.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local Images = require(parent.FoundationImages).Images

local FFlagThemeAssetsFromTokens = require(parent.SharedFlags).FFlagThemeAssetsFromTokens

local themeName = if FFlagThemeAssetsFromTokens then nil else Foundation.Enums.ThemeName
local Constants = if FFlagThemeAssetsFromTokens then nil else require(script.Parent.Parent.Constants)
local text = if FFlagThemeAssetsFromTokens then nil else "icons/logo/letterform"
local text2 = if FFlagThemeAssetsFromTokens then nil else "icons/logo/letterform_classic"
local v = if FFlagThemeAssetsFromTokens then nil else 30
local v2 = if FFlagThemeAssetsFromTokens then nil else Images[text2].ImageRectSize.X / Images[text2].ImageRectSize.Y

local function HeaderLogo()
	local tokens = useTokens()

	if FFlagThemeAssetsFromTokens then
		local wordmark = tokens.Assets.Wordmark
		local image = Images[wordmark.Image]

		if image and image.ImageRectSize then
			local imageRectSize = image.ImageRectSize

			return React.createElement(Foundation.Image, {
				AnchorPoint = Vector2.zero,
				LayoutOrder = 2,
				tag = "size-full-full",
				Image = wordmark.Image,
				imageStyle = if wordmark.Tinted then tokens.Color.Content.Emphasis else nil,
				ScaleType = Enum.ScaleType.Fit,
				Size = UDim2.fromOffset(wordmark.Height * imageRectSize.X / imageRectSize.Y, wordmark.Height),
				testId = "--core-ui-flyout-header-logo",
			})
		end

		return nil
	end

	local name = tokens.Config.Theme.Name
	local flag = name == themeName.Classic
	local text3 = if flag then text2 else text
	local image = if flag then Images[text3] else nil
	local size_500 = tokens.Size.Size_500

	local vector2
	if flag then
		vector2 = Vector2.new(
			v * tokens.Config.UI.Scale * v2,
			v * tokens.Config.UI.Scale
		)
	else
		vector2 = Vector2.new(size_500 * Constants.ROBLOX_LOGO_ASPECT_RATIO, size_500)
	end

	return React.createElement(React.Fragment, nil, {
		TitleOrRobloxLogoFrame = React.createElement(Foundation.Image, {
			AnchorPoint = Vector2.zero,
			LayoutOrder = 2,
			tag = "size-full-full",
			Image = if image then image.Image else text3,
			imageRect = if image
				then {
					offset = image.ImageRectOffset,
					size = image.ImageRectSize,
				}
				else nil,

			imageStyle = if flag then nil else tokens.Color.Content.Emphasis,
			ScaleType = Enum.ScaleType.Fit,
			Size = UDim2.fromOffset(vector2.X, vector2.Y),
			testId = "--core-ui-flyout-header-logo",
		}),
	})
end

return HeaderLogo