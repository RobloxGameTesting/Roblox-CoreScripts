local CorePackages = game:GetService("CorePackages")
local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local TextService = game:GetService("TextService")

local SetActiveTab = require(script.Parent.Parent.Actions.SetActiveTab)

local TabRowButton = require(script.Parent.TabRowButton)
local DropDown = require(script.Parent.DropDown)
local FullScreenDropDownButton = require(script.Parent.FullScreenDropDownButton)

local Constants = require(script.Parent.Parent.Constants)
local TabDropDownWidth = Constants.TabRowFormatting.TabDropDownWidth
local TabOverlapThreshold = Constants.TabRowFormatting.TabOverlapThreshold

local TabRowContainer = Roact.Component:extend("TabRowContainer")

local function initTabList(tabList)
	local result = {}
	local sum = 0
	local count = 0
	for text, _ in pairs(tabList) do
		local textSize = TextService:GetTextSize(
			text,
			Constants.DefaultFontSize.TabBar,
			Constants.Font.TabBar,
			Vector2.new(0, 0)
		)
		result[text] = textSize.X
		sum += textSize.X
		count += 1
	end
	return result, sum, count
end

function TabRowContainer:init()
	local tabList = self.props.tabList

	local textWidths, totalTextLength, totalTabCount = initTabList(tabList)

	self.state = {
		textWidths = textWidths,
		totalTextLength = totalTextLength,
		totalTabCount = totalTabCount,
		currContainerWidth = 0,
	}

	function self.onTabButtonClicked(layoutOrder)
		for k, tab in pairs(self.props.tabList) do
			if tab.layoutOrder == layoutOrder then
				self.props.dispatchSetActiveTab(k, tab.hasClientServer)
				return
			end
		end
	end
end

function TabRowContainer:didUpdate(p, _)
	if p.tabList ~= self.props.tabList then
		local textWidths, totalTextLength, totalTabCount = initTabList(self.props.tabList)
		self:setState({
			textWidths = textWidths,
			totalTextLength = totalTextLength,
			totalTabCount = totalTabCount,
		})
	end
end

function TabRowContainer:render()
	local tabList = self.props.tabList
	local currTabIndex = self.props.currTabIndex
	local formFactor = self.props.formFactor
	local windowWidth = self.props.windowWidth
	local frameHeight = self.props.frameHeight
	local layoutOrder = self.props.layoutOrder

	local textWidths = self.state.textWidths
	local totalTextLength = self.state.totalTextLength
	local totalTabCount = self.state.totalTabCount
	local children = {}

	local padding = (windowWidth - totalTextLength) / totalTabCount

	local xOffset = padding % 1 * totalTabCount / 2

	local flag = padding < TabOverlapThreshold and windowWidth > 0
	local isSmall = formFactor == Constants.FormFactor.Small

	if tabList then
		if flag or isSmall then
			local dropDownList = {}
			local layoutOrder2 = tabList[currTabIndex].layoutOrder

			for k, tab in pairs(tabList) do
				dropDownList[tab.layoutOrder] = k
			end

			if isSmall then
				return Roact.createElement(FullScreenDropDownButton, {
					buttonSize = UDim2.new(0, TabDropDownWidth, 0, frameHeight),
					dropDownList = dropDownList,
					selectedIndex = layoutOrder2,
					onSelection = self.onTabButtonClicked,
					layoutOrder = layoutOrder,
				})
			end
			if flag then
				return Roact.createElement(DropDown, {
					buttonSize = UDim2.new(0, TabDropDownWidth, 0, frameHeight),
					dropDownList = dropDownList,
					selectedIndex = layoutOrder2,
					onSelection = self.onTabButtonClicked,
				})
			end
		else
			for name, tab in pairs(tabList) do
				if textWidths[name] then
					children[name] = Roact.createElement(TabRowButton, {
						index = tab.layoutOrder,
						name = name,
						padding = padding,
						textWidth = flag and TabDropDownWidth or textWidths[name],
						isSelected = name == currTabIndex,
						layoutOrder = tab.layoutOrder,

						onTabButtonClicked = self.onTabButtonClicked,
					})
				end
			end
		end

		children.UIListLayout = Roact.createElement("UIListLayout", {
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Top,
			FillDirection = Enum.FillDirection.Horizontal,
		})
	end

	return Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, frameHeight),
		Position = UDim2.new(0, xOffset, 0, 0),
		Transparency = 1,
		LayoutOrder = layoutOrder,
	}, children)
end

local function mapStateToProps(props, _)
	return {
		tabList = props.MainView.tabList,
		currTabIndex = props.MainView.currTabIndex,
	}
end

local function mapDispatchToProps(callback)
	return {
		dispatchSetActiveTab = function(p, hasClientServer)
			callback(SetActiveTab(p, hasClientServer))
		end,
	}
end

return RoactRodux.UNSTABLE_connect2(mapStateToProps, mapDispatchToProps)(TabRowContainer)