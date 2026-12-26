local CorePackages = game:GetService("CorePackages")
local RobloxGui = game:GetService("CoreGui").RobloxGui
local Roact = require(CorePackages.Packages.Roact)

local defineFastFlag = game:DefineFastFlag("DevConsoleDropdownFlipFix", false)
local defineFastFlag2 = game:DefineFastFlag("DevConsoleDropdownMultiSelect", false)

local Constants = require(script.Parent.Parent.Constants)
local UtilBar = Constants.Font.UtilBar
local utilBar = Constants.DefaultFontSize.UtilBar
local DropDownArrowHeight = Constants.GeneralFormatting.DropDownArrowHeight
local halfDropDownArrowHeight = DropDownArrowHeight / 2
local DownArrow = Constants.Image.DownArrow

local DropDown = Roact.Component:extend("DropDown")

function DropDown:init()
	if defineFastFlag then
		self.guiInset = game:GetService("GuiService"):GetGuiInset()
	end

	function self.onMainButtonPressed(_, _)
		self:setState({ showDropDown = true })
	end

	function self.nonDropDownSelection(_, input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch and input.UserInputState == Enum.UserInputState.End
		then
			self:setState({ showDropDown = false })
		end
	end

	self.state = { showDropDown = false }

	self.ref = Roact.createRef()
end

function DropDown:render()
	local buttonSize = self.props.buttonSize
	local dropDownList = self.props.dropDownList
	local selectedIndex = self.props.selectedIndex

	local onSelection = self.props.onSelection
	local layoutOrder = self.props.layoutOrder

	local selectedSet = self.props.selectedSet
	local onToggle = self.props.onToggle
	local v = defineFastFlag2 and onToggle ~= nil

	local dropDownTargetParent = self.props.dropDownTargetParent

	local showDropDown = self.ref.current and self.state.showDropDown

	local children = {}
	local udim
	local udim_2
	local yOffset = 0
	local x = 0

	if self.ref.current and showDropDown then
		local absolutePosition = self.ref.current.AbsolutePosition
		local absoluteSize = self.ref.current.AbsoluteSize

		x = absoluteSize.X

		children.UIListLayout = Roact.createElement("UIListLayout", {
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Top,
		})

		for layoutOrder2, text in pairs(dropDownList) do
			local v2
			if v then
				v2 = selectedSet ~= nil and selectedSet[layoutOrder2] == true
			else
				v2 = layoutOrder2 == selectedIndex
			end

			local gray = v2 and Constants.Color.SelectedGray or Constants.Color.UnselectedGray

			children[text] = Roact.createElement("TextButton", {
				Size = buttonSize,
				Text = text,
				TextColor3 = Constants.Color.Text,
				TextSize = utilBar,
				Font = UtilBar,
				AutoButtonColor = false,
				BackgroundColor3 = gray,
				BackgroundTransparency = 0,
				BorderSizePixel = 0,

				LayoutOrder = layoutOrder2,
				[Roact.Event.Activated] = function()
					if v then
						onToggle(layoutOrder2)
					else
						onSelection(layoutOrder2)
						self:setState({ showDropDown = false })
					end
				end,
			})
			yOffset += absoluteSize.Y
		end

		local yOffset2 = yOffset + 24
		if defineFastFlag then
			local currentCamera = workspace.CurrentCamera
			local y = (currentCamera and currentCamera.ViewportSize.Y or math.huge) - self.guiInset.Y
			local y2 = y - (absolutePosition.Y + absoluteSize.Y)
			local y3 = absolutePosition.Y

			local flag = yOffset2 > y2 and y2 < y3
			udim_2 = UDim2.new(0, x + 24, 0, yOffset2)
			if flag then
				udim = UDim2.new(0, absolutePosition.X, 0, absolutePosition.Y - yOffset2)
			else
				udim = UDim2.new(0, absolutePosition.X, 0, absolutePosition.Y + absoluteSize.Y)
			end
		else
			udim_2 = UDim2.new(0, x + 24, 0, yOffset + 24)
			udim = UDim2.new(0, absolutePosition.X, 0, absolutePosition.Y + absoluteSize.Y)
		end
	end

	return Roact.createElement("TextButton", {
		Size = buttonSize,
		Position = defineFastFlag and (self.props.position or UDim2.new()) or nil,
		Text = if v then self.props.summaryText or "" else dropDownList[selectedIndex],
		TextColor3 = Constants.Color.Text,
		TextSize = utilBar,
		Font = UtilBar,
		AutoButtonColor = false,
		BackgroundColor3 = Constants.Color.UnselectedGray,
		BackgroundTransparency = 0,
		LayoutOrder = layoutOrder,
		[Roact.Event.Activated] = self.onMainButtonPressed,

		[Roact.Ref] = self.ref,
	}, {
		arrow = Roact.createElement("ImageLabel", {
			Image = DownArrow,
			BackgroundTransparency = 1,
			Size = UDim2.new(0, DropDownArrowHeight, 0, DropDownArrowHeight),
			Position = UDim2.new(1, -DropDownArrowHeight - halfDropDownArrowHeight, 0.5, -halfDropDownArrowHeight),
		}),

		DropDown = showDropDown and Roact.createElement(Roact.Portal, {
			target = dropDownTargetParent ~= nil and dropDownTargetParent or game:GetService("CoreGui").DevConsoleMaster,
		}, {
			InputCatcher = Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 1, 0),
				Position = UDim2.new(0, 0, 0, 0),
				BackgroundTransparency = 1,

				[Roact.Event.InputEnded] = self.nonDropDownSelection,
			}, {
				OuterFrame = Roact.createElement("ImageButton", {
					Size = udim_2,
					AutoButtonColor = false,
					Position = udim,
					BackgroundColor3 = Constants.Color.TextBoxGray,
					BackgroundTransparency = 0,
				}, {
					innerFrame = Roact.createElement("Frame", {
						Position = UDim2.new(0, 12, 0, 12),
						Size = UDim2.new(0, x, 0, yOffset),
						BackgroundTransparency = 1,
					}, children),
				}),
			}),
		}),
	})
end

return DropDown