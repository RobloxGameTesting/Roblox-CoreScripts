local Chrome = script:FindFirstAncestor("Chrome")

local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")
local GuiService = game:GetService("GuiService")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local React = require(CorePackages.Packages.React)
local ReactUtils = require(CorePackages.Packages.ReactUtils)
local Signals = require(CorePackages.Packages.Signals)
local useEventConnection = ReactUtils.useEventConnection
local Foundation = require(CorePackages.Packages.Foundation)
local Service = require(Chrome.Service)
local ViewportUtil = require(Chrome.ChromeShared.Service.ViewportUtil)
local closeWindowBesideSideSheet = require(Chrome.Integrations.closeWindowBesideSideSheet)
local WindowSizeSignal = require(Chrome.ChromeShared.Service.WindowSizeSignal)
local Constants = require(Chrome.ChromeShared.Unibar.Constants)

local InExperienceSideSheet = require(CorePackages.Workspace.Packages.InExperienceSideSheet)
local FFlagKeepSideSheetOpenBesideMenu = InExperienceSideSheet.Flags.FFlagKeepSideSheetOpenBesideMenu

local AvatarSwitcher = require(CorePackages.Workspace.Packages.AvatarSwitcher)
local AvatarSwitcherContainer = AvatarSwitcher.Components.AvatarSwitcherContainer

local FFlagAvatarWorkshopReplacesAvatarSwitcher = require(CorePackages.Workspace.Packages.SharedFlags).FFlagAvatarWorkshopReplacesAvatarSwitcher

local avatarWorkshopWindow = if FFlagAvatarWorkshopReplacesAvatarSwitcher
	then require(CorePackages.Workspace.Packages.AvatarWorkshop).Components.AvatarWorkshopWindow
	else nil

local function shouldUseVerticalLayout(vector: UDim2): boolean -- 2 equivalent calls inferred from this helper
	return vector.X.Offset / vector.Y.Offset < 1.2
end

local function AvatarSwitcherChromeWrapper(props)
	local windowSize = props.windowSize
	local verticalLayout, setVerticalLayout = React.useState(shouldUseVerticalLayout(windowSize:get())) -- inferred equivalent call
	local paddingxlargepaddingbottomxlargepaddingtopmedium, setPaddingxlargepaddingbottomxlargepaddingtopmedium = React.useState(false)

	local SettingsHub = require(RobloxGui.Modules.Settings.SettingsHub)

	local callback = React.useCallback(function(vector: Vector2)
		local y = GuiService.TopbarInset.Max.Y
		if FFlagKeepSideSheetOpenBesideMenu then
			local besideSideSheetWindowArea = InExperienceSideSheet.getBesideSideSheetWindowArea()
			if besideSideSheetWindowArea then
				windowSize:requestSize(besideSideSheetWindowArea.size.X, besideSideSheetWindowArea.size.Y, true)
				setPaddingxlargepaddingbottomxlargepaddingtopmedium(false)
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
		setPaddingxlargepaddingbottomxlargepaddingtopmedium(flag)
	end, { windowSize, props.maxWindowWidth, props.maxWindowHeight, paddingxlargepaddingbottomxlargepaddingtopmedium })

	useEventConnection(GuiService:GetPropertyChangedSignal("TopbarInset"), function()
		callback(ViewportUtil.screenSize:get())
	end)

	React.useEffect(function()
		local screenSizeConnection = ViewportUtil.screenSize:connect(callback)
		local connection = windowSize:connect(function(vector)
			setVerticalLayout(shouldUseVerticalLayout(vector)) -- inferred equivalent call
		end)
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
			connection:disconnect()
			if FFlagKeepSideSheetOpenBesideMenu and effect then
				effect()
			end
		end
	end, { callback })

	if FFlagAvatarWorkshopReplacesAvatarSwitcher and avatarWorkshopWindow then
		return React.createElement(Foundation.View, {
			tag = {
				["size-full"] = true,
				["padding-x-large padding-bottom-xlarge padding-top-medium"] = paddingxlargepaddingbottomxlargepaddingtopmedium,
			},
		}, {
			AvatarWorkshopWindow = React.createElement(avatarWorkshopWindow, {
				verticalLayout = verticalLayout,
				onClose = function()
					if FFlagKeepSideSheetOpenBesideMenu then
						closeWindowBesideSideSheet(Constants.AVATAR_SWITCHER_ID)
					else
						Service:toggleWindow(Constants.AVATAR_SWITCHER_ID)
					end
				end,
				getRespawnBehaviour = SettingsHub.GetRespawnBehaviour,
				respawnBehaviorChangedEvent = SettingsHub.RespawnBehaviourChangedEvent,
			}),
		})
	end

	return React.createElement(Foundation.View, {
		tag = `size-full {paddingxlargepaddingbottomxlargepaddingtopmedium and "padding-x-large padding-top-medium padding-bottom-xlarge" or ""}`,
	}, {
		AvatarSwitcherContainer = React.createElement(AvatarSwitcherContainer, {
			getRespawnBehaviour = SettingsHub.GetRespawnBehaviour,
			respawnBehaviorChangedEvent = SettingsHub.RespawnBehaviourChangedEvent,
			toggleWindow = function()
				if FFlagKeepSideSheetOpenBesideMenu then
					closeWindowBesideSideSheet(Constants.AVATAR_SWITCHER_ID)
				else
					Service:toggleWindow(Constants.AVATAR_SWITCHER_ID)
				end
			end,
			verticalLayout = verticalLayout,
		}),
	})
end

return AvatarSwitcherChromeWrapper