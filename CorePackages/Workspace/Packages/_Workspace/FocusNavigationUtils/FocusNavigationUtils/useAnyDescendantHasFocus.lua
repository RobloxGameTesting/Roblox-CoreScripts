local GuiService = game:GetService("GuiService")
local FocusNavigationUtils = script:FindFirstAncestor("FocusNavigationUtils")
local parent = FocusNavigationUtils.Parent
local React = require(parent.React)

local function hasFocus(ancestors): boolean
	local selectedCoreObject = GuiService.SelectedCoreObject
	if selectedCoreObject == nil or ancestors == nil then
		return false
	end

	if selectedCoreObject:FindFirstAncestorOfClass("CoreGui") == nil then
		return false
	end

	for _, ancestor in ancestors do
		if selectedCoreObject == ancestor or selectedCoreObject:IsDescendantOf(ancestor) then
			return true
		end
	end

	return false
end

local function useAnyDescendantHasFocus(list)
	local focus = hasFocus(list)
	local state, setState = React.useState(focus)

	React.useEffect(function()
		local selectedCoreObjectChangedConnection
		local ancestryChangedConnection

		if list ~= nil and #list > 0 then
			setState(hasFocus(list))
			selectedCoreObjectChangedConnection = GuiService:GetPropertyChangedSignal("SelectedCoreObject")
				:Connect(function()
					if ancestryChangedConnection then
						ancestryChangedConnection:Disconnect()
					end

					local focus = hasFocus(list)
					local selectedCoreObject = GuiService.SelectedCoreObject
					if focus and selectedCoreObject then
						ancestryChangedConnection = selectedCoreObject.AncestryChanged:Connect(function()
							if selectedCoreObject:FindFirstAncestorOfClass("CoreGui") == nil then
								ancestryChangedConnection:Disconnect()
								setState(hasFocus(list))
							end
						end)
					end

					setState(focus)
				end)
		else
			setState(false)
		end

		return function()
			if selectedCoreObjectChangedConnection then
				selectedCoreObjectChangedConnection:Disconnect()
			end
			if ancestryChangedConnection then
				ancestryChangedConnection:Disconnect()
			end
		end
	end, { list })

	return state
end

return useAnyDescendantHasFocus