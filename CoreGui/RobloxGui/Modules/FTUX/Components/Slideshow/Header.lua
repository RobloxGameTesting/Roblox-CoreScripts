local CorePackages = game:GetService("CorePackages")

local React = require(CorePackages.Packages.React)
local UIBlox = require(CorePackages.Packages.UIBlox)
local useStyle = UIBlox.Core.Style.useStyle

local withLocalization = require(CorePackages.Workspace.Packages.Localization).withLocalization
local Package = script.Parent.Parent.Parent
local FTUXConstants = require(Package.Resources.FTUXConstants)

local PlatformEnum = require(Package.Enums.PlatformEnum)

local function Header(p)
	local style = useStyle()

	local theme = style.Theme
	local font = style.Font
	local panelConstants = FTUXConstants[p.platform].PanelConstants

	local color = theme.BackgroundContrast.Color

	local HEADER_HEIGHT_RATIO = panelConstants.HEADER_HEIGHT_RATIO
	local xScale = panelConstants.CONTENT_PADDING / panelConstants.SLIDESHOW_FRAME_WIDTH
	local xScale2 = 1 - 2 * xScale

	return withLocalization({ headerText = "CoreScripts.VRFTUX.Heading.Header" })(function(p)
		return React.createElement("Frame", {
			BackgroundColor3 = color,
			BackgroundTransparency = 0,
			Size = UDim2.new(1, 0, HEADER_HEIGHT_RATIO, 0),
			LayoutOrder = 1,
		}, {
			UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(0.26, 0) }),
			HeaderFrame = React.createElement("Frame", {
				Size = UDim2.new(1, 0, 1, 0),
				Position = UDim2.new(0, 0, 0, 0),
				BackgroundTransparency = 1,
			}, {
				Box = React.createElement("Frame", {
					Size = UDim2.new(xScale2, 0, 1, 0),
					Position = UDim2.new(xScale, 0, 0, 0),
					BackgroundTransparency = 1,
				}, {
					HeaderText = React.createElement(UIBlox.App.Text.StyledTextLabel, {
						text = p.headerText,
						fontStyle = font.Header1,
						colorStyle = theme.TextEmphasis,
						textXAlignment = Enum.TextXAlignment.Left,
						size = UDim2.new(1, 0, 1, 0),
						fluidSizing = true,
						automaticSize = Enum.AutomaticSize.XY,
					}),
				}),
			}),
		})
	end)
end

return Header