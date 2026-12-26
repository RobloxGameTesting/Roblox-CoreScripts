local AbuseReportMenu = script:FindFirstAncestor("AbuseReportMenu")

local CorePackages = game:GetService("CorePackages")
local AppFonts = require(CorePackages.Workspace.Packages.Style).AppFonts
local UIBlox = require(CorePackages.Packages.UIBlox)

local React = require(CorePackages.Packages.React)
local Images = UIBlox.App.ImageSet.Images
local useStyle = UIBlox.Core.Style.useStyle
local Constants = require(AbuseReportMenu.Components.Constants)
local getMenuItemDimensions = require(AbuseReportMenu.Components.getMenuItemDimensions)
local getMenuItemSizings = require(AbuseReportMenu.Utility.getMenuItemSizings)
local TextButton = UIBlox.App.Button.TextButton
local IconButton = UIBlox.App.Button.IconButton
local IconSize = UIBlox.App.ImageSet.Enum.IconSize

local function ReportTypeSelector(props)
	local style = useStyle()
	local size_200 = style.Tokens.Size.Size_200
	local menuItemDimensions = getMenuItemDimensions(props.menuWidth)
	local menuItemSizings = getMenuItemSizings()

	local menuItemHeightTight = Constants.MenuItemHeightTight

	local xOffset = math.max(
		props.menuWidth - Constants.MenuItemDynamicWidthOffset,
		menuItemDimensions.LeftWidth + menuItemDimensions.RightWidth
	)

	local isSmallPortraitViewport = props.isSmallPortraitViewport

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.Y,
	}, {
		Layout = React.createElement("UIListLayout", {
			FillDirection =
				if isSmallPortraitViewport then Enum.FillDirection.Vertical else Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = if isSmallPortraitViewport then UDim.new(0, size_200) else UDim.new(0, 0),
		}),
		Label = React.createElement("TextLabel", {
			Text = props.label,
			Font = AppFonts.default:getMedium(),
			LayoutOrder = 1,
			TextColor3 = Color3.new(1, 1, 1),
			TextTransparency = 0,
			TextSize = menuItemDimensions.TextSize,
			AutomaticSize = Enum.AutomaticSize.Y,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			Size = if isSmallPortraitViewport
				then UDim2.fromOffset(xOffset, 0)
				else UDim2.new(0, menuItemDimensions.LeftWidth, 0, Constants.MenuItemHeight),
			BackgroundTransparency = 1,
		}),

		MiddleWidthHolder = if isSmallPortraitViewport
			then nil
			else React.createElement("Frame", {
				Size = UDim2.new(
					0,
					math.max(0, props.menuWidth - menuItemDimensions.LeftWidth - menuItemDimensions.RightWidth - 100),
					0,
					Constants.MenuItemHeight
				),
				BackgroundTransparency = 1,
				LayoutOrder = 2,
			}),
		Container = React.createElement("Frame", {
			Size = if isSmallPortraitViewport
				then UDim2.fromOffset(xOffset, menuItemHeightTight)
				else UDim2.new(0, menuItemDimensions.RightWidth, 1, 0),
			BackgroundTransparency = 1,
			LayoutOrder = 3,
		}, {
			Layout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment =
					if isSmallPortraitViewport then Enum.HorizontalAlignment.Left else Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
			}),
			LeftChevron = if props.isSelectionDisabled
				then nil
				else React.createElement(IconButton, {
					size = UDim2.fromOffset(32, 32),
					iconSize = IconSize.Medium,
					icon = Images["icons/actions/cycleLeft"],
					onActivated = props.onClickLeft,
					layoutOrder = 1,
				}),
			ButtonContainer = React.createElement("Frame", {
				AutomaticSize = Enum.AutomaticSize.XY,
				Size = UDim2.new(0, menuItemDimensions.RightWidth - 64, 0, 0),
				BackgroundTransparency = 1,
				LayoutOrder = 2,
			}, {
				ToggleButton = React.createElement(TextButton, {
					size = UDim2.new(1, 0, 1, 0),
					text = props.abuseType,
					onActivated = props.onClickRight,
					layoutOrder = 2,
					isDisabled = props.isSelectionDisabled,
					fontStyle = menuItemSizings.FontStyle,
					verticalPadding = menuItemSizings.ButtonInsideVerticalPadding,
				}),
			}),
			RightChevron = if props.isSelectionDisabled
				then nil
				else React.createElement(IconButton, {
					size = UDim2.fromOffset(32, 32),
					iconSize = IconSize.Medium,
					icon = Images["icons/actions/cycleRight"],
					onActivated = props.onClickRight,
					layoutOrder = 3,
				}),
		}),
	})
end

return ReportTypeSelector