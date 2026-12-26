local Chrome = script:FindFirstAncestor("Chrome")

local CorePackages = game:GetService("CorePackages")
local GuiService = game:GetService("GuiService")

local React = require(CorePackages.Packages.React)
local ReactUtils = require(CorePackages.Packages.ReactUtils)
local Signals = require(CorePackages.Packages.Signals)
local useEventConnection = ReactUtils.useEventConnection
local Service = require(Chrome.Service)
local ViewportUtil = require(Chrome.ChromeShared.Service.ViewportUtil)
local closeWindowBesideSideSheet = require(Chrome.Integrations.closeWindowBesideSideSheet)
local WindowSizeSignal = require(Chrome.ChromeShared.Service.WindowSizeSignal)
local Constants = require(Chrome.ChromeShared.Unibar.Constants)

local InExperienceSideSheet = require(CorePackages.Workspace.Packages.InExperienceSideSheet)
local FFlagKeepSideSheetOpenBesideMenu = InExperienceSideSheet.Flags.FFlagKeepSideSheetOpenBesideMenu

local InExperienceShop = require(CorePackages.Workspace.Packages.InExperienceShop)
local ShopContainer = InExperienceShop.ShopContainer

local function ShopChromeWrapper(props)
	local windowSize = props.windowSize
	local fullScreen, setFullScreen = React.useState(false)

	local callback = React.useCallback(function(vector: Vector2)
		local y = GuiService.TopbarInset.Max.Y
		if FFlagKeepSideSheetOpenBesideMenu then
			local besideSideSheetWindowArea = InExperienceSideSheet.getBesideSideSheetWindowArea()
			if besideSideSheetWindowArea then
				windowSize:requestSize(besideSideSheetWindowArea.size.X, besideSideSheetWindowArea.size.Y, true)
				setFullScreen(false)
				return
			end
		end
		local flag = vector.X < props.maxWindowWidth or vector.Y - y < props.maxWindowHeight
		if flag then
			windowSize:requestSize(vector.X, vector.Y - y)
		else
			windowSize:requestSize(
				math.min(props.maxWindowWidth, vector.X),
				math.min(props.maxWindowHeight, vector.Y - y)
			)
		end
		setFullScreen(flag)
	end, { windowSize, props.maxWindowWidth, props.maxWindowHeight })

	useEventConnection(GuiService:GetPropertyChangedSignal("TopbarInset"), function()
		callback(ViewportUtil.screenSize:get())
	end)

	React.useEffect(function()
		local screenSizeConnection = ViewportUtil.screenSize:connect(callback)
		local effect
		if FFlagKeepSideSheetOpenBesideMenu then
			effect = Signals.createEffect(function(p)
				InExperienceSideSheet.getBesideSideSheetWindowArea(p)
				callback(ViewportUtil.screenSize:get())
			end)
		else
			callback(ViewportUtil.screenSize:get())
		end
		return function()
			screenSizeConnection:disconnect()
			if FFlagKeepSideSheetOpenBesideMenu and effect then
				effect()
			end
		end
	end, { callback })

	local toggleWindow = React.useCallback(function()
		if FFlagKeepSideSheetOpenBesideMenu then
			closeWindowBesideSideSheet(Constants.IN_EXPERIENCE_SHOP_ID)
		else
			Service:toggleWindow(Constants.IN_EXPERIENCE_SHOP_ID)
		end
	end, {})

	return React.createElement(ShopContainer, {
		fullScreen = fullScreen,
		toggleWindow = toggleWindow,
	})
end

return ShopChromeWrapper