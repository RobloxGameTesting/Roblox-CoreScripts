local AppStorageService = game:GetService("AppStorageService")

local AvatarExperienceControlBar = script:FindFirstAncestor("AvatarExperienceControlBar")
local parent = AvatarExperienceControlBar.Parent
local React = require(parent.React)

local flag = false

local function useMeProfileEntryTooltip(flag2: boolean, p: string?)
	local state, setState = React.useState(nil)

	React.useEffect(function()
		if not flag2 then
			setState(nil)
			return
		end
		if flag then
			setState(nil)
			return
		end
		local success, result = pcall(function()
			return AppStorageService:GetItem("MeProfileEntryTooltipShown")
		end)
		setState(if not success or result ~= "1" then p else nil)
	end, { flag2, p })

	local onShown = React.useCallback(function()
		if flag then
			return
		end

		flag = true
		pcall(function()
			AppStorageService:SetItem("MeProfileEntryTooltipShown", "1")
			AppStorageService:Flush()
		end)
	end, {})

	local showTooltip = flag2 and p ~= nil and state == p
	local dismiss = React.useCallback(function()
		if showTooltip then
			onShown()
		end
		setState(nil)
	end, { showTooltip, onShown })

	return {
		showTooltip = showTooltip,
		onShown = onShown,
		dismiss = dismiss,
	}
end

return useMeProfileEntryTooltip