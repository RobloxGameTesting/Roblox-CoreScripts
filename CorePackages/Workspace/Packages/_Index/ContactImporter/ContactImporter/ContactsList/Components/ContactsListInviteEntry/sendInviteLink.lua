local ContactImporter = script:FindFirstAncestor("ContactImporter")
local dependencies = require(ContactImporter.dependencies)
local useDispatch = dependencies.useDispatch
local ShareLinksNetworking = dependencies.ShareLinksNetworking
local ShareLinksRodux = dependencies.ShareLinksRodux
local TextKeys = require(ContactImporter.Common.TextKeys)
local useLocalization = dependencies.useLocalization
local RoduxContacts = dependencies.RoduxContacts
local React = dependencies.React
local Promise = dependencies.Promise
local useAnalytics = require(ContactImporter.Analytics.useAnalytics)
local EventNames = require(ContactImporter.Analytics.Enums.EventNames)

local function fn(p) -- 1 equivalent call inferred from this helper
	return function(message)
		return p.smsProtocol:supportsSMS():andThen(function(flag)
			if flag then
				return p.smsProtocol:sendSMS({ address = p.address, message = message })
			end
			return Promise.reject()
		end)
	end
end

return function(p)
	local dispatch = useDispatch()
	local isLoading, setIsLoading = React.useState(false)
	local function fn2()
		setIsLoading(false)
	end
	local analytics = useAnalytics()
	local linkId

	local function fn3()
		analytics.fireAnalyticsEvent(EventNames.InviteContact, {
			offNetworkFriendRequestLinkId = linkId,
		})

		setIsLoading(false)
	end

	local localization = useLocalization({ rootMessage = TextKeys.SMS_DEFAULT_MESSAGE })

	local function fn4(localization) -- 1 equivalent call inferred from this helper
		return function(p)
			local shortUrl = p.responseBody.shortUrl

			linkId = p.responseBody.linkId
			return shortUrl .. "\n\n" .. localization.rootMessage
		end
	end

	return {
		sendInvite = function()
			setIsLoading(true)
			return dispatch(ShareLinksNetworking.GenerateLink.API({
				linkType = ShareLinksRodux.Enums.LinkType.FriendInvite.rawValue(),
			}))
				:andThen(fn4(localization)) -- inferred equivalent call
				:andThen(fn(p)) -- inferred equivalent call
				:andThen(dispatch(RoduxContacts.Actions.RequestSent({ id = p.deviceContactId })))
				:andThen(fn3)
				:catch(fn2)
		end,
		isLoading = isLoading,
	}
end