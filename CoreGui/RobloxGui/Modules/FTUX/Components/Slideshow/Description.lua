local CorePackages = game:GetService("CorePackages")

local React = require(CorePackages.Packages.React)
local UIBlox = require(CorePackages.Packages.UIBlox)
local useStyle = UIBlox.Core.Style.useStyle

local Package = script.Parent.Parent.Parent
local FTUXSlideshowData = require(Package.Resources.FTUXSlideshowData)
local LuauPolyfill = require(CorePackages.Packages.LuauPolyfill)
local PlatformEnum = require(Package.Enums.PlatformEnum)
local withLocalization = require(CorePackages.Workspace.Packages.Localization).withLocalization

local function Description(p)
	local style = useStyle()

	local theme = style.Theme
	local font = style.Font

	local ftuxSlideshowData = FTUXSlideshowData[p.platform]
	local text = ftuxSlideshowData[p.currentIndex].text

	return withLocalization(text)(function(texts)
		return React.createElement(
			"Frame",
			{
				Size = UDim2.new(1, 0, 0.4, 0),
				Position = UDim2.new(0, 0, 0, 0),
				LayoutOrder = 2,
				BackgroundTransparency = 1,
			},
			React.createElement("UIListLayout", {
				Padding = UDim.new(0, 0),
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			LuauPolyfill.Array.map(text, function(_, layoutOrder)
				return (React.createElement(UIBlox.App.Text.StyledTextLabel, {
					text = texts[layoutOrder],
					fontStyle = font.CaptionBody,
					colorStyle = theme.TextDefault,
					textXAlignment = Enum.TextXAlignment.Left,
					size = UDim2.new(1, 0, 1 / #text, 0),
					layoutOrder = layoutOrder,
				}))
			end)
		)
	end)
end

return Description