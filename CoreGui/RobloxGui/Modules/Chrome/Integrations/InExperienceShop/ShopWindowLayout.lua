local Chrome = script:FindFirstAncestor("Chrome")

local CorePackages = game:GetService("CorePackages")
local GuiService = game:GetService("GuiService")

local Service = require(Chrome.Service)
local ViewportUtil = require(Chrome.ChromeShared.Service.ViewportUtil)
local Constants = require(Chrome.ChromeShared.Unibar.Constants)

local FFlagCenterInExperienceShopWindow = require(CorePackages.Workspace.Packages.InExperienceShop.FFlagCenterInExperienceShopWindow)
local FFlagLogFreeTrialDotAndMenuItemClick = require(Chrome.Flags.FFlagLogFreeTrialDotAndMenuItemClick)

local done = false

local function getCenteredShopWindowPosition(): UDim2
	local screenSizeValue = ViewportUtil.screenSize:get()
	local y = GuiService.TopbarInset.Max.Y
	local y2 = screenSizeValue.Y - y
	local flag = screenSizeValue.X < 844 or y2 < 754
	local x = if flag then screenSizeValue.X else math.min(844, screenSizeValue.X)

	local v = if flag then y2 else math.min(754, y2)
	local xOffset = (screenSizeValue.X - x) / 2
	local yOffset = y + (y2 - v) / 2
	return UDim2.fromOffset(xOffset, yOffset)
end

local function applyInitialWindowPositionIfNeeded() -- 1 equivalent call inferred from this helper
	if not FFlagCenterInExperienceShopWindow or done then
		return
	end
	Service:updateWindowPosition(Constants.IN_EXPERIENCE_SHOP_ID, getCenteredShopWindowPosition())
	done = true
end

local function getStartingWindowPosition()
	if FFlagCenterInExperienceShopWindow then
		return getCenteredShopWindowPosition()
	end
	return nil
end

local function toggleInExperienceShopWindow() -- 1 equivalent call inferred from this helper
	if not Service:isWindowOpen(Constants.IN_EXPERIENCE_SHOP_ID) then
		applyInitialWindowPositionIfNeeded() -- inferred equivalent call
	end
	Service:toggleWindow(Constants.IN_EXPERIENCE_SHOP_ID)
end

local function openInExperienceShopWindow()
	local IN_EXPERIENCE_SHOP_ID = Constants.IN_EXPERIENCE_SHOP_ID
	if Service:isWindowOpen(IN_EXPERIENCE_SHOP_ID) then
		return
	end
	if Service:isIntegrationValid(IN_EXPERIENCE_SHOP_ID) then
		if FFlagLogFreeTrialDotAndMenuItemClick then
			require(script.Parent.trialIndicatorShopOpen).beginOutsideTrialIndicator()
		end
		Service:activate(IN_EXPERIENCE_SHOP_ID)
		if FFlagLogFreeTrialDotAndMenuItemClick then
			require(script.Parent.trialIndicatorShopOpen).finishOutsideTrialIndicator()
		end
		return
	end
	toggleInExperienceShopWindow() -- inferred equivalent call
end

return {
	MAX_WINDOW_WIDTH = 844,
	MAX_WINDOW_HEIGHT = 754,
	getCenteredShopWindowPosition = getCenteredShopWindowPosition,
	getStartingWindowPosition = getStartingWindowPosition,
	toggleInExperienceShopWindow = toggleInExperienceShopWindow,
	openInExperienceShopWindow = openInExperienceShopWindow,
}