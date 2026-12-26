local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent
local GuiService = game:GetService("GuiService")

local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert
local withStyle = UIBlox.Style.withStyle
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local useScreenSize = require(parent.RobloxAppHooks).useScreenSize
local default = require(parent.LinkingProtocol).LinkingProtocol.default
local Foundation = require(parent.Foundation)
local Text = Foundation.Text

local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useNavigation = require(parent.Navigation).useNavigation
local AppPage = require(parent.RobloxAppEnums).AppPage
local NotificationType = require(parent.RobloxAppEnums).NotificationType
local AuthAnalytics = require(parent.AuthAnalytics)
local EventStreamConstants = AuthAnalytics.EventStreamConstants
local authModalShown = AuthAnalytics.Events.authModalShown
local authButtonClick = AuthAnalytics.Events.authButtonClick
local defineFastString = game:DefineFastString(
	"IncompatibleAccountsSupportLink",
	"https://help.roblox.com/hc/articles/360000334523-Xbox-One-App-Trouble-logging-into-Roblox-account"
)

local AccountLinkingAlertType = require(AuthCommon.Enums.AccountLinkingAlertType)

local function AccountLinkingAlert(data)
	local buttons = {}

	if data.secondaryButtonText and data.secondaryButtonCallback then
		table.insert(buttons, {
			buttonType = ButtonType.Secondary,
			props = {
				text = data.secondaryButtonText,
				onActivated = function()
					data.secondaryButtonCallback()
				end,
			},
		})
	end

	if data.primaryButtonText and data.primaryButtonCallback then
		table.insert(buttons, {
			buttonType = ButtonType.PrimarySystem,
			props = {
				text = data.primaryButtonText,
				onActivated = function()
					data.primaryButtonCallback()
				end,
			},
		})
	end

	local screenSize = useScreenSize()

	local footerContent = React.useCallback(function()
		if data.footerText and data.footerCallback then
			return React.createElement("Frame", {
				Size = UDim2.fromScale(1, 1),
				AutomaticSize = Enum.AutomaticSize.XY,
				BackgroundTransparency = 1,
			}, {
				Text = React.createElement(Text, {
					Text = data.footerText,
					AutomaticSize = Enum.AutomaticSize.XY,
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					onActivated = data.footerCallback,
				}),
			})
		end
		return nil
	end, { data.footerText, data.footerCallback })

	return withStyle(function(_)
		return React.createElement(InteractiveAlert, {
			title = data.titleText,
			bodyText = data.bodyText,
			buttonStackInfo = { buttons = buttons },
			footerContent = footerContent,
			isRoactGamepadEnabled = false,
			position = UDim2.fromScale(0.5, 0.5),
			screenSize = screenSize,
		})
	end)
end

local function useIncompatibleAccountsAlertProps(props)
	local dispatch = useDispatch()
	local navigation = useNavigation()

	local appPolicy = useAppPolicy(function(p)
		return p.getPlatformAccountName()
	end)

	local localization = useLocalization({
		titleText = "Authentication.Login.Heading.IncompatibleAccounts",
		bodyText = { "Authentication.Login.Response.AlreadyLinked", platform = appPolicy },
		primaryButtonText = {
			"Authentication.Login.Button.CloseAndSwitchPlatformAccount",
			platformAccountName = appPolicy,
		},
		secondaryButtonText = "Authentication.Login.Button.UseDifferentRobloxAccount",
		footerText = "Authentication.Login.Label.LearnMore",
	})

	local primaryButtonCallback = React.useCallback(function()
		GuiService:BroadcastNotification("", NotificationType.NATIVE_EXIT)
		if props.closeCentralOverlayThunk then
			dispatch(props.closeCentralOverlayThunk())
		end
		authButtonClick(EventStreamConstants.Context.AccountLinking, EventStreamConstants.Button.PrimaryButton)
	end, { props.closeCentralOverlayThunk })

	local secondaryButtonCallback = React.useCallback(function()
		navigation.navigate(AppPage.Landing)
		if props.closeCentralOverlayThunk then
			dispatch(props.closeCentralOverlayThunk())
		end
		authButtonClick(EventStreamConstants.Context.AccountLinking, EventStreamConstants.Button.SecondaryButton)
	end, { navigation, props.closeCentralOverlayThunk })

	local footerCallback = React.useCallback(function()
		default:openURL(defineFastString)
		authButtonClick(EventStreamConstants.Context.AccountLinking, EventStreamConstants.Button.Support)
	end, {})

	return {
		titleText = localization.titleText,
		bodyText = if props.userFacingMessage then props.userFacingMessage else localization.bodyText,
		primaryButtonText = localization.primaryButtonText,
		secondaryButtonText = localization.secondaryButtonText,
		primaryButtonCallback = primaryButtonCallback,
		secondaryButtonCallback = secondaryButtonCallback,
		footerText = localization.footerText,
		footerCallback = footerCallback,
		closeCentralOverlayThunk = props.closeCentralOverlayThunk,
	}
end

local function IncompatibleAccountsAlert(p)
	local incompatibleAccountsAlertProps = useIncompatibleAccountsAlertProps(p)
	return React.createElement(AccountLinkingAlert, incompatibleAccountsAlertProps)
end

local function useRetryLogInAlertProps(props)
	local dispatch = useDispatch()
	local navigation = useNavigation()

	local platformAccountName = useAppPolicy(function(p)
		return p.getPlatformAccountName()
	end)

	local bodyText
	if props.alertType == AccountLinkingAlertType.RetryLogInAlreadyLinked then
		bodyText = {
			"Authentication.SignUp.Description.AccountAlreadyLinked",
			platformAccountName = platformAccountName,
		}
	else
		bodyText = props.alertType == AccountLinkingAlertType.RetryLogInConnectionFailure
			and "Authentication.Login.Error.PlatformAccountConnectionFailure"
			or "Authentication.SignUp.Response.ErrorTryAgain"
	end

	local localization = useLocalization({
		titleText = "Authentication.SignUp.Heading.RetryLogIn",
		bodyText = bodyText,
		primaryButtonText = "Authentication.SignUp.Button.RetryLogIn",
	})

	local primaryButtonCallback = React.useCallback(function()
		navigation.navigate(AppPage.PlatformAccountRouter)
		if props.closeCentralOverlayThunk then
			dispatch(props.closeCentralOverlayThunk())
		end
	end, { navigation, props.closeCentralOverlayThunk })

	return {
		titleText = localization.titleText,
		bodyText = localization.bodyText,
		primaryButtonText = localization.primaryButtonText,
		primaryButtonCallback = primaryButtonCallback,
		closeCentralOverlayThunk = props.closeCentralOverlayThunk,
	}
end

local function RetryLogInAlert(p)
	local retryLogInAlertProps = useRetryLogInAlertProps(p)
	return React.createElement(AccountLinkingAlert, retryLogInAlertProps)
end

local function AccountLinkingAlertContainer(props)
	React.useEffect(function()
		authModalShown(EventStreamConstants.Context.AccountLinking, nil, props.alertType)
	end, { props.alertType })
	if props.alertType == AccountLinkingAlertType.IncompatibleAccounts then
		return React.createElement(IncompatibleAccountsAlert, props)
	end
	if
		props.alertType == AccountLinkingAlertType.RetryLogInAlreadyLinked
		or props.alertType == AccountLinkingAlertType.RetryLogInConnectionFailure
		or props.alertType == AccountLinkingAlertType.RetryLogInGenericError
	then
		return React.createElement(RetryLogInAlert, props)
	end
	warn("AccountLinkingAlert: Unknown alert type: " .. tostring(props.alertType))
	return nil
end

return AccountLinkingAlertContainer