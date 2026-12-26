local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local React = require(parent.React)
local SduiCoreSystem = require(parent.SduiCoreSystem)
local AppBlox = require(parent.AppBlox)
local Foundation = require(parent.Foundation)

local InfoTable = AppBlox.InfoTable
local View = Foundation.View
local getSduiComponentWrapper = SduiCoreSystem.getSduiComponentWrapper

local function SduiInfoTable(props)
	local layoutOrder = props.layoutOrder

	local children = {}
	local numColumns = if props.numColumns and props.numColumns > 0 then props.numColumns else 1
	local len = #props.items

	local rounded = math.ceil(len / numColumns)

	for i, componentConfig in props.items do
		local sduiComponentWrapper = getSduiComponentWrapper(componentConfig)

		local v = math.floor((i - 1) / rounded) + 1
		local v2 = (i - 1) % rounded + 1
		local selectionOrder = (v2 - 1) * numColumns + v

		children[i] = React.createElement(sduiComponentWrapper, {
			componentConfig = componentConfig,
			sduiContext = props.sduiContext,
			parentAnalyticsContext = props.analyticsContext,
			extraLocalProps = {
				numColumns = props.numColumns,
				isLastInSingleColumn = if numColumns == 1 then i == len else nil,
				selectionOrder = selectionOrder,
			},
		})
	end

	return React.createElement(View, {
		tag = if props.tag
			then {
				[props.tag] = true,
				["col size-full-0 auto-y"] = true,
			}
			else { ["col size-full-0 auto-y"] = true },
		LayoutOrder = layoutOrder,
	}, {
		Header = if props.headerComponent then React.cloneElement(props.headerComponent, { layoutOrder = 1 }) else nil,

		Content = React.createElement(InfoTable, {
			LayoutOrder = 2,
			numColumns = props.numColumns,
			gridTag = props.gridTag,
			items = children,
		}),
	})
end

return React.memo(SduiInfoTable)