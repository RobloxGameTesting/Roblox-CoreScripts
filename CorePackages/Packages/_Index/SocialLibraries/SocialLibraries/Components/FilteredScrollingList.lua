local SocialLibraries = script:FindFirstAncestor("SocialLibraries")
local dependencies = require(SocialLibraries.dependencies)

local Roact = dependencies.Roact

local SortedList = require(script.Parent.SortedList)
local CallbackInputBoxWithIcon = require(script.Parent.CallbackInputBoxWithIcon)

local FilteredScrollingList = Roact.Component:extend("FilteredScrollingList")
FilteredScrollingList.defaultProps = {
	searchBoxCornerRadius = 0,
	searchBoxHeight = 48,
	searchBoxTopPadding = 0,
	searchBoxLeftPadding = 0,
	searchBoxRightPadding = 0,
	searchBoxBottomPadding = 0,
	searchBackgroundTransparency = 0,
	searchBackgroundColor3 = Color3.new(1, 0, 1),
	searchBoxBorderThickness = 0,

	searchIconCellWidth = 60,
	searchIconSize = 24,
	searchIconColor3 = Color3.new(1, 0, 1),
	searchIconTransparency = 0,
	searchIconImage = "rbxasset://textures/ui/LuaChat/icons/ic-search.png",

	searchInputTextFont = nil,
	searchInputTextColor3 = nil,
	searchInputTextSize = nil,
	searchInputTextTransparency = nil,
	searchPlaceholderTextTransparency = nil,
	searchPlaceholderTextColor3 = nil,
	searchPlaceholderText = nil,

	searchClearIconColor3 = nil,
	searchClearIcon = "rbxasset://textures/ui/LuaChat/icons/ic-close-white.png",

	searchDividerColor3 = Color3.new(1, 0, 1),
	searchDividerTransparency = 0,
	searchDividerHeight = 1,

	scrollBarImageTransparency = 0,
	scrollBarImageColor3 = Color3.new(1, 0, 1),

	entries = {},
	renderEntry = nil,

	entryHeight = 54,

	scrollTouchedBottomCallback = nil,

	filterPredicate = function(_, _): boolean
		return true
	end,

	sortComparator = function(_, _): boolean
		return true
	end,
}

function FilteredScrollingList:shouldUpdate(props, state): boolean
	if state ~= self.state then
		return true
	end

	if props == self.props then
		return false
	end

	for k, v in pairs(props) do
		if k == "extraProps" and not self.props.extraProps then
			return true
		elseif self.props[k] ~= v then
			return true
		end
	end

	for k, v in pairs(self.props) do
		if k == "extraProps" then
			if not props.extraProps then
				return true
			end

			for k2, v2 in pairs(v) do
				if props.extraProps[k2] ~= v2 then
					return true
				end
			end
		elseif props[k] ~= v then
			return true
		end
	end

	return false
end

function FilteredScrollingList:init()
	self:setState({})
end

function FilteredScrollingList:render()
	local filterPredicate = self.props.filterPredicate
	local filterText = self.state.filterText

	local entries = {}
	local count = 0
	for _, entry in pairs(self.props.entries) do
		local filteredPredicate = filterPredicate(filterText, entry)

		if filteredPredicate then
			count += 1
			table.insert(entries, entry)
		end
	end

	local children = {
		sortedList = Roact.createElement(SortedList, {
			entries = entries,
			renderEntry = self.props.renderEntry,
			entryHeight = self.props.entryHeight,

			sortComparator = self.props.sortComparator,
		}),
	}

	return Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
	}, {
		layout = Roact.createElement("UIListLayout", {
			VerticalAlignment = Enum.VerticalAlignment.Top,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),

		dividerTop = Roact.createElement("Frame", {
			BackgroundColor3 = self.props.searchDividerColor3,
			BackgroundTransparency = self.props.searchDividerTransparency,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, self.props.searchDividerHeight),
			LayoutOrder = 1,
		}),

		callbackBoxContainer = Roact.createElement("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(
				1,
				-self.props.searchBoxBorderThickness * 2,
				0,
				self.props.searchBoxHeight + self.props.searchBoxTopPadding + self.props.searchBoxBottomPadding
			),
			LayoutOrder = 2,
		}, {
			UIPadding = Roact.createElement("UIPadding", {
				PaddingBottom = UDim.new(0, self.props.searchBoxBottomPadding),
				PaddingLeft = UDim.new(0, self.props.searchBoxLeftPadding),
				PaddingRight = UDim.new(0, self.props.searchBoxRightPadding),
				PaddingTop = UDim.new(0, self.props.searchBoxTopPadding),
			}),
			callbackBox = Roact.createElement(CallbackInputBoxWithIcon, {
				backgroundTransparency = self.props.searchBackgroundTransparency,
				backgroundColor3 = self.props.searchBackgroundColor3,
				borderColor = self.props.searchBoxBorderColor,
				borderTransparency = self.props.searchBoxBorderTransparency,
				borderThickness = self.props.searchBoxBorderThickness,
				cornerRadius = self.props.searchBoxCornerRadius,

				iconCellWidth = self.props.searchIconCellWidth,
				iconSize = self.props.searchIconSize,
				iconColor3 = self.props.searchIconColor3,
				iconTransparency = self.props.searchIconTransparency,
				iconImage = self.props.searchIconImage,

				inputTextFont = self.props.searchInputTextFont,
				inputTextColor3 = self.props.searchInputTextColor3,
				inputTextSize = self.props.searchInputTextSize,
				inputTextTransparency = self.props.searchInputTextTransparency,
				placeholderTextTransparency = self.props.searchPlaceholderTextTransparency,
				placeholderTextColor3 = self.props.searchPlaceholderTextColor3,
				placeholderText = self.props.searchPlaceholderText,

				clearIconColor3 = self.props.searchClearIconColor3,
				clearIcon = self.props.searchClearIcon,

				textChangedCallback = function(filterText)
					self:setState({ filterText = filterText })
				end,
			}),
		}),

		dividerBottom = Roact.createElement("Frame", {
			BackgroundColor3 = self.props.searchDividerColor3,
			BackgroundTransparency = self.props.searchDividerTransparency,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, self.props.searchDividerHeight),
			LayoutOrder = 3,
		}),

		entryList = Roact.createElement("ScrollingFrame", {
			Size = UDim2.new(
				1,
				0,
				1,
				-self.props.searchBoxHeight
					- self.props.searchBoxTopPadding
					- self.props.searchBoxBottomPadding
					- self.props.searchDividerHeight * 2
			),
			CanvasSize = UDim2.new(0, 0, 0, count * self.props.entryHeight),
			BackgroundTransparency = 1,
			ScrollBarThickness = 5,
			ElasticBehavior = Enum.ElasticBehavior.Always,
			ScrollingDirection = Enum.ScrollingDirection.Y,

			ScrollBarImageTransparency = self.props.scrollBarImageTransparency,
			ScrollBarImageColor3 = self.props.scrollBarImageColor3,

			BottomImage = "rbxasset://textures/ui/LuaChat/9-slice/scroll-bar.png",
			MidImage = "rbxasset://textures/ui/LuaChat/9-slice/scroll-bar.png",
			TopImage = "rbxasset://textures/ui/LuaChat/9-slice/scroll-bar.png",

			LayoutOrder = 4,

			[Roact.Change.CanvasPosition] = function(scrollingFrame)
				local offset = scrollingFrame.CanvasSize.Y.Offset

				if
					not self.isTouchingBottom
					and offset <= scrollingFrame.CanvasPosition.Y + scrollingFrame.AbsoluteSize.Y
				then
					self.isTouchingBottom = true

					if self.props.scrollTouchedBottomCallback then
						self.props.scrollTouchedBottomCallback()
					end
				elseif offset > scrollingFrame.CanvasPosition.Y + scrollingFrame.AbsoluteSize.Y then
					self.isTouchingBottom = false
				end
			end,
		}, children),
	})
end

return FilteredScrollingList