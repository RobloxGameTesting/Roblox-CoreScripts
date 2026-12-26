local CorePackages = game:GetService("CorePackages")

local React = require(CorePackages.Packages.React)
local UIBlox = require(CorePackages.Packages.UIBlox)
local useStyle = UIBlox.Core.Style.useStyle

local withLocalization = require(CorePackages.Workspace.Packages.Localization).withLocalization
local Package = script.Parent.Parent.Parent
local FTUXSlideshowData = require(Package.Resources.FTUXSlideshowData)

local PlatformEnum = require(Package.Enums.PlatformEnum)

local function Title(p)
	local style = useStyle()

	local theme = style.Theme
	local font = style.Font

	local ftuxSlideshowData = FTUXSlideshowData[p.platform]
	local title = ftuxSlideshowData[p.currentIndex].title

	return withLocalization({ titleText = title })(function(p)
		return React.createElement(UIBlox.App.Text.StyledTextLabel, {
			text = p.titleText,
			fontStyle = font.SubHeader1,
			colorStyle = theme.TextEmphasis,
			textXAlignment = Enum.TextXAlignment.Left,
			size = UDim2.new(1, 0, 0.031, 0),
			layoutOrder = 1,
		})
	end)
end

return Title