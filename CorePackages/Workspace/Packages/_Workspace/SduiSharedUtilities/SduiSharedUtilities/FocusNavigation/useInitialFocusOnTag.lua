local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")
local parent = SduiSharedUtilities.Parent

local CollectionService = game:GetService("CollectionService")

local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local Responsive = require(parent.Responsive)
local FFlagLuaAppMediaGalleryGamepadSupport = require(parent.SharedFlags).FFlagLuaAppMediaGalleryGamepadSupport

local function useInitialFocusOnTag(tag: string, p)
	local isDirectional = if FFlagLuaAppMediaGalleryGamepadSupport
		then Responsive.useLastInput() == Responsive.Input.Directional
		else Responsive.usePreferredInput() == Responsive.Input.Directional
	local focusGuiObject = ReactFocusNavigation.useFocusGuiObject()
	local ref = React.useRef(false)

	React.useEffect(function()
		if not isDirectional then
			return
		end

		local current = p.current
		if not current then
			return
		end

		for _, instance in CollectionService:GetTagged(tag) do
			if not ref.current and instance:IsDescendantOf(current) then
				ref.current = true
				focusGuiObject(instance)
				return
			end
		end

		local connection = CollectionService:GetInstanceAddedSignal(tag):Connect(function(instance)
			if not ref.current and current and instance:IsDescendantOf(current) then
				ref.current = true
				focusGuiObject(instance)
			end
		end)

		return function()
			connection:Disconnect()
		end
	end, { isDirectional, tag, focusGuiObject })
end

return useInitialFocusOnTag