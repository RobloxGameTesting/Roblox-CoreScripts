local parent = script.Parent
local parent2 = parent.Parent
local Roact = require(parent2.Roact)
local UIBlox = require(parent2.UIBlox)
local Cryo = require(parent2.Cryo)

local CoreScriptsRootProvider = require(parent2.CoreScriptsRoactCommon).CoreScriptsRootProvider
local FocusNavigationUtils = require(parent2.FocusNavigationUtils)
local FocusRoot = FocusNavigationUtils.FocusRoot
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum

local RobloxTranslator = require(parent2.RobloxTranslator)

local ButtonType = UIBlox.App.Button.Enum.ButtonType
local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert
local useStyle = UIBlox.Core.Style.useStyle

local title = RobloxTranslator:FormatByKey("CoreScripts.Ads.Label.WhyThisAd")
local text = RobloxTranslator:FormatByKey("CoreScripts.Ads.Action.Close")

local InteractiveAlert2 = Roact.Component:extend("InteractiveAlert")

function InteractiveAlert2:init()
	self.state = {
		screenSize = Vector2.new(0, 0),
		animating = false,
	}
end

function InteractiveAlert2:renderWithStyle(_)
	local v = {
		buttonType = ButtonType.PrimarySystem,
		props = {
			onActivated = function()
				self.props.handler:hidePrompt()
			end,
			text = text,
		},
		isDefaultChild = true,
	}

	return Roact.createFragment({
		Frame = Roact.createElement("Frame", {
			Selectable = false,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			[Roact.Change.AbsoluteSize] = function(guiObject)
				self:setState({ screenSize = guiObject.AbsoluteSize })
			end,
		}, {
			InteractiveAlert = Roact.createElement(InteractiveAlert, {
				screenSize = self.state.screenSize,
				title = title,
				bodyText = self.props.bodyText,

				buttonStackInfo = {
					buttons = { v },
				},
			}),
		}),
	})
end

function InteractiveAlert2:render()
	return self:renderWithStyle(self.props.style)
end

local function AdsEuDsaPromptUI(player)
	local style = useStyle()

	local joined = Cryo.Dictionary.join(player, { style = style })

	return Roact.createElement(CoreScriptsRootProvider, {}, {
		FocusNavigationCoreScriptsWrapper = Roact.createElement(FocusRoot, {
			surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.CentralOverlay,
			isIsolated = true,
			isAutoFocusRoot = true,
		}, {
			WrappedEuDsaPrompt = Roact.createElement(InteractiveAlert2, joined),
		}),
	})
end

return AdsEuDsaPromptUI