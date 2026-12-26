local InExperienceSideSheet = script:FindFirstAncestor("InExperienceSideSheet")
local parent = InExperienceSideSheet.Parent

local React = require(parent.React)

local Foundation = require(parent.Foundation)
local View = Foundation.View

local Enums = require(InExperienceSideSheet.Common.Enums)
local Types = require(InExperienceSideSheet.Common.Types)
local ShortcutButton = require(InExperienceSideSheet.Components.ShortcutButton)
local FFlagSideSheetEmphasizeLeave = require(InExperienceSideSheet.Flags).FFlagSideSheetEmphasizeLeave

local ButtonWidth = Enums.ButtonWidth

local function createShortcutButton(props, layoutOrder: number, width)
	return React.createElement(ShortcutButton, {
		label = props.label,
		getShortcutIcon = props.getShortcutIcon,
		getOnActivated = props.getOnActivated,
		getIsEnabled = props.getIsEnabled,
		width = width,
		layoutOrder = layoutOrder,
		isEmphasized = props.isEmphasized,
		testId = if FFlagSideSheetEmphasizeLeave then props.testId else nil,
	})
end

local function buildHalfWidthRowLayoutItem(list, layoutOrder: number)
	if #list == 1 then
		local props = list[1]
		return {
			key = props.name,
			node = createShortcutButton(props, layoutOrder, ButtonWidth.Full),
		}
	end

	local shortcutButtonsByName = {}
	for k, props in list do
		shortcutButtonsByName[props.name] = createShortcutButton(props, k, ButtonWidth.Half)
	end

	return {
		key = "HalfWidthRow_" .. layoutOrder,
		node = React.createElement(View, {
			tag = "row gap-small size-full-0 auto-y",
			LayoutOrder = layoutOrder,
		}, shortcutButtonsByName),
	}
end

local function buildSessionActionButtonLayout(items)
	local sessionActionButtonLayout = {}
	local count = 0
	local list = {}

	local function flushHalfRow() -- 3 equivalent calls inferred from this helper
		if #list == 0 then
			return
		end

		count += 1
		local halfWidthRowLayoutItem = buildHalfWidthRowLayoutItem(list, count)
		sessionActionButtonLayout[halfWidthRowLayoutItem.key] = halfWidthRowLayoutItem.node
		table.clear(list)
	end

	for _, item in items do
		if (item.width or ButtonWidth.Full) == ButtonWidth.Half then
			table.insert(list, item)
			if #list == 2 then
				flushHalfRow() -- inferred equivalent call
			end
		else
			flushHalfRow() -- inferred equivalent call

			count += 1
			sessionActionButtonLayout[item.name] = createShortcutButton(item, count, ButtonWidth.Full)
		end
	end
	flushHalfRow() -- inferred equivalent call

	return sessionActionButtonLayout
end

return buildSessionActionButtonLayout