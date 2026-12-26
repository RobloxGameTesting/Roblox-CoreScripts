local CoreGui = game:GetService("CoreGui")
local GuiService = game:GetService("GuiService")
local FocusNavigationUtils = script:FindFirstAncestor("FocusNavigationUtils")
local parent = FocusNavigationUtils.Parent
local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local FocusNavigationContext = ReactFocusNavigation.FocusNavigationContext

local function fn(duration: number, list, focusNavigation)
	local flag = #list == 0
	local connections = {}
	local threads = {}

	local function disconnect() -- 1 equivalent call inferred from this helper
		if not flag then
			flag = true
			for _, connection in connections do
				connection:Disconnect()
			end
		end
	end

	local function onFocusChange(_, _, flag) -- 2 equivalent calls inferred from this helper
		if flag then
			disconnect() -- inferred equivalent call
		end
	end

	local function focus(key: number) -- 1 equivalent call inferred from this helper
		local thread = task.delay(duration, function()
			if not flag then
				local selectedCoreObject = GuiService.SelectedCoreObject
				if selectedCoreObject then
					for _, ancestor in list do
						if selectedCoreObject == ancestor or selectedCoreObject:IsDescendantOf(ancestor) then
							onFocusChange(nil, nil, true) -- inferred equivalent call
							return
						end
					end
				end
				local instance = list[key]
				if instance and instance:IsDescendantOf(CoreGui) then
					focusNavigation:focusGuiObject(instance, false)
				end
				local v = if key > #list then 1 else key % #list + 1
				focus(v)
			end
		end)

		table.insert(threads, thread)
	end

	for _, item in list do
		table.insert(connections, item.SelectionChanged:Connect(onFocusChange))
	end
	focus(1) -- inferred equivalent call

	local function cancel()
		for _, thread in threads do
			task.cancel(thread)
		end
		table.clear(threads)
		onFocusChange(nil, nil, true) -- inferred equivalent call
	end
	return { cancel = cancel }
end

return function(list, duration: number)
	local focusNavigation = React.useContext(FocusNavigationContext)
	return React.useCallback(
		function()
			if focusNavigation then
				return fn(duration, list, focusNavigation)
			end
			return nil
		end,
		{ focusNavigation, list, duration }
	)
end