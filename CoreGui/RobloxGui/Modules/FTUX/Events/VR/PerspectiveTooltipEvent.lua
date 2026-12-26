local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")
local EventType = require(script.Parent.Parent.EventType)
local Roact = require(CorePackages.Packages.Roact)
local VRFTUXToolTips = require(script.Parent.Parent.Parent.Components.Tooltips.VRFTUXToolTips)

local renderWithCoreScriptsStyleProvider = require(script.Parent.Parent.Parent.Parent.Common.renderWithCoreScriptsStyleProvider)

local PerspectiveTooltipEvent = { Name = "PerspectiveTooltipEvent" }

local tree

function PerspectiveTooltipEvent.StartEvent()
	local element = Roact.createElement(VRFTUXToolTips, {
		tooltipButtons = {
			{
				Text = "Press",
				Controller = Enum.UserCFrame.RightHand,
				ButtonKeycode = Enum.KeyCode.ButtonR3,
			},
		},
	})

	local result = renderWithCoreScriptsStyleProvider({ element })

	tree = Roact.mount(result, CoreGui:FindFirstChild("FTUXMenu"), "PerspectiveTooltip")
end

function PerspectiveTooltipEvent.StopEvent()
	if tree then
		Roact.unmount(tree)
	end
end

return PerspectiveTooltipEvent