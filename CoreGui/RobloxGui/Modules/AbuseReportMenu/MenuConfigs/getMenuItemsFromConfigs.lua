local AbuseReportMenu = script:FindFirstAncestor("AbuseReportMenu")
local CorePackages = game:GetService("CorePackages")
local Foundation = require(CorePackages.Packages.Foundation)
local React = require(CorePackages.Packages.React)
local useLocalization = require(CorePackages.Workspace.Packages.Localization).Hooks.useLocalization

local DropdownReportMenuItem = require(AbuseReportMenu.Components.MenuItems.DropdownReportMenuItem)
local ButtonReportMenuItem = require(AbuseReportMenu.Components.MenuItems.ButtonReportMenuItem)
local FreeCommentsMenuItem = require(AbuseReportMenu.Components.MenuItems.FreeCommentsMenuItem)
local ModalBasedSelectorMenuItem = require(AbuseReportMenu.Components.MenuItems.ModalBasedSelectorMenuItem)
local Types = require(AbuseReportMenu.Components.Types)
local Constants = require(AbuseReportMenu.Components.Constants)

local ButtonVariant = Foundation.Enums.ButtonVariant

local FFlagHideShortcutsOnReportDropdown = require(AbuseReportMenu.Flags.FFlagHideShortcutsOnReportDropdown)
local FFlagReportFocusNavIEMButtons = require(AbuseReportMenu.Flags.FFlagReportFocusNavIEMButtons)

local function getMenuItemsFromConfigs(p, p2, data, items, isSmallPortraitViewport: boolean)
	local children = {}
	local localization = useLocalization(Constants.localizationKeys)

	local onMenuOpenChange
	if FFlagHideShortcutsOnReportDropdown then
		onMenuOpenChange = React.useCallback(function(p)
			if data.onDropdownMenuOpenChange then
				data.onDropdownMenuOpenChange(p)
			end
		end, { data.onDropdownMenuOpenChange })
	end

	local ref = if FFlagReportFocusNavIEMButtons then React.useRef(nil) else nil

	if FFlagReportFocusNavIEMButtons then
		React.useEffect(function()
			if data.setLastSelectableObjects and ref.current then
				data.setLastSelectableObjects({ ref.current })
			end
		end, { ref, data.setLastSelectableObjects })
	end

	local list = items
	if FFlagReportFocusNavIEMButtons then
		list = {}
		for _, item in items do
			if item.getIsVisible(p) then
				table.insert(list, item)
			end
		end
	end

	for layoutOrder, item in list do
		if FFlagReportFocusNavIEMButtons or item.getIsVisible(p) then
			local componentType = item.componentType
			local componentName = item.componentName
			if componentType == "generic" then
			elseif componentType == "freeComments" then
				children[componentName] = React.createElement(FreeCommentsMenuItem, {
					layoutOrder = layoutOrder,
					comment = p.comment,
					placeholderText = localization.ReportCommentPlaceholder,
					menuContainerWidth = data.menuWidth,
					isSmallPortraitViewport = isSmallPortraitViewport,
					onUpdate = function(p3)
						item.onUpdate(p3, p, p2, data)
					end,
					ref = if FFlagReportFocusNavIEMButtons and layoutOrder == #list then ref else nil,
				})
			elseif componentType == "button" then
				local iconSrc = item.getIconSrc(data)
				children[componentName] = React.createElement(ButtonReportMenuItem, {
					label = if item.fieldLabel == "" then item.fieldLabel else localization[item.fieldLabel],
					button = React.createElement(Foundation.Button, {
						variant = if item.variant == "primary" then ButtonVariant.SubEmphasis else ButtonVariant.Subtle,
						text = localization[item.getButtonLabel(data)],
						icon = if iconSrc ~= "" then iconSrc else nil,
						width = UDim.new(1, 0),
						isDisabled = item.getIsDisabled ~= nil and item.getIsDisabled(p, data),

						onActivated = function()
							item.onClick(p, p2, data)
						end,
						ref = if FFlagReportFocusNavIEMButtons and layoutOrder == #list then ref else nil,
					}),

					menuContainerWidth = data.menuWidth,
					layoutOrder = layoutOrder,
					isSmallPortraitViewport = isSmallPortraitViewport,
				})
			elseif componentType == "dropdown" then
				children[componentName] = React.createElement(DropdownReportMenuItem, {
					label = localization[item.fieldLabel],
					placeholderText = localization.ChooseOne,
					layoutOrder = layoutOrder,
					onSelect = function(p3)
						item.onUpdateSelectedOption(p3, p, p2, data)
					end,
					onMenuOpenChange = onMenuOpenChange,
					menuContainerWidth = data.menuWidth,
					readonlyValue = localization[item.readonlyValue],
					selections = item.getMenuItems(p),
					isSmallPortraitViewport = isSmallPortraitViewport,
					minHeight = if isSmallPortraitViewport then 0 else Constants.MenuItemHeight,
					ref = if FFlagReportFocusNavIEMButtons and layoutOrder == #list then ref else nil,
				})
			elseif componentType == "modalSelector" then
				children[componentName] = React.createElement(ModalBasedSelectorMenuItem, {
					label = localization[item.fieldLabel],
					layoutOrder = layoutOrder,
					onSelect = function(label, subLabel, identifier)
						local v = {
							label = label,
							subLabel = subLabel,
							identifier = identifier,
						}
						item.onUpdateSelectedOption(v, p, p2, data)
					end,
					onMenuOpenChange = onMenuOpenChange,
					menuContainerWidth = data.menuWidth,
					selectorHeight = Constants.MenuItemHeight,
					selectedValue = item.getSelectedValue
						and (localization[item.getSelectedValue(p)] or item.getSelectedValue(p))
						or nil,

					selections = item.getMenuItems(p, localization),
					viewportHeight = data.viewportDimension.height,
					viewportWidth = data.viewportDimension.width,
					isSmallPortraitViewport = isSmallPortraitViewport,
					placeholderText = localization.ChooseOne,
					ref = if FFlagReportFocusNavIEMButtons and layoutOrder == #list then ref else nil,
				})
			end
		end
	end

	return children
end

return getMenuItemsFromConfigs