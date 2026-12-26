local ProfileQRCode = script:FindFirstAncestor("ProfileQRCode")
local parent = ProfileQRCode.Parent
local React = require(parent.React)
local useGetProfileShareUrl = require(ProfileQRCode.Networking.useGetProfileShareUrl)
local useAnalytics = require(ProfileQRCode.Analytics.useAnalytics)
local useShortUrl = require(ProfileQRCode.Rodux.useShortUrl)
local useHasLoadedSuccessfully = require(script.Parent.useHasLoadedSuccessfully)
local useLoadingState = require(ProfileQRCode.Networking.useLoadingState)
local useRefreshQrSession = require(ProfileQRCode.Networking.useRefreshQrSession)
local configuredRoduxNetworking = require(ProfileQRCode.Networking.configuredRoduxNetworking)
local networkStatus = configuredRoduxNetworking.Enum.NetworkStatus
local QRCodeFailedView = require(script.Parent.QRCodeFailedView)
local QRCodeSucceededView = require(script.Parent.QRCodeSucceededView)
local QRCodeLoadingView = require(script.Parent.QRCodeLoadingView)
local RoactUtils = require(parent.RoactUtils)
local useEffectOnce = RoactUtils.Hooks.useEffectOnce
local EventNames = require(ProfileQRCode.Analytics.EventNames)

local useHasFailedToLoad = require(script.Parent.useHasFailedToLoad)

local function QRCodeView(p)
	local analytics = useAnalytics()
	local loadingState = useLoadingState()
	local onActivated = useGetProfileShareUrl()
	local refreshQrSession = useRefreshQrSession()

	local url = useShortUrl()
	local flag = url ~= nil
	local flag2 = loadingState == networkStatus.Failed

	React.useEffect(function()
		refreshQrSession():andThen(function(p)
			local responseBody = p and p.responseBody or {}
			local responseCode = p and p.responseCode
			analytics.fireEvent(EventNames.RefreshQrSession, {
				success = responseBody.Success,
				responseCode = responseCode,
			})
		end)
	end, {})

	useEffectOnce(onActivated, not flag)
	useHasLoadedSuccessfully(analytics, flag)
	useHasFailedToLoad(analytics, flag2)

	local view
	if flag then
		view = React.createElement(QRCodeSucceededView, {
			url = url,
			qrCodeLength = 200,
			padding = 24,
			isSmallScreen = p.isSmallScreen,
		})
	elseif flag2 then
		view = React.createElement(QRCodeFailedView, {
			onActivated = onActivated,
			padding = 24,
		})
	else
		view = React.createElement(QRCodeLoadingView)
	end

	local yOffset = if p.isSmallScreen then 280 else 304

	return React.createElement("Frame", {
		Size = UDim2.new(0, 304, 0, yOffset),
		LayoutOrder = p.layoutOrder,
		BackgroundTransparency = 1,
	}, { View = view })
end

return QRCodeView