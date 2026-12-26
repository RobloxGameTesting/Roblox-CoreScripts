local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local t = require(CorePackages.Packages.t)

local renderWithCoreScriptsStyleProvider = require(RobloxGui.Modules.Common.renderWithCoreScriptsStyleProvider)

local Package = script.Parent.Parent
local SetScreenSize = require(Package.Actions.SetScreenSize)
local ReportMenu = require(Package.Components.ReportMenu)
local ReportDialog = require(Package.Components.ReportDialog)
local ReportCategoryDialog = require(Package.Components.ReportCategoryDialog)

local ReportSentDialog = require(Package.Components.ReportSentDialog)
local Toast = require(Package.Components.Toast)
local VoiceStateContext = require(RobloxGui.Modules.VoiceChat.VoiceStateContext)

local TrustAndSafetyApp = Roact.PureComponent:extend("TrustAndSafetyApp")

TrustAndSafetyApp.validateProps = t.strictInterface({ setScreenSize = t.callback })

function TrustAndSafetyApp:init() end

function TrustAndSafetyApp:render()
	local voiceStateContextProvider = Roact.createElement(VoiceStateContext.Provider, {}, {
		Gui = Roact.createElement("ScreenGui", {
			AutoLocalize = false,
			DisplayOrder = 8,
			IgnoreGuiInset = true,
			OnTopOfCoreBlur = true,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			[Roact.Change.AbsoluteSize] = self.props.setScreenSize,
		}, {
			Content = Roact.createElement("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 1, 0),
			}, {
				ReportCategoryDialog = Roact.createElement(ReportCategoryDialog),
				ReportMenu = Roact.createElement(ReportMenu),
				ReportDialog = Roact.createElement(ReportDialog),
				ReportSentDialog = Roact.createElement(ReportSentDialog),
				Toast = Roact.createElement(Toast),
			}),
		}),
	})
	return renderWithCoreScriptsStyleProvider({
		VoiceStateContextProvider = voiceStateContextProvider,
	})
end

return RoactRodux.UNSTABLE_connect2(nil, function(callback)
	return {
		setScreenSize = function(guiObject)
			callback(SetScreenSize(guiObject.AbsoluteSize))
		end,
	}
end)(TrustAndSafetyApp)