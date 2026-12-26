local Chrome = script:FindFirstAncestor("Chrome")

local CorePackages = game:GetService("CorePackages")

local Signals = require(CorePackages.Packages.Signals)
local InExperienceSideSheet = require(CorePackages.Workspace.Packages.InExperienceSideSheet)

local Service = require(Chrome.Service)
local Constants = require(Chrome.ChromeShared.Unibar.Constants)

local getSideSheetVisibility = InExperienceSideSheet.getSideSheetVisibility

local list = {
	Constants.IN_EXPERIENCE_SHOP_ID,
	Constants.AVATAR_SWITCHER_ID,
}

local currentValue

local function bindCloseShopAndAvatarSwitcherOnSideSheet()
	local function canToggleWindow(key: string): boolean -- 1 equivalent call inferred from this helper
		local entry = Service:integrations()[key]
		local components = if entry then entry.components else nil
		return components ~= nil and components.Window ~= nil
	end

	local function closeIfOpen(p: string) -- 1 equivalent call inferred from this helper
		if not canToggleWindow(p) or not Service:isWindowOpen(p) then -- inferred equivalent call
			return
		end

		Service:toggleWindow(p)
	end

	local effect = Signals.createEffect(function(p)
		if not getSideSheetVisibility(p) then
			return
		end
		for _, item in list do
			closeIfOpen(item) -- inferred equivalent call
		end
	end)

	local function fn()
		if currentValue == fn then
			currentValue = nil
		end
		effect()
	end
	currentValue = fn

	return fn
end

return bindCloseShopAndAvatarSwitcherOnSideSheet