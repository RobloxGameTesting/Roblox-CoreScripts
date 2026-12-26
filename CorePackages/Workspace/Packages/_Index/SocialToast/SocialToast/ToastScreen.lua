local SocialToast = script:FindFirstAncestor("SocialToast")
local parent = SocialToast.Parent
local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local Navigation = require(parent.Navigation)
local useNavigation = Navigation.useNavigation
local RobloxAppNavigation = require(parent.RobloxAppNavigation)
local useNavigationProps = RobloxAppNavigation.useNavigationProps

local Images = UIBlox.App.ImageSet.Images
local IconSize = UIBlox.App.Constant.IconSize
local Toast = UIBlox.App.Dialog.Toast

local function ToastScreen()
	local ref = React.useRef(false)
	local navigation = useNavigation()
	local navigationProps = useNavigationProps(function(_, data)
		return {
			toastContent = data.toastContent,
			anchorPoint = data.anchorPoint,
			duration = data.duration,
			layoutOrder = data.layoutOrder,
			position = data.position,
			size = data.size,
			show = data.show,
		}
	end)

	local toastContent = React.useMemo(function()
		return {
			toastTitle = navigationProps.toastContent.toastTitle or "",
			toastSubtitle = navigationProps.toastContent.toastSubtitle,
			iconColorStyle = navigationProps.toastContent.iconColorStyle,
			iconImage = if not navigationProps.toastContent.shouldHideIcon
				then navigationProps.toastContent.iconImage or Images["icons/status/alert"]
				else nil,

			iconSize = if not navigationProps.toastContent.shouldHideIcon
				then navigationProps.toastContent.iconSize or Vector2.new(IconSize.Regular, IconSize.Regular)
				else nil,

			swipeUpDismiss = navigationProps.toastContent.swipeUpDismiss,
			onAppeared = function()
				if navigationProps.toastContent.onAppeared then
					navigationProps.toastContent.onAppeared()
				end
				ref.current = false
			end,
			onActivated = navigationProps.toastContent.onActivated,
			onDismissed = function()
				if navigationProps.toastContent.onDismissed then
					navigationProps.toastContent.onDismissed()
				end
				if not ref.current then
					navigation.goBack()
				end
			end,
		}
	end, { navigationProps.toastContent })

	React.useEffect(function()
		ref.current = true
	end)

	return React.createElement(Toast, {
		toastContent = toastContent,
		anchorPoint = navigationProps.anchorPoint,
		duration = navigationProps.duration or 2,
		layoutOrder = navigationProps.layoutOrder,
		position = navigationProps.position,
		size = navigationProps.size,
		show = navigationProps.show,
	})
end

return ToastScreen