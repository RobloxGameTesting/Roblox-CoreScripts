local CorePackages = game:GetService("CorePackages")
local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local UIBlox = InGameMenuDependencies.UIBlox
local t = InGameMenuDependencies.t

local Package = script.Parent.Parent

local withFoundationOrUIBloxStyle = require(CorePackages.Workspace.Packages.CoreGuiCommon).withFoundationOrUIBloxStyle

local Assets = require(Package.Resources.Assets)
local divideTransparency = require(Package.Utility.divideTransparency)

local ThemedButton = require(script.Parent.ThemedButton)
local ThemedTextLabel = require(script.Parent.ThemedTextLabel)
local Divider = require(script.Parent.Divider)
local BarOnTopScrollingFrame = require(script.Parent.BarOnTopScrollingFrame)
local FocusHandler = require(script.Parent.Connection.FocusHandler)

local withLocalization = require(Package.Localization.withLocalization)

local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel

local DropDownSelection = Roact.PureComponent:extend("DropDownSelection")

DropDownSelection.validateProps = t.intersection(
	t.strictInterface({
		Size = t.UDim2,
		Position = t.optional(t.UDim2),
		LayoutOrder = t.optional(t.integer),

		placeHolderText = t.optional(t.string),
		selectedIndex = t.numberMin(0),
		selections = t.array(t.string),
		localize = t.boolean,
		enabled = t.boolean,
		truncate = t.optional(t.boolean),
		selectionChanged = t.callback,
		canOpen = t.optional(t.boolean),
		canCaptureFocus = t.optional(t.boolean),
		selectionParentName = t.optional(t.string),
		ButtonRef = t.optional(t.table),
	}),
	function(p)
		if p.selectedIndex > #p.selections then
			return false, "selectedIndex must not be greater than the number of selections"
		end

		return true
	end
)

DropDownSelection.defaultProps = { canOpen = true }

function DropDownSelection:init()
	self.rootRef = Roact.createRef()
	self.firstOptionRef = Roact.createRef()
	self.openDropDownButtonRef = self.props.ButtonRef or Roact.createRef()

	self.state = {
		isOpen = false,
		dropDownItemHeight = 10,
		absolutePositionX = 0,
		absolutePositionY = 0,
		screenSizeX = 0,
		screenSizeY = 0,
	}

	self.ancestryConnection = nil
	self.sizeConnection = nil
end

function DropDownSelection.getDerivedStateFromProps(props)
	if not props.canOpen then
		return { isOpen = false }
	end

	return nil
end

function DropDownSelection:renderDropDownList(p, dict)
	local children = {
		Layout = Roact.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	}
	for selectedIndex, selection in ipairs(self.props.selections) do
		local text = selection
		if self.props.localize then
			text = dict[selectedIndex]
		end

		local xOffset = -25

		if self.props.truncate and selectedIndex == 1 then
			xOffset = -48
		end

		children["button" .. selectedIndex] = Roact.createElement(ThemedButton, {
			Size = UDim2.new(1, 0, 0, self.state.dropDownItemHeight - 1),
			LayoutOrder = selectedIndex * 2,
			onActivated = function()
				self:setState({ isOpen = false })
				self.props.selectionChanged(selectedIndex)
			end,
			normalThemeKey = "BackgroundUIDefault",
			hoverThemeKey = "BackgroundOnHover",
			ButtonRef = selectedIndex == 1 and self.firstOptionRef or nil,
			imageProps = Assets.Images.WhiteSquare,

			renderChildren = function(_, flag, flag2)
				local v = flag and p.Theme.IconOnHover or p.Theme.IconDefault
				local color = v.Color
				local imageTransparency = divideTransparency(v.Transparency, if flag2 then 2 else 1)

				return {
					SelectedIcon = Roact.createElement(ImageSetLabel, {
						BackgroundTransparency = 1,
						AnchorPoint = Vector2.new(1, 0.5),
						Size = UDim2.new(0, 15, 0, 12),
						Position = UDim2.new(1, -25, 0.5, 0),
						Image = Assets.Images.SelectedCheck,
						ImageColor3 = color,
						ImageTransparency = imageTransparency,
						Visible = self.props.selectedIndex == selectedIndex,
					}),

					TextLabel = Roact.createElement(ThemedTextLabel, {
						fontKey = "Header2",
						themeKey = "TextEmphasis",

						Position = UDim2.new(0, 25, 0, 0),
						Size = UDim2.new(1, xOffset, 1, 0),
						Text = text,
						TextTruncate = if self.props.truncate then Enum.TextTruncate.AtEnd else Enum.TextTruncate.None,
						TextXAlignment = Enum.TextXAlignment.Left,
					}),
				}
			end,
		})

		if selectedIndex < #self.props.selections then
			children["divider" .. selectedIndex] = Roact.createElement(Divider, {
				LayoutOrder = selectedIndex * 2 + 1,
			})
		end
	end
	return children
end

function DropDownSelection:renderFocusHandler()
	return self.props.selectionParentName and Roact.createElement(FocusHandler, {
		isFocused = self.props.canOpen and self.state.isOpen,

		didFocus = function()
			ContextActionService:BindCoreAction(
				"settings_dropdown_close_action",
				function(_, userInputState)
					if userInputState == Enum.UserInputState.End then
						self:setState({ isOpen = false })
						return Enum.ContextActionResult.Sink
					end
					return Enum.ContextActionResult.Pass
				end,
				false,
				Enum.KeyCode.ButtonB
			)

			if self.props.canCaptureFocus then
				GuiService:RemoveSelectionGroup(self.props.selectionParentName)
				GuiService:AddSelectionParent(self.props.selectionParentName, self.rootRef.current)
				GuiService.SelectedCoreObject = self.firstOptionRef.current
			end
		end,

		didBlur = function()
			ContextActionService:UnbindCoreAction("settings_dropdown_close_action")
			GuiService:RemoveSelectionGroup(self.props.selectionParentName)

			if self.props.canOpen and not self.state.isOpen and self.props.canCaptureFocus then
				GuiService.SelectedCoreObject = self.openDropDownButtonRef.current
			end
		end,
	}) or nil
end

function DropDownSelection:render()
	return withFoundationOrUIBloxStyle(function(p)
		return {
			Theme = {
				BackgroundUIDefault = {
					Color = p.Color.Surface.Surface_300.Color3,
					Transparency = p.Color.Surface.Surface_300.Transparency,
				},
				IconDefault = {
					Color = p.Color.Content.Default.Color3,
					Transparency = p.Color.Content.Default.Transparency,
				},
				IconOnHover = {
					Color = p.Color.Content.Emphasis.Color3,
					Transparency = p.Color.Content.Emphasis.Transparency,
				},
			},
		}
	end, function(p)
		return withLocalization(self.props.localize and self.props.selections or {})(function(dict)
			local text = self.props.placeHolderText
			if self.props.selectedIndex > 0 then
				if self.props.localize then
					text = dict[self.props.selectedIndex]
				else
					text = self.props.selections[self.props.selectedIndex]
				end
			end

			local size = Assets.Images.Shadow.Size
			local v = math.min(#self.props.selections, 7.5) * 44
			local children = self:renderDropDownList(p, dict)

			return Roact.createElement("Frame", {
				Size = self.props.Size,
				Position = self.props.Position,
				LayoutOrder = self.props.LayoutOrder,
				BackgroundTransparency = 1,

				[Roact.Ref] = self.rootRef,

				[Roact.Change.AbsoluteSize] = function(guiObject)
					self:setState({ dropDownItemHeight = guiObject.AbsoluteSize.Y })
				end,

				[Roact.Change.AbsolutePosition] = function(guiObject)
					self:setState({
						absolutePositionX = guiObject.AbsolutePosition.X,
						absolutePositionY = guiObject.AbsolutePosition.Y,
					})
				end,
			}, {
				OpenDropDownButton = Roact.createElement(ThemedButton, {
					Size = UDim2.new(1, 0, 1, 0),
					Visible = not self.state.isOpen,
					enabled = self.props.enabled,
					onActivated = function()
						self:setState({ isOpen = true })
					end,
					normalThemeKey = "SecondaryDefault",
					hoverThemeKey = "SecondaryOnHover",
					imageProps = Assets.Images.RoundedRectBorder,
					renderChildren = function(textTransparency, flag, flag2)
						local v = flag and p.Theme.IconOnHover or p.Theme.IconDefault
						local color = v.Color
						local imageTransparency = divideTransparency(v.Transparency, if flag2 then 2 else 1)

						return {
							ButtonIcon = Roact.createElement(ImageSetLabel, {
								BackgroundTransparency = 1,
								Size = UDim2.new(0, 36, 0, 36),
								Position = UDim2.new(1, -16, 0.5, 0),
								AnchorPoint = Vector2.new(1, 0.5),
								Image = Assets.Images.ExpandArrow,
								ImageColor3 = color,
								ImageTransparency = imageTransparency,
							}),
							ButtonText = Roact.createElement(ThemedTextLabel, {
								Text = text,
								themeKey = "SecondaryContent",
								fontKey = "Header2",
								Position = UDim2.new(0, 12, 0, 0),
								Size = UDim2.new(1, if self.props.truncate then -48 else -12, 1, 0),
								TextTransparency = textTransparency,
								TextTruncate =
									if self.props.truncate then Enum.TextTruncate.AtEnd else Enum.TextTruncate.None,
								TextXAlignment = Enum.TextXAlignment.Left,
							}),
						}
					end,
					ButtonRef = self.openDropDownButtonRef,
				}),

				CloseDropDownArea = Roact.createElement("TextButton", {
					BackgroundTransparency = 1,
					Text = "",
					Position = UDim2.new(0, -self.state.absolutePositionX, 0, -self.state.absolutePositionY),
					Size = UDim2.new(0, self.state.screenSizeX, 0, self.state.screenSizeY),
					Visible = self.state.isOpen,
					Selectable = false,
					[Roact.Event.Activated] = function()
						self:setState({ isOpen = false })
					end,
					ZIndex = 2,
				}),

				DropDownShadow = Roact.createElement(ImageSetLabel, {
					BackgroundTransparency = 1,
					Image = Assets.Images.Shadow.Image,
					Position = UDim2.new(0, -size, 0, -size),
					Size = UDim2.new(1, size * 2, 0, size * 2 + 8 + v),
					ScaleType = Assets.Images.Shadow.ScaleType,
					SliceCenter = Assets.Images.Shadow.SliceCenter,
					Visible = self.state.isOpen,
					ZIndex = 3,
				}, {
					FocusHandler = self:renderFocusHandler(),
					DropDownBackground = Roact.createElement(ImageSetLabel, {
						BackgroundTransparency = 1,
						Image = Assets.Images.RoundedRect.Image,
						ImageColor3 = p.Theme.BackgroundUIDefault.Color,
						ImageTransparency = p.Theme.BackgroundUIDefault.Transparency,
						ScaleType = Assets.Images.RoundedRect.ScaleType,
						Size = UDim2.new(1, -(size * 2), 1, -(size * 2)),
						Position = UDim2.new(0.5, 0, 0.5, 0),
						AnchorPoint = Vector2.new(0.5, 0.5),
						SliceCenter = Assets.Images.RoundedRect.SliceCenter,
						SliceScale = 0.5,
					}, {
						DropDownList = Roact.createElement(BarOnTopScrollingFrame, {
							Position = UDim2.new(0, 0, 0, 4),
							Size = UDim2.new(1, 0, 1, -8),
							CanvasSize = UDim2.new(1, 0, 0, #self.props.selections * self.state.dropDownItemHeight),
						}, children),
					}),
				}),
			})
		end)
	end)
end

function DropDownSelection:watchLayerCollector(layerCollector)
	self:setState({
		screenSizeX = layerCollector.AbsoluteSize.X,
		screenSizeY = layerCollector.AbsoluteSize.Y,
	})

	self.sizeConnection = layerCollector:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		self:setState({
			screenSizeX = layerCollector.AbsoluteSize.X,
			screenSizeY = layerCollector.AbsoluteSize.Y,
		})
	end)
end

function DropDownSelection:didMount()
	local current = self.rootRef.current
	local layerCollector = current:FindFirstAncestorWhichIsA("LayerCollector")

	if layerCollector == nil then
		self.ancestryConnection = current.AncestryChanged:Connect(function()
			layerCollector = current:FindFirstAncestorWhichIsA("LayerCollector")
			if layerCollector ~= nil then
				self.ancestryConnection:Disconnect()
				self.ancestryConnection = nil
				self:watchLayerCollector(layerCollector)
			end
		end)
	else
		self:watchLayerCollector(layerCollector)
	end
end

function DropDownSelection:didUpdate(p)
	if p.ButtonRef ~= self.props.ButtonRef then
		self.openDropDownButtonRef = self.props.ButtonRef or Roact.createRef()
	end

	if self.state.isOpen and p.canCaptureFocus ~= self.props.canCaptureFocus then
		self:setState({ isOpen = false })
	end
end

function DropDownSelection:willUnmount()
	if self.ancestryConnection then
		self.ancestryConnection:Disconnect()
	end
	if self.sizeConnection then
		self.sizeConnection:Disconnect()
	end
end

return DropDownSelection