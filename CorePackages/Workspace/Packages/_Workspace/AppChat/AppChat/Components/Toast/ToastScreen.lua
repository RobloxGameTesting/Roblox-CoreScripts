local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Roact = require(parent.Roact)
local UIBlox = require(parent.UIBlox)

local Images = UIBlox.App.ImageSet.Images
local IconSize = UIBlox.App.Constant.IconSize
local Toast = UIBlox.App.Dialog.Toast
local Logger = require(script.Parent.Logger)

local ToastScreen = Roact.PureComponent:extend("ToastScreen")
ToastScreen.defaultProps = { navigation = nil }

function ToastScreen:init()
	self.hasToastChanged = false

	function self.getToastProps(data)
		local toastContent = data.toastContent

		return {
			toastContent = {
				toastTitle = toastContent.toastTitle,
				toastSubtitle = toastContent.toastSubtitle,
				iconColorStyle = toastContent.iconColorStyle,
				iconImage = if data.shouldHideIcon then nil else toastContent.iconImage or Images["icons/status/alert"],
				iconSize = toastContent.iconSize or Vector2.new(IconSize.Regular, IconSize.Regular),
				swipeUpDismiss = toastContent.swipeUpDismiss,
				onAppeared = function()
					if toastContent.onAppeared then
						toastContent.onAppeared()
					end
					self.hasToastChanged = false
				end,
				onActivated = toastContent.onActivated,
				onDismissed = function()
					if toastContent.onDismissed then
						toastContent.onDismissed()
					end
					if not self.hasToastChanged then
						self.props.navigation.goBack()
					end
				end,
			},
			anchorPoint = data.anchorPoint,
			duration = data.duration or 2,
			layoutOrder = data.layoutOrder,
			position = data.position,
			size = data.size,
			show = data.show,
		}
	end
end

function ToastScreen:render()
	local navigation = self.props.navigation
	assert(type(navigation) ~= "nil", "ToastScreen should be wrapped with Roact Navigation")

	local toastProps = self.getToastProps(self.props.navigation.getParam("toastProps", {}))
	return Roact.createElement(Toast, toastProps)
end

function ToastScreen:didUpdate(_, _)
	self.hasToastChanged = true
end

function ToastScreen:didMount()
	Logger:info("{screen} mounted")
end

return ToastScreen