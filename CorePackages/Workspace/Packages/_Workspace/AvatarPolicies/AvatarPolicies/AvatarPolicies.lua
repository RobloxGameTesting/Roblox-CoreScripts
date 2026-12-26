local function AvatarPolicies(options)
	return {
		getAvatarHeaderIcon = function()
			return options.AvatarHeaderIcon or "LuaApp/icons/ic-back"
		end,
		getAvatarEditorShowBuyRobuxOnTopBar = function()
			return options.AvatarEditorShowBuyRobuxOnTopBar or false
		end,
		getCustomOutfitNames = function()
			if options.CustomCostumeNames ~= nil then
				return options.CustomCostumeNames
			end
			return true
		end,
	}
end

return AvatarPolicies