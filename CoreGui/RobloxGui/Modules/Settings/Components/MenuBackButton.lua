local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local Roact = require(CorePackages.Packages.Roact)
local UIBlox = require(CorePackages.Packages.UIBlox)
local t = require(CorePackages.Packages.t)
local Images = UIBlox.App.ImageSet.Images
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel

local Foundation = require(CorePackages.Packages.Foundation)

local FFlagCoreUiMigrateUIBloxToFoundation = require(CorePackages.Workspace.Packages.SharedFlags).FFlagCoreUiMigrateUIBloxToFoundation
local FFlagResponsiveUnitsDeprecateTenFoot = require(CorePackages.Workspace.Packages.SharedFlags).FFlagResponsiveUnitsDeprecateTenFoot
local ExternalEventConnection = require(CorePackages.Workspace.Packages.RoactUtils).ExternalEventConnection

local Utility = require(RobloxGui.Modules.Settings.Utility)
local BackButtonController = require(RobloxGui.Modules.Settings.BackButtonController)

local MenuBackButton = Roact.PureComponent:extend("MenuBackButton")
local v = require(RobloxGui.Modules.TenFootInterface):IsEnabled() and not FFlagResponsiveUnitsDeprecateTenFoot
local Theme = require(RobloxGui.Modules.Settings.Theme)

MenuBackButton.validateProps = t.strictInterface({
	HubBar = t.instanceOf("ImageLabel"),
	backEnabled = t.boolean,
	BackBarRef = t.optional(t.table),
	LayoutOrder = t.optional(t.integer),
})

MenuBackButton.defaultProps = {
	backEnabled = BackButtonController.hasReturnUniverse(),
}

function MenuBackButton:init()
	self:setState({
		text = BackButtonController.getMenuText(),
	})
	self.sizeBinding, self.updateSizeBinding = Roact.createBinding(nil)
	self.sizeConstraintBinding, self.updateSizeConstraintBinding = Roact.createBinding(nil)
	self.visibleBinding, self.updateVisibleBinding = Roact.createBinding(nil)
	self.buttonHeightBinding, self.updateButtonHeightBinding = Roact.createBinding(nil)
	self.textSizeBinding, self.updateTextSizeBinding = Roact.createBinding(nil)
	self.textSizeConstraintBinding, self.updateTextSizeConstraintBinding = Roact.createBinding(nil)

	self.textLabelRef = Roact.createRef()
end

function MenuBackButton:didMount()
	self.updateSizeBinding(self.props.HubBar.Size)
	self.updateVisibleBinding(self.props.HubBar.Visible)
	self:updateViewport()
end

function MenuBackButton:didUpdate(p)
	if self.props.HubBar ~= p.HubBar then
		self.updateSizeBinding(self.props.HubBar.Size)
		self.updateVisibleBinding(self.props.HubBar.Visible)
	end
end

function MenuBackButton:updateViewport()
	local textSize = Theme.textSize(24)
	if Utility:IsSmallTouchScreen() then
		textSize = Theme.textSize(18)
	elseif v then
		textSize = Theme.textSize(36)
	end

	self.updateTextSizeConstraintBinding(textSize)

	local isPortrait = Utility:IsPortrait()
	local buttonHeight = if v then 120 else Theme.LargeButtonHeight
	if isPortrait or Utility:IsSmallTouchScreen() then
		buttonHeight = Theme.ButtonHeight
		textSize = isPortrait and Theme.textSize(16) or Theme.textSize(24)
	end
	self.updateTextSizeBinding(textSize)
	self.updateButtonHeightBinding(buttonHeight)

	if self.textLabelRef:getValue() and self.props.BackBarRef:getValue() then
		local dx = self.textLabelRef:getValue().AbsolutePosition.X - self.props.BackBarRef:getValue().AbsolutePosition.X
		self.updateSizeConstraintBinding(
			Vector2.new(self.props.BackBarRef:getValue().AbsoluteSize.X - dx, math.huge)
		)
	end
end

function MenuBackButton:render()
	return Roact.createElement("Frame", {
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0, 0),
		Position = UDim2.new(0, 0, 0, 0),
		LayoutOrder = self.props.LayoutOrder,
		Visible = Roact.joinBindings({ self.state.text, self.visibleBinding }):map(function(list)
			return self.props.backEnabled and list[1] ~= nil and list[2]
		end),
		Size = Roact.joinBindings({ self.sizeBinding, self.buttonHeightBinding }):map(function(list): UDim2
			local item = list[1]
			local item2 = list[2]
			if item and item2 then
				return UDim2.new(
					UDim.new(item.X.Scale * 0.5, item.X.Offset * 0.5),
					UDim.new(0, item2 + 6)
				)
			end
			return UDim2.new()
		end),

		[Roact.Ref] = self.props.BackBarRef,
	}, {
		SizeConnection = Roact.createElement(ExternalEventConnection, {
			event = self.props.HubBar:GetPropertyChangedSignal("Size"),
			callback = function()
				self.updateSizeBinding(self.props.HubBar.Size)
			end,
		}),
		VisibleConnection = Roact.createElement(ExternalEventConnection, {
			event = self.props.HubBar:GetPropertyChangedSignal("Visible"),
			callback = function()
				self.updateVisibleBinding(self.props.HubBar.Visible)
			end,
		}),
		ViewportSizeChangedConnection = Roact.createElement(ExternalEventConnection, {
			event = workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"),
			callback = function()
				self:updateViewport()
			end,
		}),
		UIPadding = Roact.createElement("UIPadding", {
			PaddingBottom = UDim.new(0, 6),
			PaddingTop = UDim.new(0, 10),
		}),
		ImageButton = Roact.createElement("ImageButton", {
			Image = "",
			BorderSizePixel = 0,
			BackgroundColor3 = Theme.color("DefaultButton"),
			BackgroundTransparency = Theme.transparency("DefaultButton", 1),
			Position = UDim2.new(0, 0, 0, 0),
			Size = self.buttonHeightBinding:map(function(yOffset): UDim2
				if yOffset then
					return UDim2.new(0, 0, 0, yOffset)
				end
				return UDim2.new()
			end),

			AutomaticSize = Enum.AutomaticSize.X,
			ScaleType = Enum.ScaleType.Stretch,
			SliceCenter = Rect.new(8, 6, 46, 44),
			[Roact.Event.MouseEnter] = function(guiObject)
				guiObject.BackgroundColor3 = Theme.color("DefaultButtonHover")
				guiObject.BackgroundTransparency = Theme.transparency("DefaultButtonHover")
			end,
			[Roact.Event.MouseLeave] = function(guiObject)
				guiObject.BackgroundColor3 = Theme.color("DefaultButton")
				guiObject.BackgroundTransparency = Theme.transparency("DefaultButton")
			end,
			[Roact.Event.Activated] = function(_)
				BackButtonController.initiateBackButtonTeleport(Enum.AdTeleportMethod.InGameMenuBackButton)
			end,
		}, {
			UICorner = Roact.createElement("UICorner", { CornerRadius = Theme.DefaultCornerRadius }),
			UIStroke = Roact.createElement("UIStroke", {
				Color = Theme.color("DefaultButtonStroke"),
				Transparency = Theme.transparency("DefaultButtonStroke"),
				Thickness = Theme.DefaultStokeThickness,
			}),
			Frame = Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 1, 0),
				Position = UDim2.new(0, 4, 0, 0),
				BorderSizePixel = 0,
				BackgroundTransparency = 1,
			}, {
				UIPadding = Roact.createElement("UIPadding", { PaddingRight = UDim.new(0, 12) }),
				Container = Roact.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Left,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
				}),
				ImageLabel = if FFlagCoreUiMigrateUIBloxToFoundation
					then Roact.createElement(Foundation.Icon, {
						name = "icons/actions/cycleLeft",
						size = Foundation.Enums.IconSize.Large,
						LayoutOrder = 1,
					})
					else Roact.createElement(ImageSetLabel, {
						Image = Images["icons/actions/cycleLeft"],
						Size = UDim2.new(1, 0, 0.75, 0),
						BorderSizePixel = 0,
						BackgroundTransparency = 1,
						LayoutOrder = 1,
					}, {
						UIAspectRatioConstraint = Roact.createElement("UIAspectRatioConstraint", {}),
					}),
				TextLabel = Roact.createElement("TextLabel", {
					Text = self.state.text,
					Size = UDim2.new(0, 0, 1, 0),
					AutomaticSize = Enum.AutomaticSize.X,
					BorderSizePixel = 0,
					BackgroundTransparency = 1,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextYAlignment = Enum.TextYAlignment.Center,
					Font = Theme.font(Enum.Font.SourceSansBold, "Bold"),
					TextSize = self.textSizeBinding,
					TextScaled = true,
					TextWrapped = true,
					LayoutOrder = 2,
					[Roact.Ref] = self.textLabelRef,
				}, {
					UITextSizeConstraint = Roact.createElement("UITextSizeConstraint", {
						MaxTextSize = self.textSizeConstraintBinding,
					}),
					UISizeConstraint = Roact.createElement("UISizeConstraint", {
						MaxSize = self.sizeConstraintBinding,
					}),
				}),
			}),
		}),
	})
end

return MenuBackButton