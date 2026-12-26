local SquadsCore = script:FindFirstAncestor("SquadsCore")
local parent = SquadsCore.Parent

local Cryo = require(parent.Cryo)

local SquadPrompt = require(script.Parent.SquadPrompt)

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector

local useTokens = Foundation.Hooks.useTokens

function SquadOverlay()
	local tokens = useTokens()
	local screenSize, setScreenSize = React.useState(Vector2.new(0, 0))

	local result = useSelector(function(p)
		return p.Squad.SquadPrompt.arguments
	end)

	return React.createElement("ScreenGui", {
		Enabled = true,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 12,
		[React.Change.AbsoluteSize] = function(guiObject)
			setScreenSize(guiObject.AbsoluteSize)
		end,
	}, {
		Overlay = React.createElement("TextButton", {
			AutoButtonColor = false,
			BackgroundColor3 = tokens.Color.Extended.Black.Black_70.Color3,
			BackgroundTransparency = tokens.Color.Extended.Black.Black_70.Transparency,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 1, 0),
			Text = "",
		}),
		SquadPrompt = React.createElement(SquadPrompt, Cryo.Dictionary.join(result, { screenSize = screenSize })),
	})
end

return SquadOverlay