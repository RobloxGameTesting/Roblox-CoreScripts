local ProfileShareLinks = script:FindFirstAncestor("ProfileShareLinks")
local parent = ProfileShareLinks.Parent

local default = require(parent.ExternalContentSharingProtocol).ExternalContentSharingProtocol.default
local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useEffectOnce = RoactUtils.Hooks.useEffectOnce
local setCurrentToastMessage = require(parent.ToastRodux).Actions.SetCurrentToastMessage
local SocialLuaAnalytics = require(parent.SocialLuaAnalytics)

local ProfileSharePolicyEnum = require(ProfileShareLinks.Enums.ProfileSharePolicyEnum)
local useGetOrGenerateLinkUrl = require(ProfileShareLinks.Hooks.useGetOrGenerateLinkUrl)
local useShortUrl = require(ProfileShareLinks.Hooks.useShortUrl)
local useProfileSharePolicy = require(ProfileShareLinks.Hooks.useProfileSharePolicy)
local useAnalytics = require(ProfileShareLinks.Analytics.useAnalytics)
local EventNames = require(ProfileShareLinks.Analytics.EventNames)
local TextKeys = require(ProfileShareLinks.Common.TextKeys)

return function(p)
	local v = p.enableFetch == nil or p.enableFetch
	local analytics = useAnalytics()
	local dispatch = useDispatch()
	local profileSharePolicy = useProfileSharePolicy()
	local getOrGenerateLinkUrl = useGetOrGenerateLinkUrl()
	local shortUrl = useShortUrl()
	local hasLoaded = shortUrl ~= nil

	useEffectOnce(
		getOrGenerateLinkUrl,
		not hasLoaded and profileSharePolicy ~= ProfileSharePolicyEnum.Disabled and v
	)

	local onActivated = React.useCallback(function()
		if profileSharePolicy == ProfileSharePolicyEnum.Disabled or shortUrl == nil then
			return
		end

		local unixTimestampMillis = tostring(DateTime.now().UnixTimestampMillis)
		local url = `{shortUrl}&source=ProfileShare&stamp={unixTimestampMillis}`
		analytics.fireAnalyticsEvent(EventNames.ProfileShareLinkActivated, {
			context = p.context,
			shareType = profileSharePolicy,
			stamp = unixTimestampMillis,
		})

		default:shareUrl({
			context = p.context,
			url = url,
		})

		if profileSharePolicy == ProfileSharePolicyEnum.Copy then
			dispatch(setCurrentToastMessage({ toastMessage = TextKeys.LinkCopied }))
		end
	end, { profileSharePolicy, shortUrl, p.context, analytics, dispatch })

	return {
		hasLoaded = hasLoaded,
		policy = profileSharePolicy,
		onActivated = onActivated,
	}
end