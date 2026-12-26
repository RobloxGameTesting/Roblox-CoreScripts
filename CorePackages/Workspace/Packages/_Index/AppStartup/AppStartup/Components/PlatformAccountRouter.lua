local parent = script:FindFirstAncestor("AppStartup").Parent
local React = require(parent.React)
local useNavigation = require(parent.Navigation).useNavigation
local RobloxAppEnums = require(parent.RobloxAppEnums)
local AppPage = RobloxAppEnums.AppPage
local ThirdPartyUserService = game:GetService("ThirdPartyUserService")
local default = require(parent.LoggingProtocol).default
local useProperty = require(parent.GuiObjectUtils).useProperty
local isPlatformSingleSignOnSupported = require(parent.AppCommonLib).isPlatformSingleSignOnSupported
local FFlagLuaAppSkipStartupRouteHop = require(parent.SharedFlags).FFlagLuaAppSkipStartupRouteHop

if
	FFlagLuaAppSkipStartupRouteHop and isPlatformSingleSignOnSupported(ThirdPartyUserService)
	or not FFlagLuaAppSkipStartupRouteHop
		and ThirdPartyUserService
		and ThirdPartyUserService.IsSingleSignOnSupported
		and ThirdPartyUserService:IsSingleSignOnSupported()
then
	return function(_)
		local navigation = useNavigation()
		local property = useProperty(ThirdPartyUserService, "HasActiveUser")

		React.useEffect(function()
			default:logEventOnce("platform_account_router_page_did_mount")
		end, {})

		React.useEffect(function()
			if property then
				default:logEventOnce("platform_account_router_page_did_continue")
				navigation.replace(AppPage.SingleSignOnContainer)
			end
		end, { property, navigation })
		return nil
	end
end

return function(_)
	local navigation = useNavigation()
	React.useEffect(function()
		default:logEventOnce("platform_account_router_page_did_mount")
		default:logEventOnce("platform_account_router_page_did_continue")
		navigation.replace(AppPage.Startup)
	end, { navigation })
	return nil
end