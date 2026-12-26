local RunService = game:GetService("RunService")
local CorePackages = game:GetService("CorePackages")

local LinkingProtocol = require(CorePackages.Workspace.Packages.LinkingProtocol)
local DeepLinkSource = LinkingProtocol.Enums.DeepLinkSource
local linkingProtocol = LinkingProtocol.LinkingProtocol

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local RoactRodux = InGameMenuDependencies.RoactRodux
local t = InGameMenuDependencies.t

local LeavePrompt = require(script.Parent.LeavePrompt)

local Package = script.Parent.Parent.Parent.Parent
local withLocalization = require(Package.Localization.withLocalization)

local CloseMenu = require(Package.Thunks.CloseMenu)
local SendAnalytics = require(Package.Utility.SendAnalytics)
local Constants = require(Package.Resources.Constants)

local LeaveToAppPrompt = Roact.PureComponent:extend("LeaveToAppPrompt")

LeaveToAppPrompt.validateProps = t.strictInterface({
	closeMenu = t.callback,
	canGamepadCaptureFocus = t.optional(t.boolean),
	canKeyboardCaptureFocus = t.optional(t.boolean),

	onConfirm = t.optional(t.callback),
	linkingProtocol = t.table,
})

LeaveToAppPrompt.defaultProps = { linkingProtocol = linkingProtocol.default }

function LeaveToAppPrompt:init()
	function self.goToHomePage()
		SendAnalytics(Constants.AnalyticsLeaveToHomeName, Constants.AnalyticsLeaveToHomeName, {
			confirmed = Constants.AnalyticsLeaveToHomeName,
		})

		if self.props.linkingProtocol:isInternalDlicEnabled() then
			local internalDlic = self.props.linkingProtocol:createInternalDlic(
				"roblox://navigation/home",
				DeepLinkSource.LuaInternal
			)
			RunService.Heartbeat:Wait()
			self.props.linkingProtocol:detectDeeplinkIntent(internalDlic)
		else
			RunService.Heartbeat:Wait()
			self.props.linkingProtocol:detectURL("roblox://navigation/home")
		end

		game:Shutdown()
	end
end

function LeaveToAppPrompt:render()
	return withLocalization({
		titleText = "CoreScripts.InGameMenu.Prompt.LeaveGameTitle",
		bodyText = "CoreScripts.InGameMenu.Prompt.LeaveGameBodyText",
		confirmText = "CoreScripts.InGameMenu.Prompt.BackToHome",
		cancelText = "CoreScripts.InGameMenu.Prompt.ResumeGame",
	})(function(props)
		return Roact.createElement(LeavePrompt, {
			titleText = props.titleText,
			bodyText = props.bodyText,
			confirmText = props.confirmText,
			cancelText = props.cancelText,
			onConfirm = self.props.onConfirm or self.goToHomePage,
			onCancel = self.props.closeMenu,
			canGamepadCaptureFocus = self.props.canGamepadCaptureFocus,
			canKeyboardCaptureFocus = self.props.canKeyboardCaptureFocus,
		})
	end)
end

return RoactRodux.UNSTABLE_connect2(function(data, _)
	local canGamepadCaptureFocus = data.menuPage == Constants.LeaveToAppPromptPageKey
		and data.displayOptions.inputType == Constants.InputType.Gamepad
		and not data.respawn.dialogOpen
		and data.currentZone == 1

	local canKeyboardCaptureFocus = data.menuPage == Constants.LeaveToAppPromptPageKey
		and data.displayOptions.inputType == Constants.InputType.MouseAndKeyboard
		and not data.respawn.dialogOpen

	return {
		canGamepadCaptureFocus = canGamepadCaptureFocus,
		canKeyboardCaptureFocus = canKeyboardCaptureFocus,
	}
end, function(callback)
	return {
		closeMenu = function()
			callback(CloseMenu)
		end,
	}
end)(LeaveToAppPrompt)