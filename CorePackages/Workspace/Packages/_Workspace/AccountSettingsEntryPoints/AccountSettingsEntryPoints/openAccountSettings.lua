local parent = script.Parent
local parent2 = parent.Parent

local ArgCheck = require(parent2.ArgCheck)
local AppCommonLib = require(parent2.AppCommonLib)
local isTenFootInterface = AppCommonLib.isTenFootInterface
local IsVRAppBuild = AppCommonLib.IsVRAppBuild

local GetFFlagAccountSettingsEntryPointsXRLeaveConfirmation = require(parent2.SharedFlags).GetFFlagAccountSettingsEntryPointsXRLeaveConfirmation

local FFlagAccountSettingsEntryPointsOpenedCounter = require(parent.Flags.FFlagAccountSettingsEntryPointsOpenedCounter)
local AccountSettingsPage = require(parent.AccountSettingsPage)
local LeaveRobloxConfirmation = require(parent.LeaveRobloxConfirmation)
local WebViewWindow = require(parent.WebViewWindow)
local logOpened = require(parent.logOpened)

local function supportsWebViews()
	return require(parent2.UniversalAppPolicy).getAppFeaturePolicies().getWebViewSupport()
end

local function isInApp(): boolean
	return game.GameId == 0
end

local function getPresentation(data)
	local internal = data and data.internal
	if internal and internal.presentation then
		return internal.presentation
	end
	if (data and data.isConsole or isTenFootInterface)() then
		return "QrCode"
	end

	if (data and data.isXR or IsVRAppBuild)() then
		return "ExternalBrowser"
	end
	return (data and data.supportsWebViews or supportsWebViews)() and "Webview" or "QrCode"
end

local function openExternalUrl(p: string)
	local default = require(parent2.LinkingProtocol).LinkingProtocol.default
	default:openURL(p):andThen(function(p2)
		if p2 == false then
			default:openURL(p)
		end
	end)
end

local function openAccountSettings(p, p2, data)
	ArgCheck.isType(p2, "table", "openAccountSettings options")
	local v = if type(p2) == "table" then p2 else {}
	ArgCheck.isNonEmptyString(v.surfaceKey, "options.surfaceKey")

	local onClosed = v.onClosed
	local presentation = getPresentation(data)
	if FFlagAccountSettingsEntryPointsOpenedCounter then
		(data and data.logOpened or logOpened)(p, v.surfaceKey, presentation)
	end
	if presentation == "QrCode" then
		local fn = data and data.showQrCode or require(parent.QrCodePresenter).show
		fn(p, onClosed)
	elseif presentation == "ExternalBrowser" then
		local openExternalUrl2 = data and data.openExternalUrl or openExternalUrl

		local function close() -- 2 equivalent calls inferred from this helper
			if onClosed then
				onClosed()
			end
		end
		if (data and data.isLeaveConfirmationEnabled or GetFFlagAccountSettingsEntryPointsXRLeaveConfirmation)() then
			(data and data.confirmLeave or LeaveRobloxConfirmation.confirm)(function()
				openExternalUrl2(AccountSettingsPage.getUrl(p))
				close() -- inferred equivalent call
			end, close)
		else
			openExternalUrl2(AccountSettingsPage.getUrl(p))
			close() -- inferred equivalent call
		end
	else
		local v2 = data and data.webViewWindow or WebViewWindow.getDefault()
		v2.open(AccountSettingsPage.getUrl(p), AccountSettingsPage.getTitle(p), {
			windowType = (data and data.isInApp or isInApp)() and "Fullscreen" or "Dialog",
			onClosed = onClosed,
		})
	end
end

return openAccountSettings