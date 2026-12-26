local AppBlox = script:FindFirstAncestor("AppBlox")
local parent = AppBlox.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local View = Foundation.View
local Divider = Foundation.Divider
local Icon = Foundation.Icon
local Enums = Foundation.Enums

local function fn() end

local v = { affordance = Enums.StateLayerAffordance.None }

local function InfoTableCell(props)
	local numColumns = props.numColumns or 1
	local flag = numColumns == 1

	local selectable = props.selectable ~= false
	local selection = React.useMemo(function()
		if not selectable then
			return nil
		end
		return { Selectable = true, SelectionOrder = props.selectionOrder }
	end, { selectable, props.selectionOrder })

	return React.createElement(View, {
		tag = "col size-full-0 auto-y",
		onActivated = props.onActivated or (if selectable then fn else nil),
		selection = selection,
		stateLayer = if selectable and not props.onActivated then v else nil,
		testId = props.testId,
	}, {
		TopDivider = if not flag then React.createElement(Divider, { LayoutOrder = 1 }) else nil,
		LabelValueContainer = React.createElement(View, {
			LayoutOrder = 2,
			tag = {
				["row size-full-0 auto-y flex-x-between gap-medium padding-y-large"] = flag,
				["col size-full-0 auto-y padding-y-medium"] = not flag,
			},
		}, {
			Label = props.labelComponent,
			ValueContainer = React.createElement(View, {
				LayoutOrder = 2,
				tag = {
					["row size-0-full auto-xy fill align-x-right"] = flag,
					["row size-full-0 auto-y"] = not flag,
				},
			}, {
				Value = props.valueComponent,
				ChevronIcon = if props.onActivated
					then React.createElement(Icon, { name = Enums.IconName.ChevronSmallRight })
					else nil,
			}),
		}),

		BottomDivider =
			if not props.isLastInSingleColumn and flag then React.createElement(Divider, {
				LayoutOrder = 3,
			}) else nil,
	})
end

return React.memo(InfoTableCell)