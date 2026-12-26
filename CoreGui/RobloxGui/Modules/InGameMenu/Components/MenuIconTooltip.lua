local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")

local Signals = require(CorePackages.Packages.Signals)
local Display = require(CorePackages.Workspace.Packages.Display)

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local RoactRodux = InGameMenuDependencies.RoactRodux
local t = InGameMenuDependencies.t
local UIBlox = InGameMenuDependencies.UIBlox

local Package = script.Parent.Parent
local withLocalization = require(Package.Localization.withLocalization)
local SetMenuIconTooltipOpen = require(Package.Actions.SetMenuIconTooltipOpen)
local Constants = require(Package.Parent.TopBar.Constants)
local Tooltip = UIBlox.App.Dialog.Tooltip

local MenuIconTooltip = Roact.PureComponent:extend("MenuIconTooltip")

MenuIconTooltip.validateProps = t.strictInterface({
	isTooltipOpen = t.boolean,
	onDismiss = t.callback,
})

function MenuIconTooltip:init()
	self.disposeUiScaleEffect = Signals.createEffect(function(p)
		local displayStore = Display.GetDisplayStore(p)
		self:setState({ UiScale = displayStore.getUIScale(p) })
	end)
end

function MenuIconTooltip:render()
	return withLocalization({ bodyText = "CoreScripts.InGameMenu.EducationalPopup.MenuIconTooltip" })(function(p)
		local product = Constants.TopBarHeight * self.state.UiScale
		local x = Constants.ScreenSideOffset * self.state.UiScale
		local vector2 = Vector2.new(x, product - 32)
		return self.props.isTooltipOpen and Roact.createElement(Roact.Portal, { target = CoreGui }, {
			TooltipScreenGui = Roact.createElement("ScreenGui", {
				IgnoreGuiInset = true,
				ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			}, {
				Tooltip = Roact.createElement(Tooltip, {
					triggerPosition = vector2,
					triggerSize = Vector2.new(32, 32),
					bodyText = p.bodyText,
					onDismiss = self.props.onDismiss,
					forceClickTriggerPoint = true,
				}),
			}),
		})
	end)
end

function MenuIconTooltip:willUnmount()
	if self.disposeUiScaleEffect then
		self.disposeUiScaleEffect()
	end
end

return RoactRodux.UNSTABLE_connect2(function(p, _)
	return { isTooltipOpen = p.nativeClosePrompt.menuIconTooltipOpen }
end, function(callback)
	return {
		onDismiss = function()
			callback(SetMenuIconTooltipOpen(false))
		end,
	}
end)(MenuIconTooltip)