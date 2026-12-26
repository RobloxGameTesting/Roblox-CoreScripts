local Package = script.Parent.Parent
local Foundation = require(Package.Foundation)

local React = require(Package.React)

local FoundationProvider = Foundation.FoundationProvider
local Theme = Foundation.Enums.Theme
local Device = Foundation.Enums.Device

local function StoryMiddleware(props)
	return function(props2)
		local theme = Theme[props2.theme]
		return React.createElement("Frame", {
			AutomaticSize = Enum.AutomaticSize.Y,
			Size = UDim2.fromScale(1, 0),
			BackgroundTransparency = 1,
		}, {
			UIPadding = React.createElement("UIPadding", {
				PaddingTop = UDim.new(0, 10),
				PaddingBottom = UDim.new(0, 10),
				PaddingLeft = UDim.new(0, 10),
				PaddingRight = UDim.new(0, 10),
			}),
			FoundationContext = React.createElement(FoundationProvider, {
				theme = theme,
				device = Device[props2.platform],
				preferences = props2.settings,
			}, {
				Child = React.createElement(props, props2),
			}),
		})
	end
end

return StoryMiddleware