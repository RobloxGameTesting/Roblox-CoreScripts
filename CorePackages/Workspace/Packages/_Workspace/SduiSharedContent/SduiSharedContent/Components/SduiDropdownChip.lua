local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local SduiCoreSystem = require(parent.SduiCoreSystem)

local useDropdownChipFocusNavigation = require(SduiSharedContent.Components.useDropdownChipFocusNavigation)

local Chip = Foundation.Chip
local Menu = Foundation.Menu
local reportUnifiedLoggingAction = SduiCoreSystem.reportUnifiedLoggingAction

local v = { actionType = "OpenDropdownChip" }
local function compact(list)
	local result = {}
	for i = 1, table.maxn(list) do
		if list[i] ~= nil then
			table.insert(result, list[i])
		end
	end
	return result
end

local function getFocusedItemIndex(items) -- 1 equivalent call inferred from this helper
	local v
	for k, item in items do
		if not item.isDisabled then
			if item.isChecked then
				return k
			end
			v = v or k
		end
	end
	return v
end

local function SduiDropdownChip(props)
	local isOpen, setIsOpen = React.useState(false)
	local dropdownChipFocusNavigation = useDropdownChipFocusNavigation(setIsOpen)
	local closeMenu = dropdownChipFocusNavigation.closeMenu
	local setFocusedItemRef = dropdownChipFocusNavigation.setFocusedItemRef

	local items = props.items
	local items2 = React.useMemo(function()
		local result = compact(items or {})
		local focusedItemIndex = getFocusedItemIndex(result) -- inferred equivalent call
		local result2 = {}
		for k, v in result do
			table.insert(result2, {
				id = v.id or tostring(k),
				text = v.text,
				isChecked = v.isChecked,
				isDisabled = v.isDisabled,
				onActivated = function()
					closeMenu()
					if v.onActivated then
						v.onActivated()
					end
				end,
				ref = if k == focusedItemIndex then setFocusedItemRef else nil,
			})
		end
		return result2
	end, { items, closeMenu, setFocusedItemRef })

	local sduiContext = props.sduiContext
	local analyticsContext = props.analyticsContext
	local flag = #items2 > 0
	local callback = React.useCallback(function()
		if not flag then
			return
		end
		setIsOpen(true)
		if analyticsContext then
			reportUnifiedLoggingAction(sduiContext, v, analyticsContext)
		end
	end, { flag, sduiContext, analyticsContext })

	return React.createElement(Menu, {
		isOpen = isOpen,
		items = items2,
		onPressedOutside = closeMenu,
		ref = dropdownChipFocusNavigation.menuRef,
		LayoutOrder = props.layoutOrder,
		AnchorPoint = props.anchorPoint,
		Position = props.position,
		Visible = props.visible,
		ZIndex = props.zIndex,
	}, {
		Chip = React.createElement(Chip, {
			text = props.text,
			trailing = "chevron-small-down",
			isChecked = props.isChecked,
			onActivated = if isOpen then closeMenu else callback,
			ref = dropdownChipFocusNavigation.chipRef,
			testId = props.testId,
		}),
	})
end

return React.memo(SduiDropdownChip)