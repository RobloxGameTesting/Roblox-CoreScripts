local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")
local EventType = require(script.Parent.Parent.EventType)
local Roact = require(CorePackages.Packages.Roact)
local VRFTUXToolTips = require(script.Parent.Parent.Parent.Components.Tooltips.VRFTUXToolTips)

local renderWithCoreScriptsStyleProvider = require(script.Parent.Parent.Parent.Parent.Common.renderWithCoreScriptsStyleProvider)

local MovementTooltipEvent = { Name = "MovementTooltipEvent" }

local tree

function MovementTooltipEvent.StartEvent()
	local element = Roact.createElement(VRFTUXToolTips, {
		tooltipButtons = {
			{
				Text = "Turn",
				Controller = Enum.UserCFrame.RightHand,
				ButtonKeycode = Enum.KeyCode.ButtonR3,
			},
			{
				Text = "Move",
				Controller = Enum.UserCFrame.LeftHand,
				ButtonKeycode = Enum.KeyCode.ButtonL3,
			},
			{
				Text = "Jump",
				Controller = Enum.UserCFrame.RightHand,
				ButtonKeycode = Enum.KeyCode.ButtonA,
			},
		},
	})

	local result = renderWithCoreScriptsStyleProvider({ element })

	tree = Roact.mount(result, CoreGui:FindFirstChild("FTUXMenu"), "MovementTooltip")
end

function MovementTooltipEvent.StopEvent()
	if tree then
		Roact.unmount(tree)
	end
end

return MovementTooltipEvent