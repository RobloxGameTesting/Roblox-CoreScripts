local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local React = require(parent.React)
local RobloxAppEnums = require(parent.RobloxAppEnums)
local UrlBuilder = require(parent.UrlBuilder)
local UniversalAppPolicy = require(parent.UniversalAppPolicy)
local Navigation = require(parent.Navigation)
local LinkingProtocol = require(parent.LinkingProtocol)

local AppPage = RobloxAppEnums.AppPage
local urlBuilder = UrlBuilder.UrlBuilder
local useAppPolicy = UniversalAppPolicy.useAppPolicy
local useNavigation = Navigation.useNavigation
local default = LinkingProtocol.LinkingProtocol.default
local DeepLinkSource = LinkingProtocol.Enums.DeepLinkSource

local FFlagEnableBlackbirdPageCloseCallback = require(parent.SharedFlags).FFlagEnableBlackbirdPageCloseCallback

local getSubscriptionPurchaseCloseCallback = require(parent.RobloxSubscriptionPurchaseApp).Utils.getSubscriptionPurchaseCloseCallback

local function useNavigateToServers(universeId: string)
	local appPolicy = useAppPolicy(function(p)
		return p.getWebViewSupport()
	end)
	local navigation = useNavigation()

	local subscriptionPurchaseCloseCallback
	if FFlagEnableBlackbirdPageCloseCallback then
		subscriptionPurchaseCloseCallback = React.useMemo(function()
			return if getSubscriptionPurchaseCloseCallback then getSubscriptionPurchaseCloseCallback() else nil
		end, {})
	end

	return React.useCallback(function()
		local detail = urlBuilder.game.info.servers({ universeId = universeId })

		pcall(function()
			default:isURLRegistered(detail):andThen(function(flag)
				if flag then
					if default:isInternalDlicEnabled() then
						local internalDlic = default:createInternalDlic(detail, DeepLinkSource.LuaInternal)
						default:detectDeeplinkIntent(internalDlic)
					else
						default:detectURL(detail)
					end
				elseif appPolicy then
					navigation.navigate(AppPage.GenericWebPage, {
						detail = detail,
						extraProps = if FFlagEnableBlackbirdPageCloseCallback
							then { onClose = subscriptionPurchaseCloseCallback }
							else nil,
					})
				end
			end)
		end)
	end, { universeId, appPolicy, navigation, default, subscriptionPurchaseCloseCallback })
end

return useNavigateToServers