local CorePackages = game:GetService("CorePackages")

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local Signals = require(CorePackages.Packages.Signals)
local Display = require(CorePackages.Workspace.Packages.Display)

local Package = script.Parent.Parent
local ThemedTextLabel = require(Package.Components.PortedComponents.ThemedTextLabel)
local ModalDialog = require(Package.Components.ModalDialog)

local ShowHelpModalThunk = require(Package.Thunks.ShowHelpModalThunk)

local withLocalization = require(CorePackages.Workspace.Packages.Localization).withLocalization

local HelpModal = Roact.PureComponent:extend("HelpModal")

local CoreGuiCommon = require(CorePackages.Workspace.Packages.CoreGuiCommon)
local FFlagTopBarSignalizeScreenSize = CoreGuiCommon.Flags.FFlagTopBarSignalizeScreenSize

local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local GetFFlagEnableSendImageFeedbackToBackend = require(RobloxGui.Modules.Flags.GetFFlagEnableSendImageFeedbackToBackend)

function HelpModal:init()
	function self.onDismiss()
		self.props.showHelpModal(false)
	end

	if FFlagTopBarSignalizeScreenSize then
		local getViewportSize = Display.GetDisplayStore(false).getViewportSize

		self.disposeScreenSize = Signals.createEffect(function(p)
			self:setState({ screenSize = getViewportSize(p) })
		end)
	end
end

function HelpModal:willUnmount()
	if FFlagTopBarSignalizeScreenSize then
		self.disposeScreenSize()
	end
end

function HelpModal:render()
	return withLocalization({
		mainHeader = "CoreScripts.Feedback.Help.MainHeader",
		instructionLabel = GetFFlagEnableSendImageFeedbackToBackend()
			and "CoreScripts.Feedback.Help.InstructionsWithImage"
			or "CoreScripts.Feedback.Help.Instructions",
	})(function(p)
		return Roact.createElement(ModalDialog, {
			visible = self.props.visible,
			screenSize = if FFlagTopBarSignalizeScreenSize then self.state.screenSize else self.props.screenSize,
			titleText = p.mainHeader,
			maxHeight = 130,
			maxWidth = 540,
			showCloseButton = true,
			contents = Roact.createElement("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
			}, {
				Padding = Roact.createElement("UIPadding", {
					PaddingLeft = UDim.new(0, 24),
					PaddingRight = UDim.new(0, 24),
				}),
				Layout = Roact.createElement("UIListLayout", {
					HorizontalAlignment = Enum.HorizontalAlignment.Right,
					SortOrder = Enum.SortOrder.LayoutOrder,
					VerticalAlignment = Enum.VerticalAlignment.Top,
				}),
				InstructionLabel = Roact.createElement(ThemedTextLabel, {
					LayoutOrder = 1,
					fontKey = "Body",
					themeKey = "TextDefault",
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, 76, 0.5, 0),
					Size = UDim2.new(1, 0, 0.4, 36),
					Text = p.instructionLabel,
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left,
				}),
			}),
			onDismiss = self.onDismiss,
		})
	end)
end

return RoactRodux.connect(function(p)
	return {
		screenSize = if FFlagTopBarSignalizeScreenSize then nil else p.displayOptions.screenSize,
		visible = p.common.showHelpModal,
	}
end, function(callback)
	return {
		showHelpModal = function(p)
			callback(ShowHelpModalThunk(p))
		end,
	}
end)(HelpModal)