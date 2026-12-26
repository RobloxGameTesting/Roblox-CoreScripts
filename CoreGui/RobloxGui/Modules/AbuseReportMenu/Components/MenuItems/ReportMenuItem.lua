local AbuseReportMenu = script:FindFirstAncestor("AbuseReportMenu")
local TextService = game:GetService("TextService")
local CorePackages = game:GetService("CorePackages")
local AppFonts = require(CorePackages.Workspace.Packages.Style).AppFonts
local UIBlox = require(CorePackages.Packages.UIBlox)

local Cryo = require(CorePackages.Packages.Cryo)
local React = require(CorePackages.Packages.React)
local useStyle = UIBlox.Core.Style.useStyle
local Constants = require(AbuseReportMenu.Components.Constants)
local getMenuItemDimensions = require(AbuseReportMenu.Components.getMenuItemDimensions)

local function DropdownReportMenuItem(props)
	local style = useStyle()
	local size_150
	if props.label == "" or props.isRightComponentFullWidth then
		size_150 = 0
	else
		size_150 = style.Tokens.Size.Size_150
	end
	local theme = style.Theme

	local menuItemDimensions = getMenuItemDimensions(props.menuContainerWidth)
	local xOffset = math.max(
		props.menuContainerWidth - Constants.MenuItemDynamicWidthOffset,
		menuItemDimensions.LeftWidth + menuItemDimensions.RightWidth
	)

	local state, setState = React.useState(style.Tokens.Size.Size_1000)
	React.useEffect(function()
		setState(
			math.max(
				style.Tokens.Size.Size_1000,
				TextService:GetTextSize(
					props.label,
					menuItemDimensions.TextSize,
					AppFonts.default:getMedium(),
					Vector2.new(
						if props.isSmallPortraitViewport then xOffset else menuItemDimensions.LeftWidth,
						math.huge
					)
				).Y
			)
		)
	end, {})

	local children = {
		Layout = React.createElement("UIListLayout", {
			FillDirection =
				if props.isSmallPortraitViewport then Enum.FillDirection.Vertical else Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = if props.isSmallPortraitViewport then UDim.new(0, size_150) else UDim.new(0, 0),
		}),
		Padding = React.createElement("UIPadding", {
			PaddingTop = UDim.new(0, size_150),
			PaddingBottom = UDim.new(0, size_150),
		}),
	}

	if props.isRightComponentFullWidth then
		local xOffset2 = math.max(
			props.menuContainerWidth - Constants.MenuItemDynamicWidthOffset,
			menuItemDimensions.LeftWidth + menuItemDimensions.RightWidth
		)

		children = Cryo.Dictionary.join(children, {
			RightComponentWrapper = React.createElement("Frame", {
				Size = UDim2.new(0, xOffset2, 0, Constants.MenuItemHeight),
				BackgroundTransparency = 1,
				LayoutOrder = 3,
				AutomaticSize = Enum.AutomaticSize.Y,
			}, {
				Layout = React.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					VerticalAlignment = Enum.VerticalAlignment.Center,
				}),
				RightComponent = props.rightComponent,
			}),
		})
	else
		local xOffset2 = math.max(
			0,
			props.menuContainerWidth - menuItemDimensions.LeftWidth - menuItemDimensions.RightWidth
				- Constants.MenuItemDynamicWidthOffset
		)

		children = Cryo.Dictionary.join(children, {
			Label = if props.label ~= "" or not props.isSmallPortraitViewport
				then React.createElement("TextLabel", {
					Text = props.label,
					Font = AppFonts.default:getMedium(),
					LayoutOrder = 1,
					TextColor3 = theme.TextEmphasis.Color,
					TextTransparency = theme.TextEmphasis.Transparency,
					TextSize = menuItemDimensions.TextSize,
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					Size = if props.isSmallPortraitViewport
						then UDim2.new(0, xOffset, 0, 0)
						else UDim2.new(0, menuItemDimensions.LeftWidth, 0, state),
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1,
				})
				else nil,

			MiddleSpaceHolder = if props.isSmallPortraitViewport
				then nil
				else React.createElement("Frame", {
					Size = UDim2.new(0, xOffset2, 0, Constants.MenuItemHeight),
					BackgroundTransparency = 1,
					LayoutOrder = 2,
				}),
			RightComponentWrapper = React.createElement("Frame", {
				Size = if props.isSmallPortraitViewport
					then UDim2.new(0, xOffset, 0, 0)
					else UDim2.new(0, menuItemDimensions.RightWidth, 0, Constants.MenuItemHeight),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				LayoutOrder = 3,
			}, {
				Layout = React.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					HorizontalAlignment = if props.isSmallPortraitViewport then Enum.HorizontalAlignment.Left else nil,
				}),
				RightComponent = props.rightComponent,
			}),
		})
	end

	local yOffset = state
	if props.heightOverride then
		yOffset = props.heightOverride
	end

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, yOffset),
		AutomaticSize =
			if props.isRightComponentFullWidth or props.isSmallPortraitViewport then Enum.AutomaticSize.Y else nil,
		BackgroundTransparency = 1,

		LayoutOrder = props.layoutOrder,
	}, children)
end

return DropdownReportMenuItem