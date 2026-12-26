local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local UrlBuilder = require(parent.UrlBuilder).UrlBuilder

local UniversalAppPolicy = require(parent.UniversalAppPolicy)
local getAppFeaturePolicies = UniversalAppPolicy.getAppFeaturePolicies

local function getSingleSignOnUrls(p)
	local v = p or getAppFeaturePolicies()

	local urlAuthRoutes = v.getUrlAuthRoutes()
	local singleSignOnUrls = {}

	local linkedAuthEndpointsEnabled = v.getLinkedAuthEndpointsEnabled()

	if urlAuthRoutes.account then
		singleSignOnUrls.account = UrlBuilder.fromString("auth" .. ":" .. urlAuthRoutes.account)
	end

	if linkedAuthEndpointsEnabled and urlAuthRoutes.linkedLogin then
		singleSignOnUrls.connect = UrlBuilder.fromString("auth" .. ":" .. urlAuthRoutes.linkedLogin)
	elseif urlAuthRoutes.connect then
		singleSignOnUrls.connect = UrlBuilder.fromString("auth" .. ":" .. urlAuthRoutes.connect)
	end

	if urlAuthRoutes.disconnect then
		singleSignOnUrls.disconnect = UrlBuilder.fromString("auth" .. ":" .. urlAuthRoutes.disconnect)
	end

	if linkedAuthEndpointsEnabled and urlAuthRoutes.externalLogin then
		singleSignOnUrls.login = UrlBuilder.fromString("auth" .. ":" .. urlAuthRoutes.externalLogin)
	elseif urlAuthRoutes.login then
		singleSignOnUrls.login = UrlBuilder.fromString("auth" .. ":" .. urlAuthRoutes.login)
	end

	if linkedAuthEndpointsEnabled and urlAuthRoutes.linkedSignup then
		singleSignOnUrls.signup = UrlBuilder.fromString("auth" .. ":" .. urlAuthRoutes.linkedSignup)
	elseif urlAuthRoutes.signup then
		singleSignOnUrls.signup = UrlBuilder.fromString("auth" .. ":" .. urlAuthRoutes.signup)
	end

	if linkedAuthEndpointsEnabled then
		singleSignOnUrls.linkingPlatform = v.getLinkingPlatform()
	end

	return singleSignOnUrls
end

return getSingleSignOnUrls