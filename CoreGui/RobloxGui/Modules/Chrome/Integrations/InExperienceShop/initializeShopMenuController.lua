local function initializeShopMenuController(object, event)
	event:connect(function(p)
		object:SetMenuIsOpen(p, "in_experience_shop")
	end)
end

return initializeShopMenuController