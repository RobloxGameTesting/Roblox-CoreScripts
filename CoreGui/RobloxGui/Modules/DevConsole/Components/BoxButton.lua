local CorePackages = game:GetService("CorePackages")
local React = require(CorePackages.Packages.React)
local Roact = require(CorePackages.Packages.Roact)

local Constants = require(script.Parent.Parent.Constants)
local MainWindowHeader = Constants.Font.MainWindowHeader
local mainWindowHeader = Constants.DefaultFontSize.MainWindowHeader
local Text = Constants.Color.Text
local UnselectedGray = Constants.Color.UnselectedGray
local InactiveBox = Constants.Color.InactiveBox

local function BoxButton(props)
	local text = props.text
	local size = props.size
	local pos = props.pos
	local _onClicked = props.onClicked
	local v = typeof(props.enabled) ~= "boolean" or props.enabled

	local callback = React.useCallback(function()
		props.onClicked(props.text)
	end, { props.onClicked, props.text })

	return Roact.createElement("TextButton", {
		Text = text,
		TextSize = mainWindowHeader,
		TextColor3 = Text,
		Font = MainWindowHeader,
		Size = size,
		Position = pos,
		AutoButtonColor = v,
		BackgroundColor3 = if v then UnselectedGray else InactiveBox,
		Active = v,
		BackgroundTransparency = 0,

		[Roact.Event.Activated] = callback,
	})
end

return BoxButton