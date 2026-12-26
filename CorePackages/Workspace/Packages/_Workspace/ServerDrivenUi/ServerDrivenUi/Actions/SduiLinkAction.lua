local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local RobloxAppEnums = require(parent.RobloxAppEnums)
local AppPage = RobloxAppEnums.AppPage
local UniversalAppPolicy = require(parent.UniversalAppPolicy)
local getAppFeaturePolicies = UniversalAppPolicy.getAppFeaturePolicies
local deepLinkSource = require(parent.LinkingProtocol).Enums.DeepLinkSource

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiActionType = SduiCoreSystem.SduiActionType
local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType
local SduiCounterName = SduiCoreSystem.SduiErrors.SduiCounterName

local openSduiWebLink = require(ServerDrivenUi.Actions.openSduiWebLink)

local SharedFlags = require(parent.SharedFlags)
local FFlagSduiLinkActionSharedWebLink = SharedFlags.FFlagSduiLinkActionSharedWebLink

local function isWebViewSupported() -- 1 equivalent call inferred from this helper
	return getAppFeaturePolicies().getWebViewSupport()
end

local function SduiLinkAction(p, _, p2)
	local actionParams = p and p.actionParams or nil
	if actionParams == nil then
		p2.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.Link,
			message = "Missing actionParams",
		}, p2.appPage)
		return
	end

	assert(actionParams, "actionParams must exist")
	local url = actionParams.url
	local titleKey = actionParams.titleKey
	if typeof(url) ~= "string" then
		p2.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.Link,
			message = `Invalid or missing url: {url}`,
			propName = "url",
		}, p2.appPage)
		return
	end

	if FFlagSduiLinkActionSharedWebLink then
		openSduiWebLink(p2, url, titleKey, actionParams.onWebviewClose)
		return
	end

	local success, result = pcall(function()
		return UrlBuilder.fromString(if string.find(url, "/") == 1 then url:gsub("/", "www:", 1) else url)()
	end)
	local v

	if success then
		v = result
	else
		v = url
		p2.dependencies.logger.reportError(SduiErrorType.FailedtoParseUrl, {
			name = url,
			message = if typeof(result) == "string" then result else "Unknown reason",
		}, p2.appPage)
	end

	local linkingProtocol = p2.dependencies.linkingProtocol
	local success2, result2 = pcall(function()
		linkingProtocol:isURLRegistered(v):andThen(function(flag)
			if flag then
				if linkingProtocol:isInternalDlicEnabled() then
					local internalDlic = linkingProtocol:createInternalDlic(v, deepLinkSource.LuaInternal)
					linkingProtocol:detectDeeplinkIntent(internalDlic)
				else
					linkingProtocol:detectURL(v)
				end
			elseif isWebViewSupported() then -- inferred equivalent call
				local navigation = p2.dependencies.getNavigation()
				local extraProps = { titleKey = titleKey }
				local onWebviewClose = actionParams.onWebviewClose
				if onWebviewClose then
					function extraProps.onClose()
						onWebviewClose()
					end
				end
				navigation.navigate(AppPage.GenericWebPage, {
					detail = v,
					extraProps = extraProps,
				})
			else
				p2.dependencies.logger.reportCounter(SduiCounterName.WebViewNotSupportedForLink, {
					name = v,
				})
			end
		end)
	end)
	if not success2 then
		p2.dependencies.logger.reportError(SduiErrorType.FailedToOpenLink, {
			name = url,
			message = if typeof(result2) == "string" then result2 else "Unknown reason",
		}, p2.appPage)
	end
end

return SduiLinkAction