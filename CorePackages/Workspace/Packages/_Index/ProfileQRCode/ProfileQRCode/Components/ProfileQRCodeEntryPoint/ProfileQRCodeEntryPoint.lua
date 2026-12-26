local ProfileQRCode = script:FindFirstAncestor("ProfileQRCode")
local parent = ProfileQRCode.Parent

local AnalyticsService = require(ProfileQRCode.Analytics.AnalyticsService)
local Analytics = require(ProfileQRCode.Analytics)

local React = require(parent.React)
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId
local ProfileQRCodePage = require(ProfileQRCode.Components.ProfileQRCodePage.ProfileQRCodePage)

local function ProfileQRCodeEntryPoint(props)
	local fireEvent = Analytics.setupFireEvent({
		analytics = if props.analyticsService then props.analyticsService else AnalyticsService,
		infoForAllEvents = {
			uid = useLocalUserId(),
			source = props.source,
		},
	})

	return React.createElement(Analytics.Context.Provider, {
		value = { fireEvent = fireEvent },
	}, {
		Window = React.createElement(ProfileQRCodePage, {
			appStorageService = props.appStorageService,
			robloxEventReceiver = props.robloxEventReceiver,
			onClose = props.onClose,
			openQrCodeScanner = props.openQrCodeScanner,
		}),
	})
end

return ProfileQRCodeEntryPoint