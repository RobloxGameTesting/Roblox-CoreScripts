local ToastLite = script:FindFirstAncestor("ToastLite")
local parent = ToastLite.Parent

local Cryo = require(parent.Cryo)
local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local ToastRodux = require(parent.ToastRodux)
local UIBlox = require(parent.UIBlox)

local toast = UIBlox.App.Dialog.Toast
local Images = UIBlox.App.ImageSet.Images
local ToastType = ToastRodux.Enums.ToastType
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local useStyle = UIBlox.Core.Style.useStyle

local v = {
	Info = Images["icons/logo/block"],
	Warning = Images["icons/status/alert"],
	Success = Images["icons/actions/accept"],
}
local byToastType = {
	[ToastType.InformationMessage] = v.Info,
	[ToastType.SuccessConfirmation] = v.Success,
	[ToastType.NetworkingError] = v.Warning,
}
local v2 = {
	duration = 3,
	springOptions = {
		frequency = 4,
		damping = 1,
	},
}

local function selectCurrentMessage(p)
	return p.currentToastMessages[1]
end

local function Toast(p)
	local joined = Cryo.Dictionary.join(v2, p)

	local dispatch = useDispatch()
	local result = useSelector(selectCurrentMessage)
	local style = useStyle()
	local tokens = style.Tokens

	local onDismissed = React.useCallback(function()
		dispatch(ToastRodux.Actions.RemoveCurrentToastMessage())
	end, { dispatch })

	local function fn()
		if result then
			onDismissed()
		end
	end

	React.useEffect(function()
		if result and (not next(result) or not result.toastTitle) then
			onDismissed()
		end
	end, { result, onDismissed })

	if result == nil then
		return nil
	end

	local toastType = result.toastType
	local onActivated = if toastType == ToastType.QuickLaunchError then fn else nil
	local iconImage = if toastType ~= nil then byToastType[toastType] else nil
	local udim = UDim2.new(0.5, 0, 0, tokens.Size.Size_500)

	return React.createElement(toast, {
		duration = joined.duration,
		position = udim,
		show = true,
		springOptions = joined.springOptions,
		toastContent = {
			iconImage = iconImage,
			onActivated = onActivated,
			onDismissed = onDismissed,
			sequenceNumber = result.sequenceNumber,
			toastSubtitle = result.toastSubtitle,
			toastTitle = result.toastTitle,
		},
	})
end

return Toast