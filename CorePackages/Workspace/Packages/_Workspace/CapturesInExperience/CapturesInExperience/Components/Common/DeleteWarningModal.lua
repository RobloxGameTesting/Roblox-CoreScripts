local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local Localization = require(parent.Localization)
local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local Checkbox = Foundation.Checkbox

local DeleteWarningModalClosed = require(Package.Actions.DeleteWarningModalClosed)
local recordDeleteWarningModalOptOut = require(Package.Utils.recordDeleteWarningModalOptOut)

local useCallback = React.useCallback
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useEffect = React.useEffect
local useLocalization = Localization.Hooks.useLocalization
local useScreenSize = RobloxAppHooks.useScreenSize
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local useState = React.useState
local useStyle = UIBlox.Core.Style.useStyle

local Constants = require(Package.Constants)
local EventNames = require(Package.Analytics.EventNames)
local useAnalytics = require(Package.Analytics.useAnalytics)

local ButtonType = UIBlox.App.Button.Enum.ButtonType

local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert

local function DeleteWarningModal(p)
	local screenSize = useScreenSize()
	local style = useStyle()

	local analytics = useAnalytics()
	local dispatch = useDispatch()

	local localization = useLocalization({
		alertBody = "Feature.Captures.Label.DeleteCaptureInfo",
		alertBodyPlural = "Feature.Captures.Label.DeleteCapturesWarning",
		alertTitle = "Feature.Captures.Title.DeleteCaptureWarning",
		alertTitlePlural = "Feature.Captures.Title.DeleteMultipleCapturesWarning",
		cancelCTA = "Feature.Captures.Action.DeleteCaptureWarningCancel",
		deleteCTA = "Feature.Captures.Action.DeleteCaptureWarningConfirm",
		optOutText = "Feature.Captures.Label.DeleteCaptureWarningOptOut",
	})

	local theme = style.Theme

	local visible = useSelector(function(byRoduxKey)
		return byRoduxKey[Constants.RoduxKey].Carousel.IsDeleteWarningModalOpen
	end)

	local result = useSelector(function(byRoduxKey)
		return byRoduxKey[Constants.RoduxKey].CaptureManager.SelectedCaptures
	end)

	local isChecked, setIsChecked = useState(false)

	useEffect(function()
		if visible then
			setIsChecked(false)
		end
	end, { visible, setIsChecked })

	local onActivated = useCallback(function()
		dispatch(DeleteWarningModalClosed())
		analytics.fireEvent(EventNames.CapturesDeleteWarningModalCancelPressed)
	end, {})

	local onActivated2 = useCallback(function()
		p.deleteItem()

		if isChecked then
			recordDeleteWarningModalOptOut(analytics)
		end

		analytics.fireEvent(EventNames.CapturesDeleteWarningModalDeletePressed)
		dispatch(DeleteWarningModalClosed())
	end, { analytics, isChecked, p.deleteItem })

	return React.createElement("TextButton", {
		Active = true,
		AutoButtonColor = false,
		BackgroundColor3 = theme.Overlay.Color,
		BackgroundTransparency = theme.Overlay.Transparency,
		Size = UDim2.fromScale(1, 1),
		Visible = visible,
		ZIndex = p.zIndex,
	}, {
		Alert = React.createElement(InteractiveAlert, {
			bodyText = if #result > 1 then localization.alertBodyPlural else localization.alertBody,
			buttonStackInfo = {
				buttons = {
					{
						buttonType = ButtonType.Secondary,
						props = {
							onActivated = onActivated,
							text = localization.cancelCTA,
						},
					},
					{
						buttonType = ButtonType.PrimarySystem,
						props = {
							onActivated = onActivated2,
							text = localization.deleteCTA,
						},
					},
				},
			},
			isMiddleContentFocusable = false,
			middleContent = function()
				return React.createElement(Checkbox, {
					label = localization.optOutText,
					isChecked = isChecked,
					isDisabled = false,
					onActivated = function()
						setIsChecked(not isChecked)
					end,
				})
			end,
			position = UDim2.fromScale(0.5, 0.5),
			screenSize = screenSize,
			title = if #result > 1 then localization.alertTitlePlural else localization.alertTitle,
		}),
	})
end

return DeleteWarningModal