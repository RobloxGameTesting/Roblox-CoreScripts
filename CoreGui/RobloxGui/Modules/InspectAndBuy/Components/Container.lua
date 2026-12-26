local CorePackages = game:GetService("CorePackages")
local GuiService = game:GetService("GuiService")
local Package = script.Parent.Parent
local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local InitialView = require(Package.Components.InitialView)
local AssetDetails = require(Package.Components.AssetDetails)
local CloseButton = require(Package.Components.CloseButton)
local Overlay = require(Package.Components.Overlay)
local NoInventoryNotice = require(Package.Components.NoInventoryNotice)
local Colors = require(Package.Colors)
local Constants = require(Package.Constants)

local Signals = require(CorePackages.Packages.Signals)
local Display = require(CorePackages.Workspace.Packages.Display)

local CoreGui = game:GetService("CoreGui")
local Modules = CoreGui.RobloxGui.Modules
local Theme = require(Modules.Settings.Theme)
local TopBarConstants = require(Modules.TopBar.Constants)

local InspectAndBuyContext = require(Package.Components.InspectAndBuyContext)

local Container = Roact.PureComponent:extend("Container")

function Container:init()
	self.frameRef = Roact.createRef()
	self.lastSavedSelectedCoreGui = nil
	self.disposeUiScaleEffect = Signals.createEffect(function(p)
		local displayStore = Display.GetDisplayStore(p)
		self:setState({ UiScale = displayStore.getUIScale(p) })
	end)
end

function Container:didMount()
	local gamepadEnabled = self.props.gamepadEnabled

	self.selectedCoreObjectChangedSignal = GuiService:GetPropertyChangedSignal("SelectedCoreObject"):Connect(function()
		if self.props.visible and GuiService.SelectedCoreObject then
			self.lastSavedSelectedCoreGui = GuiService.SelectedCoreObject
		end
	end)

	if gamepadEnabled then
		GuiService:AddSelectionParent("InspectMenu", self.frameRef.current)
	end
end

function Container:didUpdate(p)
	local visible = self.props.visible
	local gamepadEnabled = self.props.gamepadEnabled

	if visible and gamepadEnabled and self.frameRef.current then
		GuiService:RemoveSelectionGroup("InspectMenu")
		GuiService:AddSelectionParent("InspectMenu", self.frameRef.current)
		if self.lastSavedSelectedCoreGui then
			GuiService.SelectedCoreObject = self.lastSavedSelectedCoreGui
		end
	elseif not ((gamepadEnabled or not p.gamepadEnabled) and visible) then
		GuiService:RemoveSelectionGroup("InspectMenu")
	end

	if visible and not p.visible then
		GuiService.SelectedCoreObject = self.lastSavedSelectedCoreGui
	end
end

function Container:willUnmount()
	self.selectedCoreObjectChangedSignal:disconnect()
	GuiService:RemoveSelectionGroup("InspectMenu")
	GuiService.SelectedCoreObject = nil
	if self.disposeUiScaleEffect then
		self.disposeUiScaleEffect()
	end
end

function Container:render()
	local view = self.props.view
	local localPlayerModel = self.props.localPlayerModel
	local visible = self.props.visible
	local result = Theme.UseInspectAndBuyPanel()
	local product = TopBarConstants.TopBarHeight * self.state.UiScale
	local product2 = TopBarConstants.ScreenSideOffset * self.state.UiScale

	return Roact.createElement(InspectAndBuyContext.Consumer, {
		render = function(byView)
			local entry = byView[view]
			local size = entry.ContainerSize(self.state.UiScale)
			local position = entry.ContainerPosition(self.state.UiScale)

			return Roact.createElement("ImageButton", {
				Size = UDim2.new(
					1,
					if result then product2 * -2 else 0,
					1,
					if result then Theme.DefaultCornerRadius.Offset else product
				),
				Position = UDim2.new(
					0,
					if result then product2 else 0,
					0,
					if result then 0 else -product
				),
				BackgroundColor3 = entry.ContainerBackgroundColor,
				BackgroundTransparency = entry.ContainerBackgroundTransparency,
				Visible = visible,
				Selectable = false,
				AutoButtonColor = false,
				AutoLocalize = false,
				[Roact.Event.Activated] = function()
					if view == Constants.View.Wide then
						GuiService:CloseInspectMenu()
					end
				end,
			}, {
				UICorner = if result
					then Roact.createElement("UICorner", {
						CornerRadius = Theme.DefaultCornerRadius,
					})
					else nil,

				Overlay = Roact.createElement(Overlay),
				MainContainer = Roact.createElement("ImageButton", {
					AnchorPoint = entry.ContainerAnchorPoint,
					Size = size,
					Position = position,
					BackgroundColor3 = Colors.Carbon,
					BorderSizePixel = 0,
					Active = true,
					AutoButtonColor = false,
					Selectable = false,
					[Roact.Ref] = self.frameRef,
				}, {
					AspectRatioConstraint = entry.UseContainerAspectRatio
						and Roact.createElement("UIAspectRatioConstraint", {
							AspectRatio = entry.ContainerAspectRatio,
						}),
					CloseButton = Roact.createElement(CloseButton),
					InitialView = Roact.createElement(InitialView),
					AssetDetails = Roact.createElement(AssetDetails, {
						localPlayerModel = localPlayerModel,
					}),
					NoInventoryNotice = Roact.createElement(NoInventoryNotice),
				}),
			})
		end,
	})
end

return RoactRodux.UNSTABLE_connect2(function(data, _)
	return {
		view = data.view,
		visible = data.visible,
		gamepadEnabled = data.gamepadEnabled,
	}
end)(Container)