local RunService = game:GetService("RunService")
local CorePackages = game:GetService("CorePackages")
local RobloxGui = game:GetService("CoreGui"):WaitForChild("RobloxGui")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local RoactRodux = InGameMenuDependencies.RoactRodux
local t = InGameMenuDependencies.t

local LeavePrompt = require(script.Parent.LeavePrompt)

local Package = script.Parent.Parent.Parent.Parent
local withLocalization = require(Package.Localization.withLocalization)

local Constants = require(Package.Resources.Constants)
local CloseMenu = require(Package.Thunks.CloseMenu)
local SendAnalytics = require(Package.Utility.SendAnalytics)

local GetDefaultQualityLevel = require(CorePackages.Workspace.Packages.AppCommonLib).GetDefaultQualityLevel

local GetFFlagEnableVRFTUXExperience = require(RobloxGui.Modules.FTUX.Flags.GetFFlagEnableVRFTUXExperience)
local IsFTUXExperience = require(RobloxGui.Modules.FTUX.Utility.IsFTUXExperience)
local PlatformEnum = require(RobloxGui.Modules.FTUX.Enums.PlatformEnum)

local LeaveGamePrompt = Roact.PureComponent:extend("LeaveGamePrompt")

LeaveGamePrompt.validateProps = t.strictInterface({
	closeMenu = t.callback,
	canGamepadCaptureFocus = t.optional(t.boolean),
	canKeyboardCaptureFocus = t.optional(t.boolean),

	onConfirm = t.optional(t.callback),
})

function LeaveGamePrompt:init()
	function self.leaveGameConfirm()
		SendAnalytics(Constants.AnalyticsInGameMenuName, Constants.AnalyticsLeaveGameName, {
			confirmed = Constants.AnalyticsConfirmedName,
		})
		RunService.Heartbeat:Wait()
		game:Shutdown()
		settings().Rendering.QualityLevel = GetDefaultQualityLevel()
	end
end

function LeaveGamePrompt:render()
	return withLocalization({
		titleText = "CoreScripts.InGameMenu.Prompt.LeaveGameTitle",
		bodyText = GetFFlagEnableVRFTUXExperience()
			and IsFTUXExperience(PlatformEnum.QuestVR)
			and "CoreScripts.InGameMenu.Prompt.VRFTUXLeaveGameBodyText"
			or "CoreScripts.InGameMenu.Prompt.LeaveGameBodyText",
		confirmText = "CoreScripts.InGameMenu.Prompt.LeaveGame",
		cancelText = "CoreScripts.InGameMenu.Prompt.ResumeGame",
	})(function(props)
		return Roact.createElement(LeavePrompt, {
			titleText = props.titleText,
			bodyText = props.bodyText,
			confirmText = props.confirmText,
			cancelText = props.cancelText,
			onConfirm = self.props.onConfirm or self.leaveGameConfirm,
			onCancel = self.props.closeMenu,
			canGamepadCaptureFocus = self.props.canGamepadCaptureFocus,
			canKeyboardCaptureFocus = self.props.canKeyboardCaptureFocus,
		})
	end)
end

return RoactRodux.UNSTABLE_connect2(function(data, _)
	local canGamepadCaptureFocus = data.menuPage == Constants.LeaveGamePromptPageKey
		and data.displayOptions.inputType == Constants.InputType.Gamepad
		and not data.respawn.dialogOpen
		and data.currentZone == 1

	local canKeyboardCaptureFocus = data.menuPage == Constants.LeaveGamePromptPageKey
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
			SendAnalytics(Constants.AnalyticsInGameMenuName, Constants.AnalyticsLeaveGameName, {
				confirmed = Constants.AnalyticsCancelledName,
			})
		end,
	}
end)(LeaveGamePrompt)