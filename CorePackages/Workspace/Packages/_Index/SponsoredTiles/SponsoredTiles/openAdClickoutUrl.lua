local SponsoredTiles = script:FindFirstAncestor("SponsoredTiles")
local parent = SponsoredTiles.Parent

local AppPage = require(parent.RobloxAppEnums).AppPage
local DiscoveryEventErrorLogger = require(parent.DiscoveryUtils).DiscoveryEventErrorLogger
local LinkingProtocol = require(parent.LinkingProtocol)
local DeepLinkSource = LinkingProtocol.Enums.DeepLinkSource
local default = LinkingProtocol.LinkingProtocol.default

local function openWebView(p, detail: string)
	p.navigate(AppPage.GenericWebPage, {
		detail = detail,
		extraProps = { showDomainAsTitle = true },
	})
end

local function openAdClickoutUrl(p, detail: string)
	default:isURLRegistered(detail)
		:catch(function(err): boolean
			DiscoveryEventErrorLogger.reportError("AdClickout_IsUrlRegisteredFailed", tostring(err))
			return false
		end)
		:andThen(function(flag)
			if not flag then
				openWebView(p, detail)
				return
			end

			if default:isInternalDlicEnabled() then
				local internalDlic = default:createInternalDlic(detail, DeepLinkSource.LuaInternal)
				if internalDlic ~= nil and internalDlic ~= "" then
					default:detectDeeplinkIntent(internalDlic)
					return
				end
				DiscoveryEventErrorLogger.reportError("AdClickout_CreateInternalDlicFailed", detail)
			end

			default:detectURL(detail)
		end)
		:catch(function(err)
			DiscoveryEventErrorLogger.reportError("AdClickout_DeeplinkFailed", tostring(err))
		end)
end

return openAdClickoutUrl