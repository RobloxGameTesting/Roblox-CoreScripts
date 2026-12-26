local CorePackages = game:GetService("CorePackages")
local GuiService = game:GetService("GuiService")
local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local Package = script.Parent.Parent
local SetDetailsInformation = require(Package.Actions.SetDetailsInformation)
local SetTryingOnInfo = require(Package.Actions.SetTryingOnInfo)

local InspectAndBuyContext = require(Package.Components.InspectAndBuyContext)
local CoreGui = game:GetService("CoreGui")
local Modules = CoreGui.RobloxGui.Modules
local Theme = require(Modules.Settings.Theme)

local CloseButton = Roact.PureComponent:extend("CloseButton")

function CloseButton:render()
	local view = self.props.view
	local viewingDetails = self.props.detailsInformation.viewingDetails
	local closeDetails = self.props.closeDetails
	local setTryingOnInfo = self.props.setTryingOnInfo

	return Roact.createElement(InspectAndBuyContext.Consumer, {
		render = function(byView)
			local entry = byView[view]
			local udim = UDim2.new(0, 0, 0, 0)
			local v = 26
			if Theme.UseInspectAndBuyPanel() then
				v = 18
				udim = UDim2.new(0, entry.BorderPaddingSize, 0, 0)
			end
			return Roact.createElement("ImageButton", {
				Size = UDim2.new(0, v, 0, v),
				Position = entry.CloseButtonPosition + udim,
				BackgroundTransparency = 1,
				Selectable = false,
				Image = viewingDetails and "rbxasset://textures/ui/InspectMenu/caret_tail_left.png"
					or "rbxasset://textures/ui/InspectMenu/x.png",

				ZIndex = 2,
				[Roact.Event.Activated] = function()
					if viewingDetails then
						closeDetails()
						setTryingOnInfo(false, nil)
					else
						GuiService:CloseInspectMenu()
					end
				end,
			})
		end,
	})
end

return RoactRodux.UNSTABLE_connect2(function(p, _)
	return {
		view = p.view,
		detailsInformation = p.detailsInformation,
	}
end, function(callback)
	return {
		closeDetails = function()
			callback(SetDetailsInformation(false, nil))
		end,
		setTryingOnInfo = function(a, b)
			callback(SetTryingOnInfo(a, b))
		end,
	}
end)(CloseButton)