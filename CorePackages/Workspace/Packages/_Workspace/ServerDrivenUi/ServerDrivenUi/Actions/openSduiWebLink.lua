local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local RobloxAppEnums = require(parent.RobloxAppEnums)
local AppPage = RobloxAppEnums.AppPage
local UniversalAppPolicy = require(parent.UniversalAppPolicy)
local getAppFeaturePolicies = UniversalAppPolicy.getAppFeaturePolicies
local deepLinkSource = require(parent.LinkingProtocol).Enums.DeepLinkSource

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType
local SduiCounterName = SduiCoreSystem.SduiErrors.SduiCounterName

local function isWebViewSupported() -- 1 equivalent call inferred from this helper
	return getAppFeaturePolicies().getWebViewSupport()
end

local function openSduiWebLink(p, name: string, titleKey: string?, callback)
	local success, result = pcall(function()
		return UrlBuilder.fromString(if string.find(name, "/") == 1 then name:gsub("/", "www:", 1) else name)()
	end)
	local v

	if success then
		v = result
	else
		v = name
		p.dependencies.logger.reportError(SduiErrorType.FailedtoParseUrl, {
			name = name,
			message = if typeof(result) == "string" then result else "Unknown reason",
		}, p.appPage)
	end

	local linkingProtocol = p.dependencies.linkingProtocol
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
				local navigation = p.dependencies.getNavigation()
				local extraProps = { titleKey = titleKey }
				if callback then
					function extraProps.onClose()
						callback()
					end
				end
				navigation.navigate(AppPage.GenericWebPage, {
					detail = v,
					extraProps = extraProps,
				})
			else
				p.dependencies.logger.reportCounter(SduiCounterName.WebViewNotSupportedForLink, {
					name = v,
				})
			end
		end)
	end)
	if not success2 then
		p.dependencies.logger.reportError(SduiErrorType.FailedToOpenLink, {
			name = name,
			message = if typeof(result2) == "string" then result2 else "Unknown reason",
		}, p.appPage)
	end
end

return openSduiWebLink