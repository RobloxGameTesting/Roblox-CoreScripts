local CorePackages = game:GetService("CorePackages")

local React = require(CorePackages.Packages.React)

local InExperienceShop = require(CorePackages.Workspace.Packages.InExperienceShop)
local FFlagEnableFreeTrialTopBarChip = InExperienceShop.FFlagEnableFreeTrialTopBarChip
local freeTrialTopBarSlot = if FFlagEnableFreeTrialTopBarChip then InExperienceShop.FreeTrialTopBarSlot else nil

local Chrome = script.Parent.Parent.Parent.Parent.Chrome
local Enabled = require(CorePackages.Workspace.Packages.Chrome).Enabled

local FreeTrialChipHostView = require(script.Parent.FreeTrialChipHostView)

local function openInExperienceShop()
	if not Enabled() then
		return
	end
	if InExperienceShop.FFlagCenterInExperienceShopWindow then
		require(Chrome.Integrations.InExperienceShop.ShopWindowLayout).toggleInExperienceShopWindow()
	else
		local Constants = require(Chrome.ChromeShared.Unibar.Constants)
		require(Chrome.Service):toggleWindow(Constants.IN_EXPERIENCE_SHOP_ID)
	end
end

local function useFreeTrialChipHostViewModel(data)
	local maxWidth, setMaxWidth = React.useState(nil)

	if freeTrialTopBarSlot == nil then
		return nil
	end

	return {
		position = data.position,
		size = data.size,
		zIndex = if data.zIndex ~= nil then data.zIndex else 100,
		visible = data.visible,
		maxWidth = maxWidth,
		onAbsoluteSizeChanged = function(guiObject)
			local x = guiObject.AbsoluteSize.X
			if x > 0 and x ~= maxWidth then
				setMaxWidth(x)
			end
		end,
		onActivated = openInExperienceShop,
		slot = freeTrialTopBarSlot,
	}
end

return useFreeTrialChipHostViewModel