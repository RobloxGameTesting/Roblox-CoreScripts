local FocusNavigationUtils = script:FindFirstAncestor("FocusNavigationUtils")
local parent = FocusNavigationUtils.Parent
local React = require(parent.React)
local getFirstFocusableDescendant = require(script.Parent.getFirstFocusableDescendant)

local function safeDisconnect(connection) -- 5 equivalent calls inferred from this helper
	if connection then
		connection:Disconnect()
	end
end

local function useFirstFocusableDescendantRef(instance)
	local ref = React.useRef(nil)

	React.useEffect(function()
		local selectableChangedConnection
		local descendantAddedConnection
		local ancestryChangedConnection

		local function updateFirstFocusable(instance)
			safeDisconnect(selectableChangedConnection) -- inferred equivalent call
			safeDisconnect(ancestryChangedConnection) -- inferred equivalent call
			local firstFocusableDescendant = getFirstFocusableDescendant(instance)
			if firstFocusableDescendant then
				selectableChangedConnection = firstFocusableDescendant:GetPropertyChangedSignal("Selectable")
					:Connect(function()
						updateFirstFocusable(instance)
					end)

				ancestryChangedConnection = firstFocusableDescendant.AncestryChanged:Connect(function()
					updateFirstFocusable(instance)
				end)
			end
			ref.current = firstFocusableDescendant
		end

		if instance then
			updateFirstFocusable(instance)
			descendantAddedConnection = instance.DescendantAdded:Connect(function()
				updateFirstFocusable(instance)
			end)
		else
			ref.current = nil
		end

		return function()
			safeDisconnect(selectableChangedConnection) -- inferred equivalent call
			safeDisconnect(descendantAddedConnection) -- inferred equivalent call
			safeDisconnect(ancestryChangedConnection) -- inferred equivalent call
		end
	end, { instance })

	return ref
end

return useFirstFocusableDescendantRef