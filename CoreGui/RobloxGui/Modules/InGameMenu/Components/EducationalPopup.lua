local GuiService = game:GetService("GuiService")
local CorePackages = game:GetService("CorePackages")
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local RoactRodux = InGameMenuDependencies.RoactRodux
local t = InGameMenuDependencies.t
local UIBlox = InGameMenuDependencies.UIBlox
local Images = UIBlox.App.ImageSet.Images

local Package = script.Parent.Parent
local withLocalization = require(Package.Localization.withLocalization)
local CloseNativeClosePrompt = require(Package.Actions.CloseNativeClosePrompt)
local LeaveGame = require(Package.Utility.LeaveGame)

local EducationalPopupDialog = require(script.Parent.EducationalPopupDialog)

local SendAnalytics = require(Package.Utility.SendAnalytics)

local notificationTypeList = GuiService:GetNotificationTypeList()

local _ = {
	EventContext = "educational_popup",
	ConfirmName = "educational_confirmed",
	CancelName = "educational_close_app",
	DismissName = "educational_dismiss_prompt",
}

local EducationalPopup = Roact.PureComponent:extend("EducationalPopup")

EducationalPopup.validateProps = t.strictInterface({
	screenSize = t.Vector2,
	onDismiss = t.callback,
	onConfirm = t.callback,
	isClosingApp = t.boolean,
})

function EducationalPopup:init()
	function self.onCancel()
		SendAnalytics("educational_popup", "educational_close_app", {})
		GuiService:BroadcastNotification("", notificationTypeList.NATIVE_EXIT)
	end
end

function EducationalPopup:render()
	return withLocalization({
		title = "CoreScripts.InGameMenu.ExitModal.Title",
		subtitle = "CoreScripts.InGameMenu.ExitModal.Subtitle",
		bodyTextOpenMenu = "CoreScripts.InGameMenu.ExitModal.BodyTextOpenMenu",
		bodyTextClickHome = "CoreScripts.InGameMenu.ExitModal.BodyTextClickHome",
		actionExit = "CoreScripts.InGameMenu.ExitModal.ActionExit",
		actionHome = "CoreScripts.InGameMenu.ExitModal.ActionHome",
	})(function(props)
		return Roact.createElement(EducationalPopupDialog, {
			bodyContents = {
				{
					text = props.bodyTextOpenMenu,
					isSystemMenuIcon = true,
				},
				{
					icon = Images["icons/menu/home_off"],
					text = props.bodyTextClickHome,
				},
			},
			cancelText = props.actionExit,
			confirmText = props.actionHome,
			titleBackgroundImageProps = {
				image = "rbxasset://textures/ui/LuaApp/graphic/Auth/GridBackground_05202026.jpg",
				imageHeight = 200,
				text = '<font face="GothamBlack" size="42">' .. props.title
					.. '</font><font size="4"><br /></font><br />' .. props.subtitle,
			},
			screenSize = self.props.screenSize,
			onDismiss = self.props.onDismiss,
			onCancel = self.onCancel,
			onConfirm = self.props.onConfirm,
			blurBackground = true,
			visible = self.props.isClosingApp,
		})
	end)
end

function EducationalPopup:didUpdate()
	local isClosingApp = self.props.isClosingApp
	GuiService:SetMenuIsOpen(isClosingApp, "EducationalPopup")
end

return RoactRodux.UNSTABLE_connect2(function(p, _)
	return {
		isClosingApp = p.nativeClosePrompt.closingApp,
		screenSize = p.screenSize,
	}
end, function(callback)
	return {
		onDismiss = function()
			callback(CloseNativeClosePrompt())
			RbxAnalyticsService:ReportCounter("EducationalPopup_Dismiss", 1)
			SendAnalytics("educational_popup", "educational_dismiss_prompt", {})
		end,
		onConfirm = function()
			RbxAnalyticsService:ReportCounter("EducationalPopup_Confirm", 1)
			SendAnalytics("educational_popup", "educational_confirmed", {})

			LeaveGame()
		end,
	}
end)(EducationalPopup)