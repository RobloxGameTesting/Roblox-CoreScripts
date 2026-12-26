local ProfileQRCode = script:FindFirstAncestor("ProfileQRCode")
local parent = ProfileQRCode.Parent

local AppStorageService = game:GetService("AppStorageService")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")
local IXPService = game:GetService("IXPService")

local Localization = require(parent.Localization)
local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local SocialCommon = require(parent.SocialCommon)
local UIBlox = require(parent.UIBlox)
local UniversalAppPolicy = require(parent.UniversalAppPolicy)
local AppUserLayers = require(parent.ExperimentLayers).AppUserLayers
local FocusNavigationUtils = require(parent.FocusNavigationUtils)

local HeaderBar = UIBlox.App.Bar.HeaderBar
local IconButton = UIBlox.App.Button.IconButton
local IconSize = UIBlox.App.ImageSet.Enum.IconSize
local Images = UIBlox.App.ImageSet.Images
local TooltipOrientation = UIBlox.App.Dialog.Enum.TooltipOrientation
local withTooltip = UIBlox.App.Dialog.TooltipV2.withTooltip
local makeBackButton = require(parent.AppHeaderBar).makeBackButton

local ExternalEventConnection = RoactUtils.ExternalEventConnection
local InputUtilities = SocialCommon.Utils.InputUtilities

local EventNames = require(ProfileQRCode.Analytics.EventNames)
local TextKeys = require(ProfileQRCode.Common.TextKeys)

local useAnalytics = require(ProfileQRCode.Analytics.useAnalytics)
local useAppPolicy = UniversalAppPolicy.useAppPolicy

local useLocalization = Localization.Hooks.useLocalization
local useLastInputMode = FocusNavigationUtils.useLastInputMode
local FFlagProfileQRCodeFixFocusNavigation = require(ProfileQRCode.Flags.FFlagProfileQRCodeFixFocusNavigation)
local FFlagProfileQRCodeGamepadBackFix = require(ProfileQRCode.Flags.FFlagProfileQRCodeGamepadBackFix)

local function getTooltipWasShown(appStorageService): boolean -- 1 equivalent call inferred from this helper
	appStorageService = appStorageService or AppStorageService
	assert(appStorageService ~= nil, "AppStorageService is not nil")

	local success, result = pcall(function()
		return appStorageService:GetItem("QrCodeScannerTooltipSeen")
	end)

	if not success or result == nil then
		return false
	end

	return result == "true"
end

local function setTooltipWasShown(appStorageService, tooltipWasShown: boolean) -- 1 equivalent call inferred from this helper
	appStorageService = appStorageService or AppStorageService
	assert(appStorageService ~= nil, "AppStorageService is not nil")

	pcall(function()
		appStorageService:SetItem("QrCodeScannerTooltipSeen", tostring(tooltipWasShown))
		appStorageService:Flush()
	end)
end

local function ProfileQRCodeTopBar(props)
	local isFocus = if FFlagProfileQRCodeFixFocusNavigation then useLastInputMode() == "Focus" else nil
	local analytics = useAnalytics()
	local localization = useLocalization({
		title = TextKeys.Title,
		tooltipBodyText = TextKeys.TooltipText,
		tooltipHeaderText = TextKeys.TooltipTitle,
	})

	local appPolicy = useAppPolicy(function(p)
		return p.getFriendCodeQrCodeScannerEnabled()
	end)

	local active, setActive = React.useState(false)
	React.useEffect(function()
		local tooltipWasShown = getTooltipWasShown(props.appStorageService) -- inferred equivalent call
		setActive(not tooltipWasShown)
		if not tooltipWasShown then
			analytics.fireEvent(EventNames.QRCodeScannerTooltipShown)
		end
	end, {})

	local callback = React.useCallback(function(p)
		if InputUtilities.isActivationInput(p) and active then
			setActive(false)
			setTooltipWasShown(props.appStorageService, true) -- inferred equivalent call
		end
	end, { active })

	local onActivated = React.useCallback(function()
		IXPService:LogUserLayerExposure(AppUserLayers.ProfileQRCodeScannerLayer)
		analytics.fireEvent(EventNames.QRCodeScannerOpened)
		props.openQrCodeScanner()
	end, { props.openQrCodeScanner })

	local tooltipBodyText = localization.tooltipBodyText
	local tooltipHeaderText = localization.tooltipHeaderText

	local callback2 = React.useCallback(function()
		local texts = {
			bodyText = tooltipBodyText,
			headerText = tooltipHeaderText,
		}

		local v = {
			active = active,
			DisplayOrder = 10,
			guiTarget = CoreGui,
			preferredOrientation = TooltipOrientation.Bottom,
		}

		return withTooltip(texts, v, function(onAbsolutePositionChanged)
			return React.createElement(IconButton, {
				icon = Images["icons/actions/scan"],
				iconSize = IconSize.Medium,
				onActivated = onActivated,
				size = UDim2.fromOffset(0, 0),
				onAbsolutePositionChanged = onAbsolutePositionChanged,
				[React.Change.AbsoluteSize] = onAbsolutePositionChanged,
			}, {
				InputBeganConnection = React.createElement(ExternalEventConnection, {
					event = UserInputService.InputBegan,
					callback = callback,
				}),
			})
		end)
	end, { onActivated, appPolicy, active, tooltipBodyText, tooltipHeaderText })

	local backButton = makeBackButton(props.onClose)

	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 56),
		LayoutOrder = props.layoutOrder,
		ZIndex = 2,
	}, {
		headerBar = React.createElement(HeaderBar, {
			isSecondary = true,
			title = localization.title,
			backgroundTransparency = 1,
			barHeight = 56,

			renderLeft = if FFlagProfileQRCodeGamepadBackFix or not ((not FFlagProfileQRCodeFixFocusNavigation or isFocus) and FFlagProfileQRCodeFixFocusNavigation)
				then backButton
				else nil,

			renderRight = if appPolicy then callback2 else nil,
		}),
	})
end

return ProfileQRCodeTopBar