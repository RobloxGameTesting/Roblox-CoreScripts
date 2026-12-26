local CorePackages = game:GetService("CorePackages")
local RobloxGui = game:GetService("CoreGui").RobloxGui
local Roact = require(CorePackages.Packages.Roact)

local ExternalEventConnection = require(CorePackages.Workspace.Packages.RoactUtils).ExternalEventConnection

local Constants = require(script.Parent.Parent.Constants)
local DropDownEntryHeight = Constants.GeneralFormatting.DropDownEntryHeight
local DropDownArrowHeight = Constants.GeneralFormatting.DropDownArrowHeight
local halfDropDownArrowHeight = DropDownArrowHeight / 2
local DownArrow = Constants.Image.DownArrow

local FullScreenDropDownButton = Roact.Component:extend("FullScreenDropDownButton")

function FullScreenDropDownButton:init()
	function self.startDropDownView()
		self:setState({ selectionScreenExpanded = true })
	end

	function self.noSelection(_, input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch and input.UserInputState == Enum.UserInputState.End
		then
			self:setState({ selectionScreenExpanded = false })
		end
	end

	self.state = {
		selectionScreenExpanded = false,
		guiSizeY = RobloxGui.AbsoluteSize.Y,
	}
end

function FullScreenDropDownButton:render()
	local buttonSize = self.props.buttonSize
	local dropDownList = self.props.dropDownList
	local selectedIndex = self.props.selectedIndex
	local onSelection = self.props.onSelection
	local layoutOrder = self.props.layoutOrder

	local selectionScreenExpanded = self.state.selectionScreenExpanded
	local portalTarget = self.props.portalTarget

	local children = {}
	local yOffset = 16

	if selectionScreenExpanded then
		children.UIListLayout = Roact.createElement("UIListLayout", {
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Top,
			FillDirection = Enum.FillDirection.Vertical,
		})

		if dropDownList then
			for layoutOrder2, text in ipairs(dropDownList) do
				local gray = layoutOrder2 == selectedIndex and Constants.Color.SelectedGray
					or Constants.Color.UnselectedGray

				children[layoutOrder2] = Roact.createElement("TextButton", {
					Text = text,
					Font = Constants.Font.TabBar,
					TextSize = Constants.DefaultFontSize.DropDownTabBar,
					TextColor3 = Constants.Color.Text,
					AutoButtonColor = false,

					Size = UDim2.new(1, 0, 0, DropDownEntryHeight),
					BackgroundColor3 = gray,
					LayoutOrder = layoutOrder2,
					BorderSizePixel = 0,

					[Roact.Event.Activated] = function(_)
						self:setState({ selectionScreenExpanded = false })
						onSelection(layoutOrder2)
					end,
				})

				yOffset += DropDownEntryHeight
			end
		end
	end

	local yOffset2 = yOffset - 16 - self.state.guiSizeY

	return Roact.createElement("TextButton", {
		Size = buttonSize,
		BackgroundColor3 = Constants.Color.UnselectedGray,
		Text = "",
		AutoButtonColor = false,
		LayoutOrder = layoutOrder,
		[Roact.Event.Activated] = self.startDropDownView,
	}, {
		SizeChangeEvent = Roact.createElement(ExternalEventConnection, {
			event = RobloxGui:GetPropertyChangedSignal("AbsoluteSize"),
			callback = function()
				self:setState({ guiSizeY = RobloxGui.AbsoluteSize.Y })
			end,
		}),

		text = Roact.createElement("TextLabel", {
			Size = UDim2.new(1, -DropDownArrowHeight - halfDropDownArrowHeight, 1, 0),
			Text = dropDownList[selectedIndex],
			Font = Constants.Font.TabBar,
			TextSize = Constants.DefaultFontSize.DropDownTabBar,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextColor3 = Constants.Color.Text,
			BackgroundTransparency = 1,
		}),

		arrow = Roact.createElement("ImageLabel", {
			Image = DownArrow,
			BackgroundTransparency = 1,
			Size = UDim2.new(0, DropDownArrowHeight, 0, DropDownArrowHeight),
			Position = UDim2.new(1, -DropDownArrowHeight - halfDropDownArrowHeight, 0.5, -halfDropDownArrowHeight),
		}),

		selectionView = selectionScreenExpanded and Roact.createElement(Roact.Portal, {
			target = portalTarget ~= nil and portalTarget or game:GetService("CoreGui").DevConsoleMaster,
		}, {
			GreyOutFrame = Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundColor3 = Constants.Color.Black,
				BackgroundTransparency = 0.36,
				Active = true,

				[Roact.Event.InputEnded] = self.noSelection,
			}, {
				BorderFrame = Roact.createElement("Frame", {
					Size = UDim2.new(0, 375, 0, yOffset),
					Position = UDim2.new(0.5, -187.5, 0, 0),
					BackgroundColor3 = Constants.Color.UnselectedGray,
					BorderSizePixel = 0,
				}, {
					SelectionFrame = Roact.createElement(
						"ScrollingFrame",
						{
							Size = UDim2.new(1, -30, 1, -16),
							Position = UDim2.new(0, 15, 0, 8),
							BackgroundTransparency = 1,

							CanvasSize = UDim2.new(1, -30, 1, yOffset2),
							BorderSizePixel = 0,
							ScrollBarThickness = 0,
						},
						children
					),
				}),
			}),
		}),
	})
end

return FullScreenDropDownButton