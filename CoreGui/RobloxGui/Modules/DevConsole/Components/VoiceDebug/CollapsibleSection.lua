local CorePackages = game:GetService("CorePackages")
local Roact = require(CorePackages.Packages.Roact)

local Components = script.Parent.Parent.Parent.Components
local CellLabel = require(Components.CellLabel)
local BannerButton = require(Components.BannerButton)

local Constants = require(script.Parent.Parent.Parent.Constants)
local MainRowPadding = Constants.GeneralFormatting.MainRowPadding

local BorderGray = Constants.Color.BorderGray

local CollapsibleSection = Roact.PureComponent:extend("CollapsibleSection")

function CollapsibleSection:init()
	self.state = {
		expanded = self.props.defaultExpanded == nil or self.props.defaultExpanded,
	}

	function self.onButtonPress()
		self:setState(function(p)
			return { expanded = not p.expanded }
		end)
	end
end

function CollapsibleSection:render()
	local title = self.props.title
	local headerNote = self.props.headerNote
	local layoutOrder = self.props.layoutOrder
	local expanded = self.state.expanded
	local hideLines = self.props.hideLines

	return Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = layoutOrder,
	}, {
		UIListLayout = Roact.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, MainRowPadding),
		}),

		Header = Roact.createElement(BannerButton, {
			size = UDim2.new(1, 0, 0, 20),
			isExpanded = expanded,
			isExpandable = true,
			hideLines = hideLines,
			onButtonPress = self.onButtonPress,
			layoutOrder = 1,
		}, {
			Label = Roact.createElement(CellLabel, {
				text = title,
				bold = true,
				size = UDim2.new(1, -20, 1, 0),
				pos = UDim2.new(0, 20, 0, 0),
			}),

			Note = headerNote and Roact.createElement("TextLabel", {
				Text = headerNote,
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -8, 0.5, 0),
				Size = UDim2.new(0, 0, 1, 0),
				AutomaticSize = Enum.AutomaticSize.X,
				Font = Constants.Font.MainWindow,
				TextSize = Constants.DefaultFontSize.MainWindow - 2,
				TextColor3 = BorderGray,
				TextXAlignment = Enum.TextXAlignment.Right,
				BackgroundTransparency = 1,
			}) or nil,
		}),

		Content = expanded and Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			LayoutOrder = 2,
		}, {
			UIListLayout = Roact.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, MainRowPadding),
			}),
			Children = Roact.createFragment(self.props[Roact.Children] or {}),
		}) or nil,
	})
end

return CollapsibleSection