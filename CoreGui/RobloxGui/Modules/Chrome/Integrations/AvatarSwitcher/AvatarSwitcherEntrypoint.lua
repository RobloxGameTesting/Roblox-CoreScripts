local Chrome = script:FindFirstAncestor("Chrome")

local CorePackages = game:GetService("CorePackages")
local HttpRbxApiService = game:GetService("HttpRbxApiService")
local HttpService = game:GetService("HttpService")
local StarterGui = game:GetService("StarterGui")

local React = require(CorePackages.Packages.React)
local Service = require(Chrome.Service)
local ChromeUtils = require(Chrome.ChromeShared.Service.ChromeUtils)
local MappedSignal = ChromeUtils.MappedSignal
local WindowSizeSignal = require(Chrome.ChromeShared.Service.WindowSizeSignal)
local Constants = require(Chrome.ChromeShared.Unibar.Constants)
local AvatarSwitcherChromeWrapper = require(Chrome.Integrations.AvatarSwitcher.AvatarSwitcherChromeWrapper)
local AvatarSwitcherIcon = require(Chrome.Integrations.AvatarSwitcher.AvatarSwitcherIcon)
local Url = require(CorePackages.Workspace.Packages.Http).Url

local Chrome2 = require(CorePackages.Workspace.Packages.Chrome)
local SideSheetOpenBehavior = Chrome2.Enums.SideSheetOpenBehavior
local SideSheetPlacement = Chrome2.Enums.SideSheetPlacement

local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagKeepSideSheetOpenBesideMenu = SharedFlags.FFlagKeepSideSheetOpenBesideMenu
local FFlagChromeWindowSignalConstraintsToggle = SharedFlags.FFlagChromeWindowSignalConstraintsToggle
local FFlagRemoveAvatarSwitcherIfUnsupported = SharedFlags.FFlagRemoveAvatarSwitcherIfUnsupported
local FFlagAvatarWorkshopReplacesAvatarSwitcher = SharedFlags.FFlagAvatarWorkshopReplacesAvatarSwitcher

local mappedSignal = MappedSignal.new(Service:onIntegrationStatusChanged(), function()
	return Service:isWindowOpen(Constants.AVATAR_SWITCHER_ID)
end)

local text = if FFlagRemoveAvatarSwitcherIfUnsupported
	then Url.AVATAR_URL .. "v2/avatar/experience/get-experience-avatar-support"
	else nil

local windowSizeSignal = if FFlagChromeWindowSignalConstraintsToggle
	then WindowSizeSignal.new(844, 754, false, true)
	else WindowSizeSignal.new(844, 754, false)

local coreGuiEnabled = StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.All)
	or StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.AvatarSwitcher)

local function getInitialAvailability() -- 1 equivalent call inferred from this helper
	if coreGuiEnabled and not FFlagRemoveAvatarSwitcherIfUnsupported then
		return Service.AvailabilitySignal.Available
	end
	return Service.AvailabilitySignal.Unavailable
end

local result = Service:register({
	initialAvailability = getInitialAvailability(), -- inferred equivalent call
	id = Constants.AVATAR_SWITCHER_ID,
	label = FFlagAvatarWorkshopReplacesAvatarSwitcher and "CommonUI.Features.Label.Avatar"
		or "Feature.AvatarSwitcher.Heading.SwitchAvatar",

	sideSheetPlacement = SideSheetPlacement.AboveFold,
	sideSheetOpenBehavior = if FFlagKeepSideSheetOpenBesideMenu then SideSheetOpenBehavior.WindowBesideSheet else nil,
	activated = function(_)
		Service:toggleWindow(Constants.AVATAR_SWITCHER_ID)
	end,
	isActivated = mappedSignal,
	cachePosition = true,
	draggable = true,
	windowSize = windowSizeSignal,
	components = {
		Icon = function()
			return React.createElement(AvatarSwitcherIcon, { isActive = mappedSignal })
		end,

		Window = function()
			return React.createElement(AvatarSwitcherChromeWrapper, {
				windowSize = windowSizeSignal,
				maxWindowWidth = 844,
				maxWindowHeight = 754,
			})
		end,
	},
})

local flag = not FFlagRemoveAvatarSwitcherIfUnsupported

local function updateAvatarSwitcherAvailability() -- 2 equivalent calls inferred from this helper
	if coreGuiEnabled and flag then
		result.availability:available()
	else
		if Service:isWindowOpen(Constants.AVATAR_SWITCHER_ID) then
			Service:toggleWindow(Constants.AVATAR_SWITCHER_ID)
		end
		result.availability:unavailable()
	end
end

ChromeUtils.setCoreGuiAvailability(result, Enum.CoreGuiType.AvatarSwitcher, function(p)
	coreGuiEnabled = p
	updateAvatarSwitcherAvailability() -- inferred equivalent call
end)

if FFlagRemoveAvatarSwitcherIfUnsupported then
	task.spawn(function()
		if not game:IsLoaded() then
			game.Loaded:Wait()
		end

		local success, result = pcall(function()
			local asyncFullUrl = HttpRbxApiService:GetAsyncFullUrl(text)
			return HttpService:JSONDecode(asyncFullUrl)
		end)

		if success and result and result.experienceAvatarSupportType ~= 0 then
			flag = true
			updateAvatarSwitcherAvailability() -- inferred equivalent call
		end
	end)
end

return result