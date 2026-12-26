local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")
local RunService = game:GetService("RunService")
local VRService = game:GetService("VRService")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local t = InGameMenuDependencies.t

local InGameMenu = script:FindFirstAncestor("InGameMenu")
local Constants = require(InGameMenu.Resources.Constants)

local BlurredModalPortal = Roact.PureComponent:extend("BlurredModalPortal")

BlurredModalPortal.validateProps = t.strictInterface({
	Enabled = t.boolean,
	[Roact.Children] = t.optional(t.table),
})

function BlurredModalPortal:render()
	return Roact.createElement(Roact.Portal, { target = CoreGui }, {
		InGameMenuModalBlur = Roact.createElement("ScreenGui", {
			OnTopOfCoreBlur = true,
			Enabled = self.props.Enabled,
			IgnoreGuiInset = true,
			DisplayOrder = Constants.DisplayOrder.BlurredModalPortal,
		}, self.props[Roact.Children]),
	})
end

function BlurredModalPortal:didUpdate(p)
	if VRService.VREnabled then
		return
	end

	local enabled = p.Enabled
	local propsEnabled = self.props.Enabled

	if enabled ~= propsEnabled then
		RunService:SetRobloxGuiFocused(propsEnabled)
	end
end

return BlurredModalPortal