local CorePackages = game:GetService("CorePackages")

local React = require(CorePackages.Packages.React)
local UIBlox = require(CorePackages.Packages.UIBlox)
local useStyle = UIBlox.Core.Style.useStyle

local withLocalization = require(CorePackages.Workspace.Packages.Localization).withLocalization
local Package = script.Parent.Parent.Parent
local FTUXSlideshowData = require(Package.Resources.FTUXSlideshowData)
local Button = require(Package.Components.Slideshow.Button)

local PlatformEnum = require(Package.Enums.PlatformEnum)

local function EndItem(data)
	local style = useStyle()

	local theme = style.Theme
	local font = style.Font

	local ftuxSlideshowData = FTUXSlideshowData[data.platform]

	return withLocalization({ footerText = "CoreScripts.VRFTUX.Label.Footer" })(function(p)
		return data.currentIndex ~= #ftuxSlideshowData and React.createElement(Button, {
			platform = data.platform,
			currentIndex = data.currentIndex,
			increaseCurrentIndex = data.increaseCurrentIndex,
		}) or React.createElement(UIBlox.App.Text.StyledTextLabel, {
			text = p.footerText,
			fontStyle = font.CaptionHeader,
			colorStyle = theme.TextEmphasis,
			textXAlignment = Enum.TextXAlignment.Center,
			textYAlignment = Enum.TextYAlignment.Center,
			size = UDim2.new(1, 0, 1, 0),
			layoutOrder = 2,
		})
	end)
end

return EndItem