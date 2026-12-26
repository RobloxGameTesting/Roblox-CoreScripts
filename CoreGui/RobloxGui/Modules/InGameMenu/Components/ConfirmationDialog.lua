local CoreGui = game:GetService("CoreGui")
local RunService = game:GetService("RunService")
local CorePackages = game:GetService("CorePackages")
local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local t = InGameMenuDependencies.t

local UIBlox = InGameMenuDependencies.UIBlox
local Button = UIBlox.App.Button.Button
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local GetTextSize = require(CorePackages.Workspace.Packages.Style).GetTextSize
local withFoundationOrUIBloxStyle = require(CorePackages.Workspace.Packages.CoreGuiCommon).withFoundationOrUIBloxStyle

local Package = script.Parent.Parent
local Constants = require(Package.Resources.Constants)
local Assets = require(Package.Resources.Assets)
local FFlagIGMDialogButtonsUseUIBloxButton = require(Package.Flags.FFlagIGMDialogButtonsUseUIBloxButton)

local ThemedTextLabel = require(script.Parent.ThemedTextLabel)

local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel

local FocusHandler = require(script.Parent.Connection.FocusHandler)

local ConfirmationDialog = Roact.PureComponent:extend("ConfirmationDialog")

ConfirmationDialog.validateProps = t.strictInterface({
	bodyText = t.string,
	cancelText = t.string,
	confirmText = t.string,
	titleText = t.string,

	bindReturnToConfirm = t.boolean,

	onCancel = t.callback,
	onConfirm = t.callback,

	blurBackground = t.boolean,

	visible = t.boolean,
	inputType = t.optional(t.string),
})

ConfirmationDialog.defaultProps = {
	bodyText = "This is some body text. It will wrap when needed.",
	cancelText = "Cancel",
	confirmText = "Confirm",
	titleText = "Dialog Title",
	blurBackground = false,
}

function ConfirmationDialog:init()
	self.state = { isRooted = false }

	function self.onAncestryChanged(instance)
		if instance:IsDescendantOf(game) then
			self:setState({ isRooted = true })
		end
	end
	self.confirmButtonRef = Roact.createRef()
	self.buttonContainerRef = Roact.createRef()
end

function ConfirmationDialog:render()
	local props = self.props

	return withFoundationOrUIBloxStyle(function(tokens)
		return {
			Tokens = tokens,
			Theme = {
				Overlay = {
					Color = tokens.Color.Common.Scrim.Color3,
					Transparency = tokens.Color.Common.Scrim.Transparency,
				},
				BackgroundUIDefault = {
					Color = tokens.Color.Surface.Surface_300.Color3,
					Transparency = tokens.Color.Surface.Surface_300.Transparency,
				},
				Divider = {
					Color = tokens.Color.Stroke.Emphasis.Color3,
					Transparency = tokens.Color.Stroke.Emphasis.Transparency,
				},
			},
			Font = {
				BaseSize = 1,
				Body = {
					Font = tokens.Typography.BodyLarge.Font,
					RelativeSize = tokens.Typography.BodyLarge.FontSize,
				},
			},
		}
	end, function(props2)
		local product = props2.Font.Body.RelativeSize * props2.Font.BaseSize
		local bodyText = props.bodyText
		local y = GetTextSize(
			bodyText,
			product,
			props2.Tokens.Typography.BodyLarge.Font,
			Vector2.new(295, math.huge),
			{ addTemporaryPadding = false }
		).Y

		local yOffset = math.max(y, product * 2) + 20 + 20

		return Roact.createElement(Roact.Portal, { target = CoreGui }, {
			InGameMenuConfirmationDialog = Roact.createElement("ScreenGui", {
				DisplayOrder = Constants.DisplayOrder.ConfirmationDialog,
				IgnoreGuiInset = true,
				OnTopOfCoreBlur = props.blurBackground,
				Enabled = props.visible,
				ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			}, {
				Overlay = Roact.createElement("TextButton", {
					AutoButtonColor = false,
					BackgroundColor3 = props2.Theme.Overlay.Color,
					BackgroundTransparency = props2.Theme.Overlay.Transparency,
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 1, 0),
					Text = "",
				}),
				DialogMainFrame = Roact.createElement(ImageSetLabel, {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					Image = Assets.Images.RoundedRect.Image,
					ImageColor3 = props2.Theme.BackgroundUIDefault.Color,
					ImageTransparency = props2.Theme.BackgroundUIDefault.Transparency,
					Position = UDim2.new(0.5, 0, 0.5, 0),
					ScaleType = Assets.Images.RoundedRect.ScaleType,

					Size = UDim2.new(0, 335, 0, yOffset + 49 + 36 + 20),
					SliceCenter = Assets.Images.RoundedRect.SliceCenter,
				}, {
					Padding = Roact.createElement("UIPadding", {
						PaddingBottom = UDim.new(0, 20),
						PaddingLeft = UDim.new(0, 20),
						PaddingRight = UDim.new(0, 20),
					}),
					Layout = Roact.createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Vertical,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						SortOrder = Enum.SortOrder.LayoutOrder,
					}),
					Title = Roact.createElement(ThemedTextLabel, {
						fontKey = "Header1",
						themeKey = "TextEmphasis",
						LayoutOrder = 1,

						Size = UDim2.new(1, 0, 0, 48),
						Text = props.titleText,
					}),
					Divider = Roact.createElement("Frame", {
						BackgroundColor3 = props2.Theme.Divider.Color,
						BackgroundTransparency = props2.Theme.Divider.Transparency,
						BorderSizePixel = 0,
						LayoutOrder = 3,
						Size = UDim2.new(0.8, 0, 0, 1),
					}),
					BodyTextContainer = Roact.createElement("Frame", {
						BackgroundTransparency = 1,
						LayoutOrder = 4,
						Size = UDim2.new(1, 0, 0, yOffset),
					}, {
						BodyText = Roact.createElement(ThemedTextLabel, {
							Size = UDim2.new(1, 0, 1, 0),
							Text = props.bodyText,
							TextWrapped = true,
						}),
					}),
					ButtonContainer = Roact.createElement("Frame", {
						BackgroundTransparency = 1,
						LayoutOrder = 5,
						Size = UDim2.new(1, 0, 0, 36),
						[Roact.Ref] = self.buttonContainerRef,
						[Roact.Event.AncestryChanged] = self.onAncestryChanged,
					}, {
						Layout = Roact.createElement("UIListLayout", {
							FillDirection = Enum.FillDirection.Horizontal,
							HorizontalAlignment = Enum.HorizontalAlignment.Center,
							Padding = UDim.new(0, 10),
							SortOrder = Enum.SortOrder.LayoutOrder,
							VerticalAlignment = Enum.VerticalAlignment.Center,
						}),
						CancelButton = Roact.createElement(Button, {
							buttonType = ButtonType.Secondary,
							layoutOrder = 1,
							size = UDim2.new(0.5, -5, 1, 0),
							text = props.cancelText,
							onActivated = props.onCancel,
							DO_NOT_USE_useUIBloxButton = if FFlagIGMDialogButtonsUseUIBloxButton then true else nil,
						}),
						ConfirmButton = Roact.createElement(Button, {
							buttonType = ButtonType.PrimarySystem,
							layoutOrder = 2,
							size = UDim2.new(0.5, -5, 1, 0),
							text = props.confirmText,
							onActivated = props.onConfirm,
							[Roact.Ref] = self.confirmButtonRef,
							DO_NOT_USE_useUIBloxButton = if FFlagIGMDialogButtonsUseUIBloxButton then true else nil,
						}),
					}),
				}),
			}),
			FocusHandler = Roact.createElement(FocusHandler, {
				isFocused = self.state.isRooted
					and self.props.visible
					and self.props.inputType == Constants.InputType.Gamepad,
				didFocus = function()
					GuiService:RemoveSelectionGroup("InGameMenuModalButtonsSelectionParent")
					GuiService:AddSelectionParent(
						"InGameMenuModalButtonsSelectionParent",
						self.buttonContainerRef:getValue()
					)

					GuiService.SelectedCoreObject = self.confirmButtonRef:getValue()
				end,
			}),
		})
	end)
end

function ConfirmationDialog:updateBlur()
	RunService:SetRobloxGuiFocused(self.props.blurBackground and self.props.visible)
end

function ConfirmationDialog:bindActions()
	local function confirmFunc(_, userInputState, _)
		if userInputState == Enum.UserInputState.Begin then
			self.props.onConfirm()
		end
	end

	if self.props.bindReturnToConfirm then
		ContextActionService:BindCoreAction("InGameMenuModalConfirm", confirmFunc, false, Enum.KeyCode.Return)
	end

	local function cancelFunc(_, userInputState, _)
		if userInputState == Enum.UserInputState.Begin then
			self.props.onCancel()
		end
	end

	ContextActionService:BindCoreAction("InGameMenuModalCancel", cancelFunc, false, Enum.KeyCode.Escape)
end

function ConfirmationDialog:unbindActions()
	ContextActionService:UnbindCoreAction("InGameMenuModalConfirm")
	ContextActionService:UnbindCoreAction("InGameMenuModalCancel")
end

function ConfirmationDialog:didMount()
	self:updateBlur()

	if self.props.visible then
		self:bindActions()
	end
end

function ConfirmationDialog:didUpdate()
	self:updateBlur()

	if self.props.visible then
		self:bindActions()
	else
		self:unbindActions()
	end
end

function ConfirmationDialog:willUnmount()
	if self.props.blurBackground then
		RunService:SetRobloxGuiFocused(false)
	end
	self:unbindActions()
end

return ConfirmationDialog