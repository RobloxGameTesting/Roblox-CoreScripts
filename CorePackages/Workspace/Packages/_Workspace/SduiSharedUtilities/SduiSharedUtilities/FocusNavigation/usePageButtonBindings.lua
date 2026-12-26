local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")
local parent = SduiSharedUtilities.Parent

local CollectionService = game:GetService("CollectionService")

local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local SduiFocusTags = require(script.Parent.SduiFocusTags)

local function usePageButtonBindings(p, p2, p3)
	local state, setState = React.useState(true)

	React.useEffect(function()
		local function updateSuppression()
			local found = false
			for _, instance in CollectionService:GetTagged(SduiFocusTags.SuppressBindings) do
				if p.current and instance:IsDescendantOf(p.current) then
					found = true
					break
				end
			end
			setState(not found)
		end

		updateSuppression()

		local connection = CollectionService:GetInstanceAddedSignal(SduiFocusTags.SuppressBindings)
			:Connect(updateSuppression)
		local connection2 = CollectionService:GetInstanceRemovedSignal(SduiFocusTags.SuppressBindings)
			:Connect(updateSuppression)

		return function()
			connection:Disconnect()
			connection2:Disconnect()
		end
	end, { p })

	local v = if state then p2 else {}
	local v2 = if state then p3 else {}

	local ref = React.useRef(nil)
	local eventMap = ReactFocusNavigation.useEventMap(v, ref)
	local eventHandlerMap = ReactFocusNavigation.useEventHandlerMap(v2, eventMap)

	return eventHandlerMap
end

return usePageButtonBindings