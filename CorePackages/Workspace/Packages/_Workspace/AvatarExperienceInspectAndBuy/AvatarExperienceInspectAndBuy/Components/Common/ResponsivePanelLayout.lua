local AvatarExperienceInspectAndBuy = script:FindFirstAncestor("AvatarExperienceInspectAndBuy")
local parent = AvatarExperienceInspectAndBuy.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Divider = Foundation.Divider
local DividerOrientation = Foundation.Enums.DividerOrientation
local ViewType = require(AvatarExperienceInspectAndBuy.Enums.ViewType)

local function ResponsivePanelLayout(props)
	local panelConfig = props.panelConfig

	return React.createElement(Foundation.View, {
		tag = panelConfig.tag,
		LayoutOrder = props.LayoutOrder,
		ClipsDescendants = true,
	}, {
		FirstPanel = if props.renderFirstPanel
			then React.createElement(Foundation.View, {
				Size = if props.renderSecondPanel then panelConfig.panelSizes.first else UDim2.new(1, 0, 1, 0),
				LayoutOrder = panelConfig.layoutOrder.first,
			}, {
				RightBorder = if panelConfig.showRightBorder
					then React.createElement(Divider, {
						orientation = DividerOrientation.Vertical,
						Position = UDim2.new(1, -1, 0, 0),
					})
					else nil,

				StartSlot = props.renderFirstPanel(),
			})
			else nil,

		SecondPanel = if props.renderSecondPanel
			then React.createElement(Foundation.View, {
				Size = if props.renderFirstPanel then panelConfig.panelSizes.second else UDim2.new(1, 0, 1, 0),
				LayoutOrder = panelConfig.layoutOrder.second,
			}, { EndSlot = props.renderSecondPanel() })
			else nil,
	})
end

return ResponsivePanelLayout