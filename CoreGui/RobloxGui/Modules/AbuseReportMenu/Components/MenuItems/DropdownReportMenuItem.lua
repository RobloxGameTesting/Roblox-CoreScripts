local AbuseReportMenu = script:FindFirstAncestor("AbuseReportMenu")

local CorePackages = game:GetService("CorePackages")
local UIBlox = require(CorePackages.Packages.UIBlox)
local React = require(CorePackages.Packages.React)
local AppFonts = require(CorePackages.Workspace.Packages.Style).AppFonts
local DropdownMenu = UIBlox.App.Menu.DropdownMenu
local ReportMenuItem = require(AbuseReportMenu.Components.MenuItems.ReportMenuItem)
local useStyle = UIBlox.Core.Style.useStyle
local getMenuItemSizings = require(AbuseReportMenu.Utility.getMenuItemSizings)

local FFlagHideShortcutsOnReportDropdown = require(AbuseReportMenu.Flags.FFlagHideShortcutsOnReportDropdown)

local Cryo = require(CorePackages.Packages.Cryo)

local function DropdownReportMenuItem(props)
	local style = useStyle()
	local theme = style.Theme
	local menuItemSizings = getMenuItemSizings()

	local rightComponent = if props.readonlyValue ~= nil
		then React.createElement("TextLabel", {
			Text = props.readonlyValue,
			Font = AppFonts.default:getMedium(),
			TextColor3 = theme.TextEmphasis.Color,
			TextTransparency = theme.TextMuted.Transparency,
			TextSize = menuItemSizings.DropdownTextSize,
			TextWrapped = true,
			TextXAlignment =
				if props.isSmallPortraitViewport then Enum.TextXAlignment.Left else Enum.TextXAlignment.Center,
			AutomaticSize = Enum.AutomaticSize.Y,
			Size = UDim2.new(1, 0, 0, props.minHeight),
			BackgroundTransparency = 1,
		})
		else React.createElement(DropdownMenu, {
			placeholder = props.placeholderText,
			onChange = props.onSelect,
			height = UDim.new(0, 48),
			screenSize = Vector2.new(2400, 1800),
			errorState = false,
			showDropShadow = true,
			fixedListHeight = 180,
			cellDatas = Cryo.List.map(props.selections, function(text)
				return { text = text }
			end),
			onMenuOpenChange = if FFlagHideShortcutsOnReportDropdown then props.onMenuOpenChange else nil,
		})

	return React.createElement(ReportMenuItem, {
		label = props.label,
		layoutOrder = props.layoutOrder,
		rightComponent = rightComponent,
		menuContainerWidth = props.menuContainerWidth,
		isSmallPortraitViewport = props.isSmallPortraitViewport,
	})
end

return DropdownReportMenuItem