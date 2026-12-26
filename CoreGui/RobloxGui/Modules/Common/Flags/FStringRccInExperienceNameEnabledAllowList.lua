local text = game:DefineFastString("RccInExperienceNameSettingsEnabledAllowList", "")

local set

return {
	isAllowListedUserId = function(p): boolean
		local text2 = tostring(p)

		if set == nil then
			set = {}
			for match in string.gmatch(text, "[^,]+") do
				set[match] = true
			end
		end

		return set[text2] == true
	end,
}