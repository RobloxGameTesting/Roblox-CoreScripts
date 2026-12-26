local CorePackages = game:GetService("CorePackages")
local PublishAssetPrompt = script:FindFirstAncestor("PublishAssetPrompt")
local FFlagUseSignalsForPublishAssetPrompt = require(PublishAssetPrompt.Flags.FFlagUseSignalsForPublishAssetPrompt)
local connectIECPromptWrapper = require(PublishAssetPrompt.connectIECPromptWrapper)
local CoreGui = game:GetService("CoreGui")
local ExperienceAuthService = game:GetService("ExperienceAuthService")
local ContextActionService = game:GetService("ContextActionService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")

local Signals = require(CorePackages.Packages.Signals)
local Display = require(CorePackages.Workspace.Packages.Display)

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local t = require(CorePackages.Packages.t)
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)
local UIBlox = require(CorePackages.Packages.UIBlox)
local Foundation = require(CorePackages.Packages.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local withStyle = UIBlox.Style.withStyle
local FullPageModal = UIBlox.App.Dialog.Modal.FullPageModal
local Overlay = UIBlox.App.Dialog.Overlay
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local gamepadUtils = require(CorePackages.Workspace.Packages.InputUi).Gamepad.GamepadUtils
local MouseIconOverrideService = require(CorePackages.Workspace.Packages.CoreScriptsCommon).MouseIconOverrideService
local ExternalEventConnection = require(CorePackages.Workspace.Packages.RoactUtils).ExternalEventConnection
local InputType = require(CorePackages.Workspace.Packages.InputType)
local getInputGroup = require(CorePackages.Workspace.Packages.InputType).getInputGroup

local parent = script.Parent
local LabeledTextBox = require(parent.Common.LabeledTextBox)
local CloseOpenPrompt = require(script.Parent.Parent.Actions.CloseOpenPrompt)
local SetPromptVisibility = require(script.Parent.Parent.Actions.SetPromptVisibility)
local LeaveCreationAlert = require(script.Parent.LeaveCreationAlert)
local Constants = require(script.Parent.Parent.Constants)
local TopBarConstants = require(RobloxGui.Modules.TopBar.Constants)
local PreviewViewport = require(parent.Common.PreviewViewport)
local ValidationErrorModal = require(parent.ValidationErrorModal)
local PurchasePrompt = require(CorePackages.Workspace.Packages.PurchasePrompt)
local PublishAssetAnalytics = PurchasePrompt.PublishAssetAnalytics

local BasePublishPrompt = Roact.PureComponent:extend("BasePublishPrompt")

local udim = UDim.new(1.5, 0)

local function isGamepadInput(input): boolean -- 2 equivalent calls inferred from this helper
	local inputGroup = getInputGroup(input)
	return inputGroup == InputType.InputTypeConstants.Gamepad
end

BasePublishPrompt.validateProps = t.strictInterface({
	screenSize = t.Vector2,
	nameLabel = t.string,
	defaultName = t.string,
	promptBody = t.any,
	titleText = t.string,
	showingPreviewView = t.boolean,
	closePreviewView = t.callback,
	isMakeupPreview = t.optional(t.boolean),

	asset = t.optional(t.union(t.instanceOf("Model"), t.instanceIsA("AnimationClip"))),
	onNameUpdated = t.callback,
	canSubmit = t.callback,
	onSubmit = t.callback,
	enableInputDelayed = t.optional(t.boolean),
	isDelayedInput = t.optional(t.boolean),
	delayInputSeconds = t.optional(t.number),

	priceInRobux = t.optional(t.number),

	showTopScrim = t.optional(t.boolean),

	guid = t.any,
	scopes = t.any,
	errorMessage = t.optional(t.string),
	promptVisible = t.optional(t.boolean),

	closePrompt = t.callback,
	SetPromptVisibility = t.callback,
})

function BasePublishPrompt:init()
	self.swipeScrollingFrameRef = Roact.createRef()
	self.inputState = nil
	self.inputObject = nil
	self.connection = nil
	self.disposeUiScaleEffect = Signals.createEffect(function(p)
		local displayStore = Display.GetDisplayStore(p)
		self:setState({ UiScale = displayStore.getUIScale(p) })
	end)

	function self.storeInput(_, inputState, inputObject)
		self.inputState = inputState
		self.inputObject = inputObject

		return Enum.ContextActionResult.Sink
	end

	self:setState({
		showUnsavedDataWarning = false,

		isGamepad = isGamepadInput(UserInputService:GetLastInputType()), -- inferred equivalent call
	})

	function self.closePrompt()
		self.props.closePrompt()
		self.props.SetPromptVisibility(false)
	end

	function self.showUnsavedDataWarning()
		self:setState({ showUnsavedDataWarning = true })

		PublishAssetAnalytics.sendButtonClicked(
			PublishAssetAnalytics.Section.BuyCreationPage,
			PublishAssetAnalytics.Element.X
		)
	end

	function self.cancelClosePrompt()
		self:setState({ showUnsavedDataWarning = false })
	end

	function self.denyAndClose()
		ExperienceAuthService:ScopeCheckUIComplete(
			self.props.guid,
			self.props.scopes,
			Enum.ScopeCheckResult.ConsentDenied,
			{}
		)
		self.closePrompt()
	end

	function self.confirmAndUpload()
		if self.props.canSubmit() then
			self.props.onSubmit()
		end
	end
end

function BasePublishPrompt:setUpGamepad()
	if UserInputService.GamepadEnabled then
		ContextActionService:UnbindCoreAction("ScrollPrompt")
		ContextActionService:BindCoreAction("ScrollPrompt", self.storeInput, false, Enum.KeyCode.Thumbstick2)
		self.connection = RunService.RenderStepped:Connect(function(dt)
			if self.inputState == Enum.UserInputState.Change and self.inputObject then
				local position = self.inputObject.Position
				local current = self.swipeScrollingFrameRef.current
				local y = current.CanvasPosition.Y
				local stickByDeadzone = gamepadUtils.normalizeStickByDeadzone(position)
				local y2 = y + dt * -stickByDeadzone.Y * 1000
				local v = current.AbsoluteSize.Y
				v = v * udim.Scale + udim.Offset
				if v >= y2 then
					current.CanvasPosition = Vector2.new(0, y2)
				end
			end
		end)

		ContextActionService:UnbindCoreAction("ClosePrompt")
		ContextActionService:BindCoreAction("ClosePrompt", self.storeInput, false, Enum.KeyCode.ButtonB)
	end
end

function BasePublishPrompt:cleanupGamepad()
	ContextActionService:UnbindCoreAction("ClosePrompt")
	ContextActionService:UnbindCoreAction("ScrollPrompt")
	if self.connection then
		self.connection:Disconnect()
	end
end

function BasePublishPrompt:overrideMouseIconBehavior()
	local v
	if self.state.isGamepad then
		v = Enum.OverrideMouseIconBehavior.ForceHide
	else
		v = Enum.OverrideMouseIconBehavior.ForceShow
	end

	MouseIconOverrideService.push("BasePublishPromptOverrideKey", v)
end

function BasePublishPrompt:removeMouseIconBehaviorOverride()
	MouseIconOverrideService.pop("BasePublishPromptOverrideKey")
end

function BasePublishPrompt:didMount()
	self:setUpGamepad()

	self.props.SetPromptVisibility(true)

	self:overrideMouseIconBehavior()
end

function BasePublishPrompt:didUpdate(p, p2)
	if p.promptVisible ~= self.props.promptVisible and self.props.promptVisible == false then
		self.closePrompt()
	end

	if self.state.isGamepad ~= p2.isGamepad then
		self:overrideMouseIconBehavior()
	end
end

function BasePublishPrompt:renderMiddle(localizedStrings)
	return withStyle(function(props)
		local font = props.Font
		local baseSize = font.BaseSize
		local theme = props.Theme

		local footer = font.Footer
		local color = theme.TextDefault.Color

		return Roact.createFragment({
			ScrollingFrame = Roact.createElement("ScrollingFrame", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 1, -50),
				CanvasSize = UDim2.new(1, 0, 0, 0),
				ScrollBarThickness = 0,
				ScrollingDirection = Enum.ScrollingDirection.Y,
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				Selectable = false,
				[Roact.Ref] = self.swipeScrollingFrameRef,
			}, {
				layout = Roact.createElement("UIListLayout", {
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
					FillDirection = Enum.FillDirection.Vertical,
				}),
				padding = Roact.createElement("UIPadding", {
					PaddingLeft = UDim.new(0, Constants.PromptSidePadding),
					PaddingRight = UDim.new(0, Constants.PromptSidePadding),
				}),
				NameInput = Roact.createElement(LabeledTextBox, {
					LayoutOrder = 1,
					labelText = self.props.nameLabel,
					topPadding = 24,
					defaultText = self.props.defaultName,

					onTextUpdated = self.props.onNameUpdated,
					textBoxHeight = 30,
				}),
				PromptBody = Roact.createElement("Frame", {
					Size = UDim2.fromScale(1, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1,
					LayoutOrder = 2,
				}, self.props.promptBody),
			}),
			BottomGradient = Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 0, 5),
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.new(0, 0, 1, -50),

				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				ZIndex = 2,
			}, {
				gradient = Roact.createElement("UIGradient", {
					Rotation = 270,
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, theme.BackgroundUIDefault.Color),
						ColorSequenceKeypoint.new(1, theme.BackgroundUIDefault.Color),
					}),
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, theme.BackgroundUIDefault.Transparency),
						NumberSequenceKeypoint.new(0.5, theme.BackgroundUIDefault.Transparency),
						NumberSequenceKeypoint.new(1, 1),
					}),
				}),
			}),
			DisclaimerContainer = Roact.createElement("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 50),
				Position = UDim2.new(0, 0, 1, -50),
			}, {
				padding = Roact.createElement("UIPadding", {
					PaddingLeft = UDim.new(0, Constants.PromptSidePadding),
					PaddingRight = UDim.new(0, Constants.PromptSidePadding),
				}),
				Disclaimer = Roact.createElement("TextLabel", {
					Size = UDim2.fromScale(1, 1),
					Text = localizedStrings.disclaimer,
					FontFace = normalizeFontFace(props.Tokens.Typography.CaptionSmall.Font),
					TextSize = baseSize * footer.RelativeSize,
					TextColor3 = color,
					BackgroundTransparency = 1,
					TextWrapped = true,
				}),
			}),
		})
	end)
end

function BasePublishPrompt:renderAlertLocalized(localizedStrings)
	local guiInset = GuiService:GetGuiInset()
	local udim = UDim2.new(0, 0, 0, -guiInset.Y)
	local udim_2 = UDim2.new(1, 0, 1, guiInset.Y)
	local yOffset = TopBarConstants.TopBarHeight * self.state.UiScale

	return withStyle(function(p)
		local theme = p.Theme

		local text
		if self.props.priceInRobux and self.props.priceInRobux > 0 then
			text = string.format("%s %i", "", self.props.priceInRobux)
		else
			text = localizedStrings.submit
		end

		return Roact.createFragment({
			LastInputTypeConnection = Roact.createElement(ExternalEventConnection, {
				event = UserInputService.LastInputTypeChanged,
				callback = function(p)
					self:setState({ isGamepad = isGamepadInput(p) }) -- inferred equivalent call
				end,
			}),

			BottomScrim = Roact.createElement("Frame", {
				Position = udim,
				Size = udim_2,
				ZIndex = -1,
				BackgroundTransparency = 1,
			}, {
				Overlay = Roact.createElement(Overlay, { showGradient = false }),
				InputSink = Roact.createElement("TextButton", {
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					Text = "",
					Modal = true,
				}),
			}),

			PublishPrompt = Roact.createElement("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 1, -yOffset),
				Position = UDim2.fromOffset(0, yOffset),
				Visible = not self.state.showUnsavedDataWarning
					and not self.props.showingPreviewView
					and not self.props.showTopScrim,
			}, {
				FullPageModal = Roact.createElement(FullPageModal, {
					title = self.props.titleText,
					onCloseClicked = self.showUnsavedDataWarning,
					distanceFromTop = 4,
					marginSize = 0,
					screenSize = self.props.screenSize,
					buttonStackProps = {
						buttons = {
							{
								buttonType = ButtonType.PrimarySystem,
								props = {
									isDisabled = not self.props.canSubmit(),
									isDelayedInput = self.props.isDelayedInput,
									enableInputDelayed = self.props.enableInputDelayed,
									delayInputSeconds = self.props.delayInputSeconds,
									onActivated = self.confirmAndUpload,
									text = text,
									isLoading = not self.props.priceInRobux,
								},
							},
						},
						disableRoactGamepadButtonSelection = true,
					},
				}, {
					middleContent = self:renderMiddle(localizedStrings),
				}),
			}),
			LeaveCreationAlert = if self.state.showUnsavedDataWarning
				then Roact.createElement(LeaveCreationAlert, {
					screenSize = self.props.screenSize,
					closePrompt = self.denyAndClose,
					cancelClosePrompt = self.cancelClosePrompt,
				})
				else nil,

			ValidationErrorAlert = if self.props.errorMessage
				then Roact.createElement(ValidationErrorModal, {
					screenSize = self.props.screenSize,
					closePrompt = self.closePrompt,
				})
				else nil,

			PreviewFrame = self.props.showingPreviewView and Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundColor3 = theme.BackgroundUIDefault.Color,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				BackgroundTransparency = theme.BackgroundUIDefault.Transparency,
			}, {
				PreviewViewport = Roact.createElement(PreviewViewport, {
					asset = self.props.asset,
					closePreviewView = self.props.closePreviewView,
					isMakeupPreview = self.props.isMakeupPreview,
				}),
			}) or nil,

			TopScrim = Roact.createElement("Frame", {
				Position = udim,
				Size = udim_2,
				ZIndex = 2,
				BackgroundTransparency = 1,
				Visible = self.props.showTopScrim,
			}, {
				InputSink = Roact.createElement("TextButton", {
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					Text = "",
				}),
			}),
		})
	end)
end

local function GetLocalizedStrings() -- 1 equivalent call inferred from this helper
	local localizedStrings = ({})
	localizedStrings.submit = RobloxTranslator:FormatByKey("CoreScripts.PublishAssetPrompt.Submit")
	localizedStrings.disclaimer = RobloxTranslator:FormatByKey("CoreScripts.PublishCommon.Disclaimer")

	return localizedStrings
end

function BasePublishPrompt:render()
	local localizedStrings = GetLocalizedStrings() -- inferred equivalent call
	return self:renderAlertLocalized(localizedStrings)
end

function BasePublishPrompt:willUnmount()
	self:removeMouseIconBehaviorOverride()

	self:cleanupGamepad()

	if self.disposeUiScaleEffect then
		self.disposeUiScaleEffect()
	end

	self.props.SetPromptVisibility(false)
end

local function mapStateToProps(props)
	return {
		guid = props.promptRequest.promptInfo.guid,
		scopes = props.promptRequest.promptInfo.scopes,
		errorMessage = props.promptRequest.promptInfo.errorMessage,
		promptVisible = props.promptRequest.promptInfo.promptVisible,
	}
end

local function mapDispatchToProps(callback)
	return {
		closePrompt = function()
			return callback(CloseOpenPrompt())
		end,
		SetPromptVisibility = function(promptVisibility)
			return callback(SetPromptVisibility(promptVisibility))
		end,
	}
end

local function mapSignalsToProps(data, p)
	return {
		guid = data.getGuid(p),
		scopes = data.getScopes(p),
		errorMessage = data.getErrorMessage(p),
		promptVisible = data.getPromptVisible(p),
		closePrompt = data.closeOpenPrompt,
		SetPromptVisibility = data.setPromptVisibility,
	}
end

if FFlagUseSignalsForPublishAssetPrompt then
	return (connectIECPromptWrapper(mapSignalsToProps)(BasePublishPrompt))
end
return (RoactRodux.connect(mapStateToProps, mapDispatchToProps)(BasePublishPrompt))