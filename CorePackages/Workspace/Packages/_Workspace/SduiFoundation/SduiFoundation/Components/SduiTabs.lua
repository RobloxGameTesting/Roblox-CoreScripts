local SduiFoundation = script:FindFirstAncestor("SduiFoundation")
local parent = SduiFoundation.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local Tabs = Foundation.Tabs

local function compact(tabs)
	local result = {}
	for i = 1, table.maxn(tabs) do
		local tab = tabs[i]
		if tab ~= nil then
			table.insert(result, { id = tab.id, text = tab.text, isDisabled = tab.isDisabled })
		end
	end
	return result
end

local function SduiTabs(props)
	local tabs = props.tabs
	local tabs2 = React.useMemo(function()
		return compact(tabs or {})
	end, { tabs })

	local onActivated = props.onActivated
	local onActivated2 = React.useCallback(function(value)
		if onActivated then
			local v = { value = value }
			onActivated(nil, nil, v)
		end
	end, { onActivated })

	return React.createElement(Tabs, {
		tabs = tabs2,
		activeTabId = if props.activeTabId ~= "" then props.activeTabId else nil,
		defaultActiveTabId = props.defaultActiveTabId,
		onActivated = onActivated2,
		size = props.size,
		fillBehavior = props.fillBehavior,
		LayoutOrder = props.layoutOrder,
		AnchorPoint = props.anchorPoint,
		Position = props.position,
		ZIndex = props.zIndex,
		testId = props.testId,
	})
end

return React.memo(SduiTabs)