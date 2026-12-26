local GuiService = game:GetService("GuiService")
local FocusNavigationUtils = script:FindFirstAncestor("FocusNavigationUtils")
local parent = FocusNavigationUtils.Parent
local React = require(parent.React)
local isFocusInContainer = require(script.Parent.isFocusInContainer)

local function useDescendantHasFocus(p)
	local focusInContainer = isFocusInContainer(p)
	local state, setState = React.useState(focusInContainer)

	React.useEffect(function()
		local selectedCoreObjectChangedConnection
		local ancestryChangedConnection

		if p then
			setState(isFocusInContainer(p))
			selectedCoreObjectChangedConnection = GuiService:GetPropertyChangedSignal("SelectedCoreObject")
				:Connect(function()
					if ancestryChangedConnection then
						ancestryChangedConnection:Disconnect()
					end

					local focusInContainer = isFocusInContainer(p)
					local selectedCoreObject = GuiService.SelectedCoreObject
					if focusInContainer and selectedCoreObject then
						ancestryChangedConnection = selectedCoreObject.AncestryChanged:Connect(function()
							if selectedCoreObject:FindFirstAncestorOfClass("CoreGui") == nil then
								ancestryChangedConnection:Disconnect()
								setState(isFocusInContainer(p))
							end
						end)
					end

					setState(focusInContainer)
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
	end, { p })

	return state
end

return useDescendantHasFocus